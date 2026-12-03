// EJECUTAR LA OPERACION CRUD

import '../database/database_helper.dart';
import '../models/estudiante.dart';

// Controlador encargado de realizar las operaciones CRUD.
class EstudianteController {

  // Obtiene la conexión con la base de datos.
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  // CREATE: Registrar un estudiante.
  Future<int> registrarEstudiante(Estudiante estudiante) async {

    final db = await _databaseHelper.database;

    return await db.insert(
      'estudiantes',
      estudiante.toMap(),
    );
  }

  // READ: Listar todos los estudiantes.
  Future<List<Estudiante>> listarEstudiantes() async {

    final db = await _databaseHelper.database;

    final resultado = await db.query(
      'estudiantes',
      orderBy: 'id DESC',
    );

    return resultado.map((mapa) {
      return Estudiante.fromMap(mapa);
    }).toList();
  }

  // READ: Buscar un estudiante por nombre o código.
  Future<List<Estudiante>> buscarEstudiante(String texto) async {

    final db = await _databaseHelper.database;

    final resultado = await db.query(
      'estudiantes',
      where: 'CAST(id AS TEXT) LIKE ? OR nombres LIKE ?',
      whereArgs: ['%$texto%', '%$texto%'],
      orderBy: 'id DESC',
    );

    return resultado.map((mapa) {
      return Estudiante.fromMap(mapa);
    }).toList();
  }

  // UPDATE: Actualizar los datos de un estudiante.
  Future<int> actualizarEstudiante(Estudiante estudiante) async {

    final db = await _databaseHelper.database;

    return await db.update(
      'estudiantes',
      estudiante.toMap(),
      where: 'id = ?',
      whereArgs: [estudiante.id],
    );
  }

  // DELETE: Eliminar un estudiante por su código.
  Future<int> eliminarEstudiante(int id) async {

    final db = await _databaseHelper.database;

    return await db.delete(
      'estudiantes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
