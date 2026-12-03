// MOSTRAR Y BUSCAR ESTUDIANTES

import 'package:flutter/material.dart';

import '../controllers/estudiante_controller.dart';
import '../models/estudiante.dart';
import 'screen_formulario.dart';

// Pantalla principal para administrar estudiantes.
class ScreenEstudiantes extends StatefulWidget {
  const ScreenEstudiantes({super.key});

  @override
  State<ScreenEstudiantes> createState() => _ScreenEstudiantesState();
}

class _ScreenEstudiantesState extends State<ScreenEstudiantes> {

  // Controlador para realizar las operaciones CRUD.
  final EstudianteController estudianteController =
      EstudianteController();

  // Controlador para el campo de búsqueda.
  final TextEditingController buscarController =
      TextEditingController();

  // Lista que almacena los estudiantes.
  List<Estudiante> estudiantes = [];

  // Variable para mostrar el indicador de carga.
  bool cargando = true;

  @override
  void initState() {
    super.initState();

    // Cargamos los estudiantes al iniciar la pantalla.
    cargarEstudiantes();
  }

  // Obtiene todos los estudiantes de SQLite.
  Future<void> cargarEstudiantes() async {
    setState(() {
      cargando = true;
    });

    final resultado =
        await estudianteController.listarEstudiantes();

    if (!mounted) return;

    setState(() {
      estudiantes = resultado;
      cargando = false;
    });
  }

  // Busca estudiantes por nombre o código.
  Future<void> buscarEstudiantes(String texto) async {
    final resultado = texto.trim().isEmpty
        ? await estudianteController.listarEstudiantes()
        : await estudianteController.buscarEstudiante(texto.trim());

    if (!mounted) return;

    setState(() {
      estudiantes = resultado;
    });
  }

  // Abre el formulario para registrar un estudiante.
  Future<void> registrarEstudiante() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ScreenFormulario(),
      ),
    );

    // Actualizamos la lista si se guardó un estudiante.
    if (resultado == true) {
      cargarEstudiantes();
    }
  }

  // Abre el formulario para editar un estudiante.
  Future<void> editarEstudiante(Estudiante estudiante) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScreenFormulario(
          estudiante: estudiante,
        ),
      ),
    );

    // Actualizamos la lista si se modificaron los datos.
    if (resultado == true) {
      cargarEstudiantes();
    }
  }

  // Muestra una confirmación antes de eliminar.
  Future<void> confirmarEliminar(Estudiante estudiante) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar estudiante'),
          content: Text(
            '¿Está seguro de eliminar a ${estudiante.nombres}?',
          ),
          actions: [
            // Botón para cancelar.
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),

            // Botón para confirmar la eliminación.
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    // Si el usuario confirma, eliminamos el registro.
    if (confirmar == true) {
      await estudianteController.eliminarEstudiante(
        estudiante.id!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Estudiante eliminado correctamente'),
        ),
      );

      // Actualizamos la lista después de eliminar.
      await cargarEstudiantes();

      // Si había un texto de búsqueda, volvemos a filtrar.
      if (buscarController.text.isNotEmpty) {
        await buscarEstudiantes(buscarController.text);
      }
    }
  }

  @override
  void dispose() {
    // Liberamos el controlador de búsqueda.
    buscarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // Barra superior de la aplicación.
      appBar: AppBar(
        title: const Text('Sistema de estudiantes'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      // Contenido principal.
      body: Column(
        children: [

          // Campo para buscar estudiantes.
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: buscarController,
              onChanged: buscarEstudiantes,
              decoration: InputDecoration(
                labelText: 'Buscar por nombre o código',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    buscarController.clear();
                    buscarEstudiantes('');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Título de la lista.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lista de estudiantes',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Cantidad de estudiantes registrados.
                Text(
                  'Total: ${estudiantes.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Lista de estudiantes.
          Expanded(
            child: cargando
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : estudiantes.isEmpty
                    ? const Center(
                        child: Text(
                          'No se encontraron estudiantes',
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        itemCount: estudiantes.length,
                        itemBuilder: (context, index) {

                          // Obtenemos el estudiante actual.
                          final estudiante = estudiantes[index];

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            child: ListTile(

                              // Código autogenerado.
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                child: Text(
                                  '${estudiante.id}',
                                ),
                              ),

                              // Nombre del estudiante.
                              title: Text(
                                estudiante.nombres,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              // Información adicional.
                              subtitle: Text(
                                'Edad: ${estudiante.edad}\n'
                                'Carrera: ${estudiante.carrera}\n'
                                'Celular: ${estudiante.celular}',
                              ),

                              isThreeLine: true,

                              // Botones de editar y eliminar.
                              trailing: PopupMenuButton<String>(
                                onSelected: (opcion) {
                                  if (opcion == 'editar') {
                                    editarEstudiante(estudiante);
                                  } else if (opcion == 'eliminar') {
                                    confirmarEliminar(estudiante);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'editar',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.edit,
                                          color: Colors.blue,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Editar'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'eliminar',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Eliminar'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),

      // Botón flotante para registrar estudiantes.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: registrarEstudiante,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Registrar'),
      ),
    );
  }
}
