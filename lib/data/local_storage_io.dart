import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart';

Map<String, String>? _cache;

Future<File?> _getPrefsFile() async {
  try {
    final basePath = Platform.environment['APPDATA'] ??
        Platform.environment['XDG_DATA_HOME'] ??
        Platform.environment['HOME'] ??
        Directory.systemTemp.path;
    final appDir = Directory(join(basePath, 'h5_ccb_cifra'));
    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }
    return File(join(appDir.path, 'h5_ccb_cifra_prefs.json'));
  } catch (_) {
    return null;
  }
}

Future<Map<String, String>> _loadMap() async {
  if (_cache != null) return _cache!;
  final map = <String, String>{};
  final file = await _getPrefsFile();
  if (file != null && await file.exists()) {
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map) {
        decoded.forEach((k, v) {
          if (k is String && v is String) {
            map[k] = v;
          }
        });
      }
    } catch (_) {
      // Ignora arquivo corrompido
    }
  }
  _cache = map;
  return map;
}

Future<void> _saveMap(Map<String, String> map) async {
  final file = await _getPrefsFile();
  if (file != null) {
    try {
      await file.writeAsString(jsonEncode(map));
    } catch (_) {
      // Mantém em memória caso não consiga gravar em disco
    }
  }
}

Future<String?> readValue(String key) async {
  final map = await _loadMap();
  return map[key];
}

Future<void> writeValue(String key, String value) async {
  final map = await _loadMap();
  map[key] = value;
  await _saveMap(map);
}

Future<void> removeValue(String key) async {
  final map = await _loadMap();
  map.remove(key);
  await _saveMap(map);
}
