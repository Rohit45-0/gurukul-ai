class BrowserSpeechResult {
  final String transcript;
  final String languageCode;

  const BrowserSpeechResult({
    required this.transcript,
    required this.languageCode,
  });
}

class BrowserSpeechListener {
  bool get isSupported => false;

  Future<BrowserSpeechResult?> listen({
    List<String> languageCodes = const ['en-IN', 'hi-IN', 'mr-IN'],
    Duration timeout = const Duration(seconds: 12),
  }) async {
    return null;
  }
}
