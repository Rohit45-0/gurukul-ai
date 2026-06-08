import 'dart:io';
import 'dart:typed_data';

Future<String> createRecordingPath(String prefix) async {
  final timestamp = DateTime.now().millisecondsSinceEpoch;
  return '${Directory.systemTemp.path}/${prefix}_$timestamp.m4a';
}

Future<Uint8List> readRecordingBytes(String path) {
  return File(path).readAsBytes();
}

String recordingFileName(String path) {
  return path.split(RegExp(r'[\\/]')).last;
}
