import 'dart:typed_data';

Future<String> createRecordingPath(String prefix) async {
  final timestamp = DateTime.now().millisecondsSinceEpoch;
  return '${prefix}_$timestamp.webm';
}

Future<Uint8List> readRecordingBytes(String path) async {
  return Uint8List(0);
}

String recordingFileName(String path) {
  return path.split(RegExp(r'[\\/]')).last;
}
