import 'dart:async';
import 'package:flutter/material.dart';
import 'order_details_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// La pantalla de órdenes ahora es una de las 5 pestañas principales.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({Key? key}) : super(key: key);

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  Timer? _timer;
  Duration _duration = const Duration(minutes: 7);

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _timer?.cancel();
        return;
      }
      if (_duration.inSeconds > 0) {
        setState(() {
          _duration = _duration - const Duration(seconds: 1);
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Guest-friendly: show recent reservations (public) without requiring auth.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pedidos'),
        backgroundColor: Colors.grey[50],
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      backgroundColor: Colors.grey[100],
      body: StreamBuilder<QuerySnapshot>(
        // Consulta limitada a los 5 pedidos más recientes
        stream: FirebaseFirestore.instance
            .collection('reservations')
            .orderBy('createdAt', descending: true)
            .limit(5).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return const Center(child: Text('Error al cargar órdenes'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text('Aún no tienes pedidos.'));
          }

          final latestOrder = docs.first.data() as Map<String, dynamic>;
          final latestOrderStatus = latestOrder['status']?.toString() ?? '';
          final historyOrders = docs.skip(1).toList();

          final bool isLatestOrderPending = latestOrderStatus == 'Pending Pickup' || latestOrderStatus == 'Pending Payment';

          return ListView(
            padding: const EdgeInsets.all(12.0),
            children: [
              // TAREA: Pedido Actual
              if (isLatestOrderPending)
                Card(
                  color: Colors.blue.shade50,
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      final orderId = latestOrder['orderId'] as String?;
                      if (orderId != null) {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => OrderDetailsScreen(orderId: orderId),
                        ));
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                      child: Column(
                        children: [
                          const Text('Tu pedido estará listo en:', style: TextStyle(fontSize: 18, color: Colors.black87)),
                          const SizedBox(height: 12),
                          Text(
                            _formatDuration(_duration),
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],),
                    ),
                  ),
                ),
              
              if (isLatestOrderPending) const SizedBox(height: 20),

              // TAREA: Historial de Pedidos
              const Text('Historial de Pedidos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                clipBehavior: Clip.antiAlias,
                child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 16, endIndent: 16),
                    itemBuilder: (context, index) {
                      final d = docs[index].data() as Map<String, dynamic>;
                      return _buildOrderTile(context, d, docs[index].id);
                    },
                  ),
              ),

              const SizedBox(height: 24),
              const Text('Sugerencias de Pedidos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 12),
              SizedBox(
                height: 110,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildSuggestionCard(context, 'Menú Ejecutivo', Icons.restaurant_menu_outlined),
                    const SizedBox(width: 12),
                    _buildSuggestionCard(context, 'Impresión Express', Icons.print_outlined),
                    const SizedBox(width: 12),
                    _buildSuggestionCard(context, 'Botica Rápida', Icons.local_pharmacy_outlined),
                    const SizedBox(width: 12),
                    _buildSuggestionCard(context, 'Corte de Cabello', Icons.cut_outlined),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrderTile(BuildContext context, Map<String, dynamic> data, String docId) {
    final product = data['productName'] ?? 'Producto desconocido';
    final business = data['businessName'] ?? 'Negocio desconocido';
    final price = (data['price'] as num?)?.toStringAsFixed(2) ?? '0.00';
    final status = data['status']?.toString() ?? 'Estado desconocido';
    final orderId = data['orderId'] as String?;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Text(product, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
      subtitle: Text('$business - $status', style: TextStyle(color: Colors.grey[600])),
      trailing: Text('S/ $price', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 15)),
      onTap: () {
        if (orderId != null) {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(orderId: orderId),
          ));
        }
      },
    );
  }

  Widget _buildSuggestionCard(BuildContext context, String title, IconData icon) {
    return SizedBox(
      width: 120,
      child: Card(
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            // Placeholder: Navegar a la pantalla de negocios o una categoría específica
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Buscando: $title')));
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Theme.of(context).primaryColor),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
