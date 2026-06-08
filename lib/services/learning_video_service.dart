import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:xml/xml.dart';

class LearningVideo {
  final String id;
  final String title;
  final String subject;
  final String description;
  final String videoUrl;
  final String? thumbnailUrl;
  final String? durationLabel;
  final DateTime? updatedAt;
  final int? sizeBytes;

  const LearningVideo({
    required this.id,
    required this.title,
    required this.subject,
    required this.description,
    required this.videoUrl,
    this.thumbnailUrl,
    this.durationLabel,
    this.updatedAt,
    this.sizeBytes,
  });
}

class LearningVideoException implements Exception {
  final String message;

  const LearningVideoException(this.message);

  @override
  String toString() => message;
}

class LearningVideoService {
  LearningVideoService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const String _configuredVideosEndpoint = String.fromEnvironment(
    'AWS_LEARNING_VIDEOS_ENDPOINT',
    defaultValue: '',
  );
  static const String _defaultWebVideosEndpoint = '/api/learning-videos';
  static const String _manifestUrl = String.fromEnvironment(
    'AWS_LEARNING_VIDEO_MANIFEST_URL',
    defaultValue: '',
  );
  static const String _baseUrl = String.fromEnvironment(
    'AWS_LEARNING_VIDEO_BASE_URL',
    defaultValue: '',
  );
  static const String _primaryBucket = String.fromEnvironment(
    'AWS_LEARNING_VIDEO_BUCKET',
    defaultValue: '',
  );
  static const String _fallbackBucket = String.fromEnvironment(
    'AWS_S3_BUCKET',
    defaultValue: '',
  );
  static const String _primaryRegion = String.fromEnvironment(
    'AWS_LEARNING_VIDEO_REGION',
    defaultValue: '',
  );
  static const String _fallbackRegion = String.fromEnvironment(
    'AWS_REGION',
    defaultValue: '',
  );
  static const String _primaryPrefix = String.fromEnvironment(
    'AWS_LEARNING_VIDEO_PREFIX',
    defaultValue: '',
  );
  static const String _fallbackPrefix = String.fromEnvironment(
    'AWS_S3_VIDEO_PREFIX',
    defaultValue: '',
  );
  static const String _primaryKeys = String.fromEnvironment(
    'AWS_LEARNING_VIDEO_KEYS',
    defaultValue: '',
  );
  static const String _fallbackKeys = String.fromEnvironment(
    'AWS_S3_VIDEO_KEYS',
    defaultValue: '',
  );

  Future<List<LearningVideo>> fetchVideos() async {
    final videosEndpoint = _firstNonEmpty([
      _configuredVideosEndpoint,
      if (kIsWeb) _defaultWebVideosEndpoint,
    ]);
    Object? implicitEndpointError;

    if (videosEndpoint.isNotEmpty) {
      try {
        final response = await _dio.get<dynamic>(videosEndpoint);
        return _parseVideoPayload(response.data);
      } catch (error) {
        if (_configuredVideosEndpoint.isNotEmpty) {
          throw LearningVideoException(
            'Could not load learning videos from $videosEndpoint. ${_networkHint(error)}',
          );
        }
        implicitEndpointError = error;
      }
    }

    if (_manifestUrl.isNotEmpty) {
      final response = await _dio.get<dynamic>(_manifestUrl);
      return _parseVideoPayload(response.data);
    }

    final configuredKeys = _splitCsv(
      _firstNonEmpty([_primaryKeys, _fallbackKeys]),
    );
    if (configuredKeys.isNotEmpty) {
      return configuredKeys.map(_videoFromKey).toList(growable: false);
    }

    final bucket = _firstNonEmpty([_primaryBucket, _fallbackBucket]);
    if (bucket.isEmpty) {
      throw LearningVideoException(
        implicitEndpointError == null
            ? 'Learning videos are not configured. Deploy with the '
                  '/api/learning-videos server route or add '
                  'AWS_LEARNING_VIDEO_BUCKET, AWS_LEARNING_VIDEO_MANIFEST_URL, '
                  'or AWS_LEARNING_VIDEOS_ENDPOINT.'
            : 'Could not load /api/learning-videos. '
                  '${_networkHint(implicitEndpointError)}',
      );
    }

    final response = await _dio.get<String>(
      _s3ListUrl(bucket),
      options: Options(responseType: ResponseType.plain),
    );
    final body = response.data;
    if (body == null || body.trim().isEmpty) {
      return [];
    }

    return _parseS3List(body);
  }

