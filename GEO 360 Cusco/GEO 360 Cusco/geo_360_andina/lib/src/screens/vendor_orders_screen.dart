import 'dart:async';
import 'package:flutter/material.dart';

class VendorOrdersScreen extends StatelessWidget {
  const VendorOrdersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Lista de pedidos simulados
    final List<Map<String, dynamic>> simulatedOrders = [
      {'productName': 'Menú Ejecutivo', 'studentName': 'Maxwell Rodrigo Arias Mena', 'pickupTime': 7},
      {'productName': 'Copia a Color (x10)', 'studentName': 'Ana García', 'pickupTime': 5},
      {'productName': 'Jugo Especial', 'studentName': 'Carlos Pérez', 'pickupTime': 3},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos Pendientes'),
      ),
      body: ListView.builder(
        itemCount: simulatedOrders.length,
        itemBuilder: (context, index) {
          final order = simulatedOrders[index];
          return OrderCard(
            productName: order['productName'],
            studentName: order['studentName'],
            initialMinutes: order['pickupTime'],
          );
        },
      ),
    );
  }
}

class OrderCard extends StatefulWidget {
  final String productName;
  final String studentName;
  final int initialMinutes;

  const OrderCard({
    Key? key,
    required this.productName,
    required this.studentName,
    required this.initialMinutes,
  }) : super(key: key);

  @override
  _OrderCardState createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  late Timer _timer;
  late Duration _duration;

  @override
  void initState() {
    super.initState();
    _duration = Duration(minutes: widget.initialMinutes);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_duration.inSeconds == 0) {
        timer.cancel();
      } else {
        setState(() {
          _duration -= const Duration(seconds: 1);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(_duration.inMinutes.remainder(60));
    final seconds = twoDigits(_duration.inSeconds.remainder(60));

    return Card(
      margin: const EdgeInsets.all(8.0),
      child: ListTile(
        title: Text(widget.productName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Para: ${widget.studentName}'),
        trailing: Text('$minutes:$seconds', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _duration.inMinutes < 2 ? Colors.red : Colors.green)),
      ),
    );
  }
}