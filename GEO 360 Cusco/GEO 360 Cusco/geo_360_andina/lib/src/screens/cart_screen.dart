import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cart_model.dart';
import 'payment_and_pickup_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Sintaxis corregida para acceder al provider y escuchar cambios.
    final cartModel = Provider.of<CartModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito de Compras'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Limpiar Carrito',
            // CORRECCIÓN: Usar 'cartModel' en lugar de 'cart' y llamar a clear().
            onPressed: cartModel.items.isEmpty ? null : () {
              cartModel.clear();
            },
          ),
        ],      ),
      body: Column(
        children: [
          Expanded(
            child: cartModel.items.isEmpty ? const Center(child: Text('Tu carrito está vacío')) : ListView.builder(
              itemCount: cartModel.items.length,
              itemBuilder: (context, index) {
                final item = cartModel.items[index];
                return ListTile(
                  title: Text(item.productName),
                  subtitle: Text(
                      '${item.businessName} - S/ ${item.price.toStringAsFixed(2)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () {
                      cartModel.removeAt(index);
                    },
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Total: S/ ${cartModel.subtotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ElevatedButton( // REVISIÓN: Se mantiene sin const por la lógica interna.
                  onPressed: cartModel.items.isEmpty
                      ? null
                      : () async {
                          // CORRECCIÓN: Asegurar que la lista sea del tipo correcto.
                          final itemsToPay = List<CartItem>.from(cartModel.items); 
                          await Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => PaymentAndPickupScreen(
                                  items: itemsToPay,
                                  pickupEstimate: '10 minutos')));
                        },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Pagar y Reservar',
                      style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}