  List<LearningVideo> _parseVideoPayload(dynamic payload) {
    final decoded = payload is String ? jsonDecode(payload) : payload;
    final rawVideos = decoded is List
        ? decoded
        : decoded is Map
        ? decoded['videos'] ?? decoded['items'] ?? decoded['data']
        : null;

    if (rawVideos is! List) {
      throw const LearningVideoException(
        'The learning video response must be a list or contain a videos list.',
      );
    }

    return rawVideos
        .whereType<Map>()
        .map((item) => _videoFromMap(Map<String, dynamic>.from(item)))
        .where((video) => video.videoUrl.isNotEmpty)
        .toList(growable: false);
  }

  List<LearningVideo> _parseS3List(String xmlBody) {
    final document = XmlDocument.parse(xmlBody);
    return document
        .findAllElements('Contents')
        .map((element) {
          final key = _childText(element, 'Key');
          if (!_isVideoKey(key)) return null;

          final size = int.tryParse(_childText(element, 'Size'));
          final updatedAt = DateTime.tryParse(_childText(element, 'LastModified'));

          return _videoFromKey(key, updatedAt: updatedAt, sizeBytes: size);
        })
        .whereType<LearningVideo>()
        .toList(growable: false);
  }

  LearningVideo _videoFromMap(Map<String, dynamic> item) {
    final key = _readString(item, const ['key', 'path', 'objectKey']);
    final url = _readString(item, const [
      'url',
      'videoUrl',
      'video_url',
      'signedUrl',
      'signed_url',
    ]);
    final thumbnailKey = _readString(item, const [
      'thumbnailKey',
      'thumbnail_key',
      'posterKey',
      'poster_key',
    ]);
    final thumbnailUrl = _readString(item, const [
      'thumbnailUrl',
      'thumbnail_url',
      'posterUrl',
      'poster_url',
    ]);

    final resolvedUrl = url.isNotEmpty ? url : _urlForKey(key);
    final resolvedThumbnail = thumbnailUrl.isNotEmpty
        ? thumbnailUrl
        : thumbnailKey.isNotEmpty
        ? _urlForKey(thumbnailKey)
        : null;
    final title = _readString(item, const ['title', 'name']).trim();
    final subject = _readString(item, const ['subject', 'category']).trim();
    final description = _readString(item, const ['description', 'summary']).trim();
    final updatedAt = DateTime.tryParse(
      _readString(item, const ['updatedAt', 'updated_at', 'lastModified']),
    );
    final size = int.tryParse(_readString(item, const ['size', 'sizeBytes']));

    return LearningVideo(
      id: _readString(item, const ['id']).trim().isNotEmpty
          ? _readString(item, const ['id']).trim()
          : (key.isNotEmpty ? key : resolvedUrl),
      title: title.isNotEmpty ? title : _titleFromKey(key.isNotEmpty ? key : resolvedUrl),
      subject: subject.isNotEmpty ? subject : _subjectFromKey(key),
      description: description.isNotEmpty
          ? description
          : 'Tap to watch this lesson from your learning library.',
      videoUrl: resolvedUrl,
      thumbnailUrl: resolvedThumbnail,
      durationLabel: _readString(item, const ['duration', 'durationLabel']).trim(),
      updatedAt: updatedAt,
      sizeBytes: size,
    );
  }

