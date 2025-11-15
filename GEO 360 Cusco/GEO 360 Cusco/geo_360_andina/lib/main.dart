import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:geo_360_andina/firebase_options.dart';
import 'src/screens/welcome_screen.dart';
import 'src/models/cart_model.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget { const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Definición del color de marca: Azul Vibrante (#0F67FF)
    const Color primaryColor = Color(0xFF0F67FF);

    // Corrección de sintaxis y uso de ChangeNotifierProvider para el estado del carrito
    return ChangeNotifierProvider(
      create: (context) => CartModel(),
      child: MaterialApp(
        title: 'GEO 360 Andina',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 2,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        // El FutureBuilder verifica la conexión a Firebase antes de mostrar la pantalla de bienvenida
        home: FutureBuilder(
          future: Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              // TAREA 3: Asegura que la aplicación inicie en la WelcomeScreen.
              return const WelcomeScreen(); 
            }
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          },
        ),
      ),
    );
  }
}