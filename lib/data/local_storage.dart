import 'local_storage_io.dart'
    if (dart.library.js_interop) 'local_storage_web.dart' as impl;

/// Armazenamento chave-valor persistente:
/// - Web / PWA (Safari iOS, Chrome, Edge): usa `window.localStorage`
/// - Desktop / Mobile: usa arquivo JSON local sem plugins nativos extras
class LocalStorage {
  LocalStorage._();

  static Future<String?> read(String key) => impl.readValue(key);

  static Future<void> write(String key, String value) =>
      impl.writeValue(key, value);

  static Future<void> remove(String key) => impl.removeValue(key);
}
