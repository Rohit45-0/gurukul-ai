const path = require('path');

const express = require('express');
const { GetObjectCommand, ListObjectsV2Command, S3Client } = require('@aws-sdk/client-s3');
const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');

const app = express();
const publicDir = path.join(__dirname, 'public');
const port = Number(process.env.PORT || 8080);
const videoExtensions = new Set(['.mp4', '.webm', '.mov', '.m4v']);
const fallbackNewsItems = [
  {
    title: 'Global cooperation helps countries solve shared problems',
    source: 'TeacherDesk Daily',
    url: 'https://news.un.org/',
    category: 'Geopolitics',
    statement:
      'Countries cooperate through international organisations to respond to climate, health, and security challenges.',
  },
  {
    title: 'Scientific discovery grows through careful evidence',
    source: 'TeacherDesk Daily',
    url: 'https://www.sciencenews.org/',
    category: 'Science',
    statement:
      'Scientists test ideas with evidence, repeat experiments, and update conclusions when new facts appear.',
  },
  {
    title: 'The global economy connects people through trade',
    source: 'TeacherDesk Daily',
    url: 'https://www.worldbank.org/',
    category: 'World Economy',
    statement:
      'International trade allows countries to exchange goods, services, technology, and skills across borders.',
  },
];

function envValue(...names) {
  for (const name of names) {
    const value = process.env[name];
    if (value && value.trim()) return value.trim();
  }
  return '';
}

function splitCsv(value) {
  return value
    .split(',')
    .map((item) => item.trim())
    .filter(Boolean);
}

function titleCase(value) {
  return value.replace(/\b\w/g, (letter) => letter.toUpperCase());
}

function isVideoKey(key) {
  const lower = key.toLowerCase();
  return [...videoExtensions].some((extension) => lower.endsWith(extension));
}

function titleFromKey(key) {
  const parts = key.split('/').filter(Boolean);
  const fileName = decodeURIComponent(key.split('/').pop() || 'Video lesson');
  const withoutExtension = fileName.replace(/\.[^.]+$/, '');
  const words = withoutExtension.replace(/[-_]+/g, ' ').trim();
  if (words && !['lesson', 'video', 'stream'].includes(words.toLowerCase())) {
    return titleCase(words);
  }

  const contextParts = parts
    .slice(Math.max(0, parts.length - 4), Math.max(0, parts.length - 1))
    .filter((part) => !['hls', 'mobile'].includes(part.toLowerCase()));
  const contextTitle = contextParts
    .map((part) => part.replace(/[-_]+/g, ' '))
    .join(' ')
    .trim();
  return contextTitle ? titleCase(contextTitle) : titleCase(words) || 'Video lesson';
}

function subjectFromKey(key, prefix) {
  const withoutPrefix = prefix && key.startsWith(prefix) ? key.slice(prefix.length) : key;
  const parts = withoutPrefix.split('/').filter(Boolean);
  if (parts[0] === 'curriculum' && parts[1]) {
    return titleCase(parts[1].replace(/[-_]+/g, ' '));
  }
  if (parts.length <= 1) return 'Learning';
  const subject = parts[0].replace(/[-_]+/g, ' ').trim();
  return subject ? subject.charAt(0).toUpperCase() + subject.slice(1) : 'Learning';
}

function dedupeMobileVariants(objects) {
  const byCanonicalKey = new Map();

  for (const object of objects) {
    const canonicalKey = object.Key.replace(/-mobile(?=\.[^.]+$)/i, '');
    const existing = byCanonicalKey.get(canonicalKey);
    if (!existing || existing.Key.includes('-mobile.')) {
      byCanonicalKey.set(canonicalKey, object);
    }
  }

  return [...byCanonicalKey.values()];
}

function publicS3Url(bucket, region, key) {
  const host = region && region !== 'us-east-1'
    ? `${bucket}.s3.${region}.amazonaws.com`
    : `${bucket}.s3.amazonaws.com`;
  return `https://${host}/${key.split('/').map(encodeURIComponent).join('/')}`;
}

function decodeXml(value) {
  return value
    .replace(/<!\[CDATA\[(.*?)\]\]>/gs, '$1')
    .replace(/&amp;/g, '&')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&apos;/g, "'")
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/<[^>]+>/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function statementFromHeadline(title) {
  const cleaned = title
    .replace(/\s+-\s+[^-]+$/g, '')
    .replace(/\s+\|\s+.+$/g, '')
    .replace(/\s+/g, ' ')
    .trim();
  if (!cleaned) return '';
  return cleaned.endsWith('.') ? cleaned : `${cleaned}.`;
}

function parseNewsRss(xml) {
  const items = [];
  const itemRegex = /<item\b[\s\S]*?<\/item>/gi;
  const getTag = (item, tag) => {
    const match = item.match(new RegExp(`<${tag}\\b[^>]*>([\\s\\S]*?)<\\/${tag}>`, 'i'));
    return match ? decodeXml(match[1]) : '';
  };

  for (const match of xml.matchAll(itemRegex)) {
    const item = match[0];
    const title = getTag(item, 'title');
    const link = getTag(item, 'link');
    const source = getTag(item, 'source') || 'Daily News';
    const statement = statementFromHeadline(title);
    if (!statement) continue;
    items.push({
      title,
      source,
      url: link,
      category: 'Current Affairs',
      statement,
    });
    if (items.length >= 8) break;
  }

  return items;
}

