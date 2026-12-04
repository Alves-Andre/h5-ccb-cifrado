import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:h5_ccb_cifra/data/datahinos.dart';
import 'package:h5_ccb_cifra/data/local_storage.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final _databaseName = "hinos_database.db";
  static final _databaseVersion = 1;

  static final table = 'hinos';
  static final columnId = '_id';
  static final columnNumber = 'numero';
  static final columnTitle = 'titulo';
  static final columnFavorite = 'favorito';

  static final cifraTable = 'cifra';
  static final cifraColumnId = '_id';
  static final cifraColumnNumber = 'numero';
  static final cifraColumnCifra = 'cifra';

  // Call initializeX() before using x
  DatabaseHelper.initializeDatabase();

  // torna esta classe singleton
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  bool get _useSqflite =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  // Armazenamento persistente para Web/PWA (localStorage) e Windows/Linux (arquivo local)
  static const String _favoritesStorageKey = 'h5_favorites';
  static bool _fallbackLoaded = false;
  static final Set<int> _fallbackFavorites = <int>{};

  Future<File?> _getLegacyFavoritesFile() async {
    if (kIsWeb) return null;
    try {
      final basePath = Platform.environment['APPDATA'] ??
          Platform.environment['XDG_DATA_HOME'] ??
          Platform.environment['HOME'] ??
          Directory.systemTemp.path;
      return File(join(basePath, 'h5_ccb_cifra', 'hinos_favorites.json'));
    } catch (_) {
      return null;
    }
  }

  Future<void> _ensureFallbackLoaded() async {
    if (_fallbackLoaded) return;
    _fallbackLoaded = true;

    String? content = await LocalStorage.read(_favoritesStorageKey);
    if (content == null && !kIsWeb) {
      final legacyFile = await _getLegacyFavoritesFile();
      if (legacyFile != null && await legacyFile.exists()) {
        try {
          content = await legacyFile.readAsString();
          await LocalStorage.write(_favoritesStorageKey, content);
        } catch (_) {
          // Ignora erro ao migrar arquivo antigo
        }
      }
    }

    if (content != null && content.isNotEmpty) {
      try {
        final decoded = jsonDecode(content);
        if (decoded is List) {
          _fallbackFavorites
            ..clear()
            ..addAll(decoded.whereType<num>().map((n) => n.toInt()));
        }
      } catch (_) {
        // Ignora dados corrompidos e mantém favoritos vazios
      }
    }
  }

  Future<void> _saveFallbackFavorites() async {
    final encoded = jsonEncode(_fallbackFavorites.toList());
    await LocalStorage.write(_favoritesStorageKey, encoded);
  }

  List<Map<String, dynamic>> _buildFallbackHinosList() {
    final hinos = listaHinos.asMap().entries.map((entry) {
      final number = entry.value['number'] as int;
      final title = entry.value['title'] as String;
      return <String, dynamic>{
        columnId: entry.key + 1,
        columnNumber: number,
        columnTitle: title,
        columnFavorite: _fallbackFavorites.contains(number) ? 1 : 0,
      };
    }).toList();
    hinos.sort(
      (a, b) => (a[columnNumber] as int).compareTo(b[columnNumber] as int),
    );
    return hinos;
  }

  // tem apenas uma referência ao banco de dados
  static Database? _database;
  Future<Database?> get database async {
    if (_database != null) return _database;
    // instantâneo não nulo, inicialize o banco de dados
    _database = await _initDatabase();
    return _database;
  }

  // inicializar o banco de dados
  _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(path,
        version: _databaseVersion, onCreate: _onCreate);
  }

  // excluir banco de dados
  Future<void> deletarBanco() async {
    if (!_useSqflite) {
      _fallbackFavorites.clear();
      _fallbackLoaded = false;
      await LocalStorage.remove(_favoritesStorageKey);
      final legacyFile = await _getLegacyFavoritesFile();
      if (legacyFile != null && await legacyFile.exists()) {
        await legacyFile.delete();
      }
      return;
    }
    // Obtenha o caminho do banco de dados
    String path = join(await getDatabasesPath(), _databaseName);
    // Exclua o banco de dados
    await deleteDatabase(path);
    // Defina o banco de dados como nulo
    _database = null;
  }

  // método onCreate, que é chamado apenas da primeira vez que o banco de dados é criado
  Future _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE $table (
            $columnId INTEGER PRIMARY KEY,
            $columnNumber INTEGER NOT NULL,
            $columnTitle TEXT NOT NULL,
            $columnFavorite INTEGER NOT NULL
          )
        ''');

    await db.execute('''
          CREATE TABLE $cifraTable (
            $cifraColumnId INTEGER PRIMARY KEY,
            $cifraColumnNumber INTEGER NOT NULL,
            $cifraColumnCifra TEXT
          )
        ''');

    // Insira os hinos padrão
    await _insertDefaultHinos(db);
  }

  Future _insertDefaultHinos(Database db) async {
    for (var hino in listaHinos) {
      await db.insert(table, {
        columnNumber: hino['number'],
        columnTitle: hino['title'],
        columnFavorite: 0,
      });
    }
  }

  // Método de consulta para buscar todos os hinos em ordem crescente de número
  Future<List<Map<String, dynamic>>> queryAllHinos() async {
    if (!_useSqflite) {
      await _ensureFallbackLoaded();
      return _buildFallbackHinosList();
    }
    Database? db = await instance.database;
    return await db!.query(table, orderBy: '$columnNumber ASC');
  }

  Future<void> toggleFavorite(int numero, bool favorito) async {
    if (!_useSqflite) {
      await _ensureFallbackLoaded();
      if (favorito) {
        _fallbackFavorites.add(numero);
      } else {
        _fallbackFavorites.remove(numero);
      }
      await _saveFallbackFavorites();
      return;
    }
    Database? db = await instance.database;
    await db!.rawUpdate(
      'UPDATE $table SET $columnFavorite = ? WHERE $columnNumber = ?',
      [favorito ? 1 : 0, numero],
    );
  }

  // Método de consulta para buscar um hino específico pelo ID
  Future<Map<String, dynamic>> queryHino(int id) async {
    if (!_useSqflite) {
      await _ensureFallbackLoaded();
      final hinos = _buildFallbackHinosList();
      for (final hino in hinos) {
        if (hino[columnId] == id) {
          return hino;
        }
      }
      throw Exception('Hino não encontrado');
    }
    Database? db = await instance.database;
    List<Map<String, dynamic>> results = await db!.query(table,
        where: '$columnId = ?',
        whereArgs: [id],
        limit: 1); // Limitar a consulta a um resultado
    if (results.isNotEmpty) {
      return results.first;
    } else {
      throw Exception('Hino não encontrado');
    }
  }

  // Método para favoritar ou desfavoritar um hino
  Future<void> toggleFavoriteHino(int id) async {
    if (!_useSqflite) {
      final hino = await queryHino(id);
      final numero = hino[columnNumber] as int;
      final isFavorite = hino[columnFavorite] == 1;
      await toggleFavorite(numero, !isFavorite);
      return;
    }
    Database? db = await instance.database;
    Map<String, dynamic> hino = await queryHino(id);
    bool favorito = hino[columnFavorite] == 1;
    await db!.update(table, {columnFavorite: favorito ? 0 : 1},
        where: '$columnId = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> queryFavoriteHinos() async {
    if (!_useSqflite) {
      await _ensureFallbackLoaded();
      return _buildFallbackHinosList()
          .where((hino) => hino[columnFavorite] == 1)
          .toList();
    }
    Database? db = await instance.database;
    return await db!.query(table, where: '$columnFavorite = 1');
  }
}