// REGISTRAR Y ACTUALIZAR ESTUDIANTES

import 'package:flutter/material.dart';
import '../models/estudiante.dart';
import '../controllers/estudiante_controller.dart';

// Pantalla para registrar y editar estudiantes.
class ScreenFormulario extends StatefulWidget {
  // Recibe un estudiante cuando se desea editar.
  final Estudiante? estudiante;

  const ScreenFormulario({
    super.key,
    this.estudiante,
  });

  @override
  State<ScreenFormulario> createState() => _ScreenFormularioState();
}

class _ScreenFormularioState extends State<ScreenFormulario> {
  // Controladores para capturar los datos del formulario.
  final TextEditingController nombresController = TextEditingController();
  final TextEditingController edadController = TextEditingController();
  final TextEditingController celularController = TextEditingController();

  // Controlador que realiza las operaciones con SQLite.
  final EstudianteController estudianteController = EstudianteController();

  // Clave para validar el formulario.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Carrera seleccionada.
  String? carreraSeleccionada;

  // Lista de carreras profesionales.
  final List<String> carreras = [
    'Arquitectura de Plataformas y Servicios de TI',
    'Ingeniería de Sistemas',
    'Ingeniería Civil',
    'Contabilidad',
    'Administración',
  ];

  @override
  void initState() {
    super.initState();

    // Si recibimos un estudiante, cargamos sus datos para editar.
    if (widget.estudiante != null) {
      nombresController.text = widget.estudiante!.nombres;
      edadController.text = widget.estudiante!.edad.toString();
      celularController.text = widget.estudiante!.celular;
      carreraSeleccionada = widget.estudiante!.carrera;
    }
  }

  // Guarda un estudiante nuevo o actualiza uno existente.
  Future<void> guardarEstudiante() async {
    if (!formKey.currentState!.validate()) return;

    final estudiante = Estudiante(
      id: widget.estudiante?.id,
      nombres: nombresController.text.trim(),
      edad: int.parse(edadController.text),
      carrera: carreraSeleccionada!,
      celular: celularController.text.trim(),
    );

    if (widget.estudiante == null) {
      await estudianteController.registrarEstudiante(estudiante);
    } else {
      await estudianteController.actualizarEstudiante(estudiante);
    }

    if (!mounted) return;

    // Regresa a la pantalla anterior indicando que se guardó.
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    // Liberamos los controladores al cerrar la pantalla.
    nombresController.dispose();
    edadController.dispose();
    celularController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determina si el formulario es para registrar o editar.
    final bool esEdicion = widget.estudiante != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          esEdicion ? 'Editar estudiante' : 'Registrar estudiante',
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Campo de nombres y apellidos.
              TextFormField(
                controller: nombresController,
                decoration: const InputDecoration(
                  labelText: 'Nombres y apellidos',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Ingrese los nombres y apellidos';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Campo de edad.
              TextFormField(
                controller: edadController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Edad',
                  prefixIcon: Icon(Icons.cake),
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Ingrese la edad';
                  }

                  final edad = int.tryParse(valor);

                  if (edad == null || edad <= 0) {
                    return 'Ingrese una edad válida';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Lista desplegable para seleccionar la carrera.
              DropdownButtonFormField<String>(
                initialValue: carreraSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Carrera profesional',
                  prefixIcon: Icon(Icons.school),
                  border: OutlineInputBorder(),
                ),
                items: carreras.map((carrera) {
                  return DropdownMenuItem(
                    value: carrera,
                    child: Text(carrera),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    carreraSeleccionada = valor;
                  });
                },
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Seleccione una carrera';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Campo de número de celular.
              TextFormField(
                controller: celularController,
                keyboardType: TextInputType.phone,
                maxLength: 9,
                decoration: const InputDecoration(
                  labelText: 'Número de celular',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Ingrese el número de celular';
                  }

                  if (!RegExp(r'^\d{9}$').hasMatch(valor.trim())) {
                    return 'Ingrese 9 dígitos';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Botón para guardar o actualizar.
              ElevatedButton.icon(
                onPressed: guardarEstudiante,
                icon: Icon(
                  esEdicion ? Icons.save : Icons.person_add,
                ),
                label: Text(
                  esEdicion ? 'Actualizar estudiante' : 'Guardar estudiante',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