async function fetchDailyNewsItems() {
  const feedUrl =
    envValue('DAILY_LEARNING_NEWS_RSS_URL') ||
    'https://news.google.com/rss/search?q=geopolitics%20OR%20science%20OR%20economy%20when:2d&hl=en-IN&gl=IN&ceid=IN:en';
  const response = await fetch(feedUrl, {
    headers: {
      'User-Agent': 'TeacherDesk learning bot/1.0',
      Accept: 'application/rss+xml, application/xml, text/xml',
    },
  });
  if (!response.ok) {
    throw new Error(`News feed returned HTTP ${response.status}`);
  }
  const xml = await response.text();
  return parseNewsRss(xml);
}

async function listVideoObjects(client, bucket, prefix) {
  const objects = [];
  let continuationToken;

  do {
    const response = await client.send(
      new ListObjectsV2Command({
        Bucket: bucket,
        Prefix: prefix || undefined,
        ContinuationToken: continuationToken,
        MaxKeys: 1000,
      }),
    );

    for (const item of response.Contents || []) {
      if (item.Key && isVideoKey(item.Key)) {
        objects.push(item);
      }
    }

    continuationToken = response.NextContinuationToken;
  } while (continuationToken && objects.length < 500);

  return objects;
}

async function videoFromObject(client, bucket, region, prefix, object) {
  const key = object.Key;
  const baseUrl = envValue('AWS_LEARNING_VIDEO_BASE_URL');
  const videoUrl = baseUrl
    ? `${baseUrl.replace(/\/$/, '')}/${key.split('/').map(encodeURIComponent).join('/')}`
    : await getSignedUrl(
        client,
        new GetObjectCommand({ Bucket: bucket, Key: key }),
        { expiresIn: 60 * 60 },
      );

  return {
    id: key,
    title: titleFromKey(key),
    subject: subjectFromKey(key, prefix),
    description: 'A video lesson from the AWS learning bucket.',
    videoUrl,
    updatedAt: object.LastModified ? object.LastModified.toISOString() : undefined,
    sizeBytes: object.Size,
    publicUrl: publicS3Url(bucket, region, key),
  };
}

app.use('/api', (_req, res, next) => {
  res.setHeader('Cache-Control', 'no-store');
  next();
});

app.get('/api/health', (_req, res) => {
  res.json({ ok: true });
});

app.get('/api/learning-videos', async (_req, res) => {
  const bucket = envValue('AWS_LEARNING_VIDEO_BUCKET', 'AWS_S3_BUCKET');
  const region = envValue('AWS_LEARNING_VIDEO_REGION', 'AWS_REGION') || 'us-east-1';
  const prefix = envValue('AWS_LEARNING_VIDEO_PREFIX', 'AWS_S3_VIDEO_PREFIX');
  const configuredKeys = splitCsv(
    envValue('AWS_LEARNING_VIDEO_KEYS', 'AWS_S3_VIDEO_KEYS'),
  );

  if (!bucket) {
    res.status(500).json({
      error: 'AWS video bucket is not configured.',
      videos: [],
    });
    return;
  }

  try {
    const client = new S3Client({ region });
    const objects = configuredKeys.length > 0
      ? configuredKeys
          .filter(isVideoKey)
          .map((Key) => ({ Key }))
      : await listVideoObjects(client, bucket, prefix);

    const videos = await Promise.all(
      dedupeMobileVariants(objects).map((object) =>
        videoFromObject(client, bucket, region, prefix, object),
      ),
    );

    res.json({ videos });
  } catch (error) {
    console.error('Failed to load learning videos from S3:', error);
    res.status(502).json({
      error: 'Could not load learning videos from AWS S3.',
      videos: [],
    });
  }
});

app.get('/api/daily-learning-news', async (_req, res) => {
  try {
    const items = await fetchDailyNewsItems();
    res.json({
      date: new Date().toISOString().slice(0, 10),
      items: items.length > 0 ? items : fallbackNewsItems,
    });
  } catch (error) {
    console.error('Failed to load daily learning news:', error);
    res.json({
      date: new Date().toISOString().slice(0, 10),
      items: fallbackNewsItems,
      fallback: true,
    });
  }
});

app.use(
  express.static(publicDir, {
    setHeaders: (res, filePath) => {
      const name = path.basename(filePath);
      if (
        name === 'index.html' ||
        name === 'flutter_bootstrap.js' ||
        name === 'flutter_service_worker.js' ||
        name === 'main.dart.js' ||
        name === 'manifest.json'
      ) {
        res.setHeader('Cache-Control', 'no-cache, no-store, must-revalidate');
      } else {
        res.setHeader('Cache-Control', 'public, max-age=31536000, immutable');
      }
    },
  }),
);

app.get('*', (req, res, next) => {
  if (req.path.startsWith('/api/')) {
    next();
    return;
  }

  res.setHeader('Cache-Control', 'no-cache, no-store, must-revalidate');
  res.sendFile(path.join(publicDir, 'index.html'));
});

app.listen(port, '0.0.0.0', () => {
  console.log(`TeacherDesk listening on ${port}`);
});
