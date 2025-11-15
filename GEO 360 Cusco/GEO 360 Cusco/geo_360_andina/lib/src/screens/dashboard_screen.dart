import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bienvenido'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Image.asset(
              'assets/images/fondo_uac.png', // Corregido a .png
              fit: BoxFit.cover,
            ),
          ),
          Container(
            // Overlay oscuro para mejorar legibilidad del texto sobre la imagen
            color: Colors.black.withOpacity(0.4),
          ),
        ],
      ),
    );
  }
}