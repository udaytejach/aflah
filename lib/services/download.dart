// Saves or opens generated files. Browser builds use the browser; other
// platforms (and widget tests) record the file instead.
export 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';
