import 'package:flutter/material.dart';
import 'package:geo_360_andina/src/screens/home_screen.dart';
import 'package:geo_360_andina/src/screens/vendor_login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        // CORRECCIÓN: Se envuelve en SingleChildScrollView para evitar el desbordamiento.
        child: SingleChildScrollView(
          child: Container(
            // Se usa un Container para poder centrar el contenido en pantallas grandes.
            constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height - kToolbarHeight),
            padding: const EdgeInsets.all(24.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // TAREA 2: Mostrar el logo de GEO 360 ANDINA.
                  Image.asset(
                    'assets/images/geo_360_logo.png',
                    width: MediaQuery.of(context).size.width * 0.6,
                  ),
                  // CORRECCIÓN: Espaciado ajustado a 30.
                  const SizedBox(height: 30),
                  // TAREA 2: Botón para Usuario.
                  ElevatedButton(
                    onPressed: () {
                      // TAREA 3: Navegar a HomeScreen.
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('SOY USUARIO (Alumno)', style: TextStyle(fontSize: 16)),
                  ),
                  const SizedBox(height: 20),
                  // TAREA 2: Botón para Vendedor.
                  ElevatedButton(
                    onPressed: () {
                      // Navegar a la pantalla de login de vendedor.
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const VendorLoginScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('SOY VENDEDOR (Negocio)', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}