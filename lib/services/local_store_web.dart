import 'package:web/web.dart' as web;

String? readLocal(String key) {
  try {
    return web.window.localStorage.getItem(key);
  } catch (_) {
    return null; // storage disabled (private mode): behave as empty
  }
}

void writeLocal(String key, String? value) {
  try {
    if (value == null) {
      web.window.localStorage.removeItem(key);
    } else {
      web.window.localStorage.setItem(key, value);
    }
  } catch (_) {
    // storage disabled or full: the data just isn't kept
  }
}
