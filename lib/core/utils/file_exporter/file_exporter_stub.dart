import 'dart:typed_data';

/// Fallback stub for unsupported platforms.
Future<String> saveAndOpenFile({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) {
  throw UnsupportedError(
    'Saving and opening files is not supported on this platform.',
  );
}
