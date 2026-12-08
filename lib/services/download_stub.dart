import 'dart:typed_data';

final List<({String name, Uint8List bytes})> recordedDownloads = [];

void saveFile(Uint8List bytes, String fileName, String mimeType) =>
    recordedDownloads.add((name: fileName, bytes: bytes));

void Function(Uint8List bytes) openFileLater(
  String fileName,
  String mimeType,
) =>
    (bytes) => recordedDownloads.add((name: fileName, bytes: bytes));
