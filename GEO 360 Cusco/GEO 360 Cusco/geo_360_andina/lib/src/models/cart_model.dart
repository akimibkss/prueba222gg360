import 'package:flutter/foundation.dart';
// Asegura que esta dependencia esté en pubspec.yaml

class CartItem {
  final String businessId;
  final String businessName;
  final String productName;
  final double price;
  final String? imageUrl; // MEJORA: Añadido para mostrar la imagen del producto.

  CartItem({
    required this.businessId,
    required this.businessName,
    required this.productName,
    required this.price,
    this.imageUrl,
  });
}

// Usamos ChangeNotifier para que los widgets puedan escuchar los cambios del carrito.
class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.price);

  void addItem(CartItem item) {
    _items.add(item);
    notifyListeners(); // Notifica a la interfaz que el carrito cambió
  }

  void removeAt(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}