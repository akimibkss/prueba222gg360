import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({Key? key, required this.orderId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles del Pedido'),
      ),
      body: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
        future: FirebaseFirestore.instance
            .collection('reservations')
            .where('orderId', isEqualTo: orderId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No se encontraron detalles para este pedido.'));
          }

          final items = snapshot.data!.docs;
          final firstItemData = items.first.data();
          final businessName = firstItemData['businessName'] as String? ?? 'Negocio no especificado';
          final businessId = firstItemData['businessId'] as String?;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Text(
                businessName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (businessId != null)
                FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  future: FirebaseFirestore.instance.collection('businesses').doc(businessId).get(),
                  builder: (context, businessSnapshot) {
                    if (businessSnapshot.connectionState == ConnectionState.done && businessSnapshot.hasData) {
                      final address = businessSnapshot.data!.data()?['address'] as String? ?? 'Dirección no disponible';
                      return _buildInfoRow(Icons.location_on_outlined, 'Recoger en:', address);
                    }
                    return _buildInfoRow(Icons.location_on_outlined, 'Recoger en:', 'Cargando dirección...');
                  },
                ),
              const Divider(height: 32),
              Text(
                'Resumen del Pedido',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final itemData = items[index].data();
                    final productName = itemData['productName'] as String? ?? 'Producto';
                    final price = (itemData['price'] as num?)?.toDouble() ?? 0.0;
                    return ListTile(
                      title: Text(productName),
                      trailing: Text('S/ ${price.toStringAsFixed(2)}'),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey[600], size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ],
    );
  }
}