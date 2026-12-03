// DEFINIR LOS DATOS DE CADA ESTUDIANTE
class Estudiante {

  // Código único del estudiante generado por SQLite.
  final int? id;

  // Datos personales del estudiante.
  final String nombres;
  final int edad;
  final String carrera;
  final String celular;

  // Constructor de la clase.
  Estudiante({
    this.id,
    required this.nombres,
    required this.edad,
    required this.carrera,
    required this.celular,
  });

  // Convierte los datos del estudiante en un mapa.
  // Este formato permite guardar la información en SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombres': nombres,
      'edad': edad,
      'carrera': carrera,
      'celular': celular,
    };
  }

  // Convierte un registro de SQLite en un objeto Estudiante.
  factory Estudiante.fromMap(Map<String, dynamic> map) {
    return Estudiante(
      id: map['id'] as int?,
      nombres: map['nombres'] as String,
      edad: map['edad'] as int,
      carrera: map['carrera'] as String,
      celular: map['celular'] as String,
    );
  }
}
