import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: Colors.grey[50],
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      backgroundColor: Colors.grey[100],
      body: ListView(
        padding: const EdgeInsets.all(12.0),
        children: [
          // TAREA 3: Tarjeta de Información Básica
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Información Básica', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(height: 24),
                  _buildInfoRow(Icons.person_outline, 'Nombre', user?.displayName ?? 'Maxwell Rodrigo Arias Mena'),
                  _buildInfoRow(Icons.badge_outlined, 'Documento', '72089373'),
                  _buildInfoRow(Icons.phone_outlined, 'Teléfono', '971 431 359'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // TAREA 3: Tarjeta de Monedero/Cuenta
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Monedero y Cupones', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(height: 24),
                  _buildInfoRow(Icons.account_balance_wallet_outlined, 'Saldo disponible', 'S/ 0.00'),
                  ListTile(
                    leading: const Icon(Icons.local_offer_outlined, color: Colors.deepOrangeAccent),
                    title: const Text('Mis Cupones'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // Placeholder para navegar a la pantalla de cupones
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Función no implementada')));
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // TAREA 3: Tarjeta de Historial y Soporte
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined, color: Colors.blueAccent),
                  title: const Text('Últimos Pedidos'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Navegar a la pantalla de órdenes (que ya existe en el BottomNav)
                    // Esta es una forma de accederla desde el perfil.
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Navegando a órdenes...')));
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.support_agent_outlined, color: Colors.green),
                  title: const Text('Soporte Técnico'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Placeholder para contactar a soporte
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Función no implementada')));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600]),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}