  LearningVideo _videoFromKey(
    String key, {
    DateTime? updatedAt,
    int? sizeBytes,
  }) {
    return LearningVideo(
      id: key,
      title: _titleFromKey(key),
      subject: _subjectFromKey(key),
      description: 'A video lesson from the AWS learning bucket.',
      videoUrl: _urlForKey(key),
      updatedAt: updatedAt,
      sizeBytes: sizeBytes,
    );
  }

  String _s3ListUrl(String bucket) {
    final region = _firstNonEmpty([_primaryRegion, _fallbackRegion]);
    final host = region.isEmpty
        ? '$bucket.s3.amazonaws.com'
        : '$bucket.s3.$region.amazonaws.com';
    final prefix = _firstNonEmpty([_primaryPrefix, _fallbackPrefix]);
    return Uri.https(host, '/', {
      'list-type': '2',
      if (prefix.isNotEmpty) 'prefix': prefix,
    }).toString();
  }

  String _urlForKey(String key) {
    if (key.isEmpty) return '';
    if (key.startsWith('http://') || key.startsWith('https://')) return key;

    final cleanedKey = key.startsWith('/') ? key.substring(1) : key;
    final configuredBase = _firstNonEmpty([_baseUrl]).replaceFirst(
      RegExp(r'/$'),
      '',
    );
    if (configuredBase.isNotEmpty) {
      return '$configuredBase/$cleanedKey';
    }

    final bucket = _firstNonEmpty([_primaryBucket, _fallbackBucket]);
    if (bucket.isEmpty) return key;

    final region = _firstNonEmpty([_primaryRegion, _fallbackRegion]);
    final host = region.isEmpty
        ? '$bucket.s3.amazonaws.com'
        : '$bucket.s3.$region.amazonaws.com';

    return Uri(
      scheme: 'https',
      host: host,
      pathSegments: cleanedKey.split('/'),
    ).toString();
  }

  String _childText(XmlElement element, String name) {
    final matches = element.findElements(name);
    if (matches.isEmpty) return '';
    return matches.first.innerText.trim();
  }

  String _readString(Map<String, dynamic> item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value == null) continue;
      return value.toString();
    }
    return '';
  }

  String _titleFromKey(String key) {
    if (key.isEmpty) return 'Video lesson';
    final parsed = Uri.tryParse(key);
    final path = parsed?.path.isNotEmpty == true ? parsed!.path : key;
    final fileName = Uri.decodeComponent(path.split('/').last);
    final withoutExtension = fileName.replaceFirst(RegExp(r'\.[^.]+$'), '');
    final words = withoutExtension
        .replaceAll(RegExp(r'[-_]+'), ' ')
        .split(' ')
        .where((word) => word.trim().isNotEmpty)
        .toList(growable: false);

    if (words.isEmpty) return 'Video lesson';
    return words.map(_capitalize).join(' ');
  }

  String _subjectFromKey(String key) {
    final prefix = _firstNonEmpty([_primaryPrefix, _fallbackPrefix]);
    final withoutPrefix = prefix.isNotEmpty && key.startsWith(prefix)
        ? key.substring(prefix.length)
        : key;
    final parts = withoutPrefix.split('/').where((part) => part.isNotEmpty);
    if (parts.length <= 1) return 'Learning';
    return _capitalize(parts.first.replaceAll(RegExp(r'[-_]+'), ' '));
  }

  String _capitalize(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }

  bool _isVideoKey(String key) {
    final parsed = Uri.tryParse(key);
    final lower = parsed?.path.toLowerCase() ?? key.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.m4v');
  }

  List<String> _splitCsv(String value) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  String _firstNonEmpty(List<String> values) {
    for (final value in values) {
      if (value.trim().isNotEmpty) return value.trim();
    }
    return '';
  }

  String _networkHint(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;
      if (data is Map && data['error'] != null) {
        return data['error'].toString();
      }
      if (statusCode != null) {
        return 'Server returned HTTP $statusCode.';
      }
    }
    return 'Check Railway environment variables and the S3 bucket permissions.';
  }
}
