import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart'; // Para simular subida
import 'package:geo_360_andina/src/screens/create_offer_screen.dart';
import 'package:geo_360_andina/src/screens/product_editor_screen.dart';
import 'package:geo_360_andina/src/screens/vendor_orders_screen.dart';

class VendorHomeScreen extends StatefulWidget {
  final String businessId;
  const VendorHomeScreen({Key? key, required this.businessId}) : super(key: key);

  @override
  _VendorHomeScreenState createState() => _VendorHomeScreenState();
}

class _VendorHomeScreenState extends State<VendorHomeScreen> {
  bool _isStoreOpen = false; // Estado local para la simulación

  // TAREA 6: Simulación de subida de fotos
  Future<void> _simulateImageUpload(String message) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);

    // No se sube nada, solo se muestra el mensaje de éxito si el usuario selecciona un archivo.
    if (result != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // TAREA 4: AppBar con título "Panel de Vendedor".
        title: const Text('Panel de Vendedor'),
        backgroundColor: Colors.grey[50],
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      backgroundColor: Colors.grey[100],
      body: ListView(
        padding: const EdgeInsets.all(12.0),
        children: [
          // TAREA 1: Dashboard de Resumen
          _buildSummaryDashboard(),
          const SizedBox(height: 16),

          // TAREA 2: Control de Estado del Negocio (Simulado)
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              title: const Text('Estado del Negocio', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(_isStoreOpen ? 'Abierto' : 'Cerrado'),
              value: _isStoreOpen,
              activeColor: Colors.green,
              inactiveThumbColor: Colors.red,
              onChanged: (bool value) {
                setState(() => _isStoreOpen = value);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Estado actualizado a ${_isStoreOpen ? 'Abierto' : 'Cerrado'}'),
                    backgroundColor: _isStoreOpen ? Colors.green : Colors.red,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // TAREA 3, 4 y 5: Gestión y Pedidos
          _buildSectionCard(
            children: [
              _buildVendorTile(context, icon: Icons.menu_book_outlined, title: 'Actualizar Menú y Precios', onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductEditorScreen(businessId: widget.businessId)));
              }),
              _buildVendorTile(context, icon: Icons.star_outline, title: 'Crear Oferta/Promoción', onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => CreateOfferScreen(businessId: widget.businessId)));
              }),
              // TAREA 5: Badge de notificación
              Badge(
                label: const Text('3'),
                child: _buildVendorTile(context, icon: Icons.receipt_long_outlined, title: 'Ver Pedidos Pendientes', onTap: () {
                   Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VendorOrdersScreen()));
                }),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // TAREA 6: Simulación de Subida de Fotos
          _buildSectionCard(
            children: [
               _buildVendorTile(context, icon: Icons.photo_camera_outlined, title: 'Subir Foto del Menú del Día', onTap: () => _simulateImageUpload('Foto del menú del día subida con éxito.')),
              _buildVendorTile(context, icon: Icons.qr_code_scanner, title: 'Actualizar QR de Yape', onTap: () => _simulateImageUpload('QR de Yape actualizado con éxito.')),
              _buildVendorTile(context, icon: Icons.qr_code_scanner, title: 'Actualizar QR de Plin', onTap: () => _simulateImageUpload('QR de Plin actualizado con éxito.')),
              _buildVendorTile(context, icon: Icons.history, title: 'Ver Ventas Pasadas', onTap: () {}),
            ],
          ),
        ],
      ),
    );
  }

  // Widget para el dashboard de resumen (Tarea 1)
  Widget _buildSummaryDashboard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Ventas de Hoy', 'S/ 120.50', Colors.green),
            const VerticalDivider(width: 20, thickness: 1),
            _buildStatItem('Pedidos Pendientes', '3', Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: List.generate(children.length, (index) {
          return Column(
            children: [
              children[index],
              if (index < children.length - 1) const Divider(height: 1, indent: 16, endIndent: 16),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildVendorTile(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}