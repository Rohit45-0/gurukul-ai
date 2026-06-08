import 'dart:async';
import 'dart:js' as js;
import 'dart:js_util' as js_util;
import 'dart:math';

class BrowserSpeechResult {
  final String transcript;
  final String languageCode;

  const BrowserSpeechResult({
    required this.transcript,
    required this.languageCode,
  });
}

class BrowserSpeechListener {
  final Random _random = Random();

  bool get isSupported {
    return js_util.hasProperty(js_util.globalThis, 'SpeechRecognition') ||
        js_util.hasProperty(js_util.globalThis, 'webkitSpeechRecognition');
  }

  Future<BrowserSpeechResult?> listen({
    List<String> languageCodes = const ['en-IN', 'hi-IN', 'mr-IN'],
    Duration timeout = const Duration(seconds: 12),
  }) async {
    final constructor =
        js_util.getProperty(js_util.globalThis, 'SpeechRecognition') ??
        js_util.getProperty(js_util.globalThis, 'webkitSpeechRecognition');
    if (constructor == null) return null;

    final codes = languageCodes.isEmpty
        ? const ['en-IN', 'hi-IN', 'mr-IN']
        : languageCodes;
    final languageCode = codes[_random.nextInt(codes.length)];
    final recognition = js_util.callConstructor(constructor, const []);
    final completer = Completer<BrowserSpeechResult?>();
    Timer? timer;

    void finish(BrowserSpeechResult? result) {
      if (completer.isCompleted) return;
      timer?.cancel();
      try {
        js_util.callMethod(recognition, 'stop', const []);
      } catch (_) {}
      completer.complete(result);
    }

    js_util.setProperty(recognition, 'lang', languageCode);
    js_util.setProperty(recognition, 'interimResults', false);
    js_util.setProperty(recognition, 'continuous', false);
    js_util.setProperty(recognition, 'maxAlternatives', 1);
    js_util.setProperty(
      recognition,
      'onresult',
      js.allowInterop((dynamic event) {
        final transcript = _extractTranscript(event).trim();
        if (transcript.isNotEmpty) {
          finish(
            BrowserSpeechResult(
              transcript: transcript,
              languageCode: languageCode,
            ),
          );
        }
      }),
    );
    js_util.setProperty(
      recognition,
      'onerror',
      js.allowInterop((dynamic _) => finish(null)),
    );
    js_util.setProperty(
      recognition,
      'onnomatch',
      js.allowInterop((dynamic _) => finish(null)),
    );
    js_util.setProperty(
      recognition,
      'onend',
      js.allowInterop((dynamic _) => finish(null)),
    );

    timer = Timer(timeout, () => finish(null));
    try {
      js_util.callMethod(recognition, 'start', const []);
    } catch (_) {
      finish(null);
    }

    return completer.future;
  }

  String _extractTranscript(dynamic event) {
    try {
      final results = js_util.getProperty(event, 'results');
      final firstResult = js_util.getProperty(results, 0);
      final firstAlternative = js_util.getProperty(firstResult, 0);
      return js_util.getProperty(firstAlternative, 'transcript')?.toString() ??
          '';
    } catch (_) {
      return '';
    }
  }
}
