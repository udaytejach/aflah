// Small key-value storage that survives page reloads: the browser's
// localStorage on the web, memory elsewhere (tests).
export 'local_store_stub.dart'
    if (dart.library.js_interop) 'local_store_web.dart';
