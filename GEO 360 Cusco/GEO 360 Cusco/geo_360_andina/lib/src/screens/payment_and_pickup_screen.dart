import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geo_360_andina/src/screens/success_screen.dart';
import '../models/cart_model.dart';

// Enum para gestionar los métodos de pago de forma clara.
enum PaymentMethod { yape, plin, cash, card, none }

class PaymentAndPickupScreen extends StatefulWidget {
  final List<CartItem> items;
  final String pickupEstimate;

  const PaymentAndPickupScreen(
      {Key? key, required this.items, this.pickupEstimate = '10 minutos'})
      : super(key: key);

  @override
  State<PaymentAndPickupScreen> createState() => _PaymentAndPickupScreenState();
}

class _PaymentAndPickupScreenState extends State<PaymentAndPickupScreen> {
  bool _isLoading = false;
  PaymentMethod _selectedMethod = PaymentMethod.none;

  double get total => widget.items.fold(0.0, (s, i) => s + i.price);

  Future<void> _confirmAndCreateReservations() async {
    setState(() => _isLoading = true);

    final String guestUserId = 'GUEST_${DateTime.now().millisecondsSinceEpoch}';
    final String orderId = FirebaseFirestore.instance.collection('orders').doc().id;

    try {
      final batch = FirebaseFirestore.instance.batch();

      for (final item in widget.items) {
        final docRef = FirebaseFirestore.instance.collection('reservations').doc();
        batch.set(docRef, {
          'businessId': item.businessId,
          'businessName': item.businessName,
          'productName': item.productName,
          'price': item.price,
          'orderId': orderId,
          'userId': guestUserId,
          'userEmail': 'guest@geo360.com',
          'isGuest': true,
          'status': 'Pending Pickup',
          'createdAt': FieldValue.serverTimestamp(),
          'receiptUrl': null,
        });
      }

      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Reserva creada con éxito!')),
        );
        // Navegar a la pantalla de éxito y limpiar el stack anterior.
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const SuccessScreen(pickupEstimate: '7 minutos')),
          (route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ocurrió un error: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pago y Recogida')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total a Pagar: S/ ${total.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const Text(
              'Selecciona un método de pago:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  _buildPaymentMethodTile(
                    'Yape', 'assets/images/yape_logo.png', PaymentMethod.yape),
                  _buildPaymentMethodTile(
                    'Plin', 'assets/images/plin_logo.png', PaymentMethod.plin),
                  _buildPaymentMethodTile(
                    'Efectivo', null, PaymentMethod.cash),
                  _buildPaymentMethodTile(
                    'Tarjeta (Crédito/Débito)', null, PaymentMethod.card),
                  
                  // Contenido dinámico basado en la selección
                  _buildPaymentDetails(),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: (_isLoading || _selectedMethod == PaymentMethod.none)
                    ? null
                    : _confirmAndCreateReservations,
                child: _isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : const Text('Confirmar Pago y Recoger'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile(String title, String? logoPath, PaymentMethod method) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: RadioListTile<PaymentMethod>(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        value: method,
        groupValue: _selectedMethod,
        onChanged: (value) {
          setState(() {
            _selectedMethod = value ?? PaymentMethod.none;
          });
        },
        activeColor: Theme.of(context).primaryColor,
      ),
    );
  }

  Widget _buildPaymentDetails() {
    switch (_selectedMethod) {
      case PaymentMethod.yape:
        return _buildQrDisplay('YAPE', 'assets/images/qr_maxwell_yape.jpg');
      case PaymentMethod.plin:
        return _buildQrDisplay('PLIN', 'assets/images/qr_maxwell_yape.jpg'); // Placeholder
      case PaymentMethod.cash:
        return _buildInfoMessage('Pagarás S/ ${total.toStringAsFixed(2)} en el local. Por favor, trae el monto exacto o sencillo.');
      case PaymentMethod.card:
        return _buildInfoMessage('Próximamente: Recarga y Pago con Tarjeta VISA/Mastercard.');
      default:
        return const SizedBox.shrink(); // No muestra nada si no hay selección
    }
  }

  Widget _buildQrDisplay(String title, String assetPath) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Column(
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Image.asset(assetPath, height: 250, fit: BoxFit.contain),
        ],
      ),
    );
  }

  Widget _buildInfoMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.symmetric(vertical: 24.0),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.5)),
      ),
    );
  }
}