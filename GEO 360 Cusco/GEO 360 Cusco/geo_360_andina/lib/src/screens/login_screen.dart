import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/images/geo_360_logo.png', height: 120, fit: BoxFit.contain),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Navegar a HomeScreen (sin login)
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                    child: Text('Comenzar', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 12),
                // Google Sign-In removed. You can re-add a button here if needed later.
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    // Placeholder for Facebook sign-in
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Facebook Sign-In not implemented')));
                  },
                  icon: const Text('📘'),
                  label: const Text('Continue with Facebook'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
