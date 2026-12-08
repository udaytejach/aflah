import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

final List<({String name, Uint8List bytes})> recordedDownloads = [];

String _url(Uint8List bytes, String mimeType) => web.URL.createObjectURL(
  web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType)),
);

void _revokeLater(String url) => Future.delayed(
  const Duration(minutes: 2),
  () => web.URL.revokeObjectURL(url),
);

/// Downloads the file.
void saveFile(Uint8List bytes, String fileName, String mimeType) {
  final url = _url(bytes, mimeType);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body!.appendChild(anchor);
  anchor.click();
  anchor.remove();
  _revokeLater(url);
}

/// Opens a tab now, while the click still counts as the person's own (so
/// pop-up blockers allow it), and returns a function that shows the file in
/// it once ready. Falls back to a download if the tab was blocked.
void Function(Uint8List bytes) openFileLater(String fileName, String mimeType) {
  final tab = web.window.open('', '_blank');
  return (bytes) {
    if (tab == null) return saveFile(bytes, fileName, mimeType);
    final url = _url(bytes, mimeType);
    tab.location.href = url;
    _revokeLater(url);
  };
}
