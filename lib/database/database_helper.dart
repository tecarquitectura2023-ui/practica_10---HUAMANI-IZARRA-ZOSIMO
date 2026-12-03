// CREAR Y ADMINISTRAR LAS BADE DE DATOS SQLite

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// Clase encargada de administrar la base de datos SQLite.
class DatabaseHelper {

  // Instancia única de la clase.
  static final DatabaseHelper instance = DatabaseHelper._init();

  // Variable que almacena la conexión a la base de datos.
  static Database? _database;

  // Constructor privado.
  DatabaseHelper._init();

  // Obtiene la base de datos o la crea si todavía no existe.
  Future<Database> get database async {

    if (_database != null) return _database!;

    _database = await _initDB('estudiantes.db');

    return _database!;
  }

  // Inicializa la base de datos.
  Future<Database> _initDB(String filePath) async {

    final dbPath = await getDatabasesPath();
    final pathCompleto = join(dbPath, filePath);

    return await openDatabase(
      pathCompleto,
      version: 1,
      onCreate: _crearDB,
    );
  }

  // Crea la tabla estudiantes.
  Future<void> _crearDB(Database db, int version) async {

    await db.execute('''
      CREATE TABLE estudiantes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombres TEXT NOT NULL,
        edad INTEGER NOT NULL,
        carrera TEXT NOT NULL,
        celular TEXT NOT NULL
      )
    ''');
  }
}
