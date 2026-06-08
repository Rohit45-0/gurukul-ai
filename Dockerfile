# syntax=docker/dockerfile:1

FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

COPY pubspec.yaml ./
RUN flutter pub get

COPY . .

ARG SUPABASE_URL=""
ARG SUPABASE_ANON_KEY=""
ARG GOOGLE_WEB_CLIENT_ID=""
ARG GOOGLE_OAUTH_CLIENT_ID=""
ARG AUTH_REDIRECT_URL=""
ARG WEB_APP_URL=""
ARG ADMIN_ACCESS_CODE=""
ARG AWS_LEARNING_VIDEOS_ENDPOINT=""
ARG AWS_LEARNING_VIDEO_MANIFEST_URL=""
ARG AWS_LEARNING_VIDEO_BASE_URL=""
ARG AWS_LEARNING_VIDEO_BUCKET=""
ARG AWS_LEARNING_VIDEO_REGION=""
ARG AWS_LEARNING_VIDEO_PREFIX=""
ARG AWS_LEARNING_VIDEO_KEYS=""
ARG AWS_S3_BUCKET=""
ARG AWS_REGION=""
ARG AWS_S3_VIDEO_PREFIX=""
ARG AWS_S3_VIDEO_KEYS=""
ARG AWS_LAMBDA_CHAT_COMPLETION_URL=""
ARG AWS_LAMBDA_SPEECH_TO_TEXT_URL=""

RUN flutter config --enable-web \
    && flutter build web --release --pwa-strategy=none \
      --dart-define=SUPABASE_URL="${SUPABASE_URL}" \
      --dart-define=SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY}" \
      --dart-define=GOOGLE_WEB_CLIENT_ID="${GOOGLE_WEB_CLIENT_ID:-${GOOGLE_OAUTH_CLIENT_ID}}" \
      --dart-define=AUTH_REDIRECT_URL="${AUTH_REDIRECT_URL:-${WEB_APP_URL}}" \
      --dart-define=ADMIN_ACCESS_CODE="${ADMIN_ACCESS_CODE:-GURUKUL-ADMIN}" \
      --dart-define=AWS_LEARNING_VIDEOS_ENDPOINT="${AWS_LEARNING_VIDEOS_ENDPOINT:-/api/learning-videos}" \
      --dart-define=AWS_LEARNING_VIDEO_MANIFEST_URL="${AWS_LEARNING_VIDEO_MANIFEST_URL}" \
      --dart-define=AWS_LEARNING_VIDEO_BASE_URL="${AWS_LEARNING_VIDEO_BASE_URL}" \
      --dart-define=AWS_LEARNING_VIDEO_BUCKET="${AWS_LEARNING_VIDEO_BUCKET:-${AWS_S3_BUCKET}}" \
      --dart-define=AWS_LEARNING_VIDEO_REGION="${AWS_LEARNING_VIDEO_REGION:-${AWS_REGION}}" \
      --dart-define=AWS_LEARNING_VIDEO_PREFIX="${AWS_LEARNING_VIDEO_PREFIX:-${AWS_S3_VIDEO_PREFIX}}" \
      --dart-define=AWS_LEARNING_VIDEO_KEYS="${AWS_LEARNING_VIDEO_KEYS}" \
      --dart-define=AWS_S3_BUCKET="${AWS_S3_BUCKET}" \
      --dart-define=AWS_REGION="${AWS_REGION}" \
      --dart-define=AWS_S3_VIDEO_PREFIX="${AWS_S3_VIDEO_PREFIX}" \
      --dart-define=AWS_S3_VIDEO_KEYS="${AWS_S3_VIDEO_KEYS}" \
      --dart-define=AWS_LAMBDA_CHAT_COMPLETION_URL="${AWS_LAMBDA_CHAT_COMPLETION_URL}" \
      --dart-define=AWS_LAMBDA_SPEECH_TO_TEXT_URL="${AWS_LAMBDA_SPEECH_TO_TEXT_URL}" \
    && printf '%s\n' \
      "self.addEventListener('install', (event) => { self.skipWaiting(); });" \
      "self.addEventListener('activate', (event) => {" \
      "  event.waitUntil((async () => {" \
      "    const keys = await caches.keys();" \
      "    await Promise.all(keys.map((key) => caches.delete(key)));" \
      "    await self.registration.unregister();" \
      "    const clientsList = await self.clients.matchAll({ type: 'window' });" \
      "    for (const client of clientsList) client.navigate(client.url);" \
      "  })());" \
      "});" \
      > /app/build/web/flutter_service_worker.js

FROM node:22-alpine

WORKDIR /app
ENV NODE_ENV=production

COPY package*.json ./
RUN npm install --omit=dev

COPY server.js ./
COPY --from=build /app/build/web ./public

EXPOSE 8080

CMD ["node", "server.js"]
