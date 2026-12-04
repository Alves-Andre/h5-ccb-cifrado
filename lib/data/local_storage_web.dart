import 'dart:js_interop';

@JS('window.localStorage')
external _JSStorage? get _localStorage;

extension type _JSStorage(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
  external void removeItem(String key);
}

Future<String?> readValue(String key) async {
  try {
    return _localStorage?.getItem(key);
  } catch (_) {
    return null;
  }
}

Future<void> writeValue(String key, String value) async {
  try {
    _localStorage?.setItem(key, value);
  } catch (_) {
    // Ignora falhas de quota/modo privado no navegador
  }
}

Future<void> removeValue(String key) async {
  try {
    _localStorage?.removeItem(key);
  } catch (_) {
    // Ignora falhas de remoção
  }
}
