// INICIAR LA APLICACION
import 'package:flutter/material.dart';
import 'screens/screen_estudiantes.dart';

// Punto de inicio de la aplicación.
void main() // inicia la aplicacion
{
  runApp(const MyApp()); // ejecuta nuestro proyecto Flutter
}

// Clase principal de la aplicación.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(                 // configura la aplicación
      debugShowCheckedModeBanner: false,

      // Nombre de la aplicación.
      title: 'Sistema de Registro de Estudiantes',

      // Configuración del diseño visual.
      theme: ThemeData(    // ThemeData: establece el diseño visual
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),

      // Primera pantalla que se mostrará.
      home: const ScreenEstudiantes(), //muestra la pantalla de administración de estudiantes
    );
  }
}

