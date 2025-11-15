import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VendorOrderDetailsScreen extends StatefulWidget {
  final String orderId;
  const VendorOrderDetailsScreen({Key? key, required this.orderId}) : super(key: key);

  @override
  _VendorOrderDetailsScreenState createState() => _VendorOrderDetailsScreenState();
}

class _VendorOrderDetailsScreenState extends State<VendorOrderDetailsScreen> {
  Timer? _timer;
  Duration _remainingTime = Duration.zero;
  Stream<DocumentSnapshot>? _orderStream;

  @override
  void initState() {
    super.initState();
    if (widget.orderId.isNotEmpty) {
      _orderStream = FirebaseFirestore.instance
          .collection('reservations')
          .doc(widget.orderId)
          .snapshots();
    }
  }

  void _startTimer(Timestamp createdAt) {
    _timer?.cancel(); // Cancela cualquier timer anterior
    final pickupDeadline = createdAt.toDate().add(const Duration(minutes: 7));

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _timer?.cancel();
        return;
      }
      final now = DateTime.now();
      final remaining = pickupDeadline.difference(now);

      if (remaining.isNegative) {
        setState(() => _remainingTime = Duration.zero);
        _timer?.cancel();
      } else {
        setState(() {
          _remainingTime = remaining;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detalle del Pedido ${widget.orderId.length > 6 ? widget.orderId.substring(0, 6) : widget.orderId}')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _orderStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('No se encontró el pedido.'));
          }

          final orderData = snapshot.data!.data() as Map<String, dynamic>;
          final userName = orderData['userName'] as String? ?? 'No disponible';
          final userPhone = orderData['userPhone'] as String? ?? 'No disponible';
          final createdAt = orderData['createdAt'] as Timestamp?;

          // Inicia el temporizador solo si no ha sido iniciado y hay una fecha de creación
          if (createdAt != null && _timer == null) {
            _startTimer(createdAt);
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Datos del Alumno:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(userName),
                ),
                ListTile(
                  leading: const Icon(Icons.phone),
                  title: Text(userPhone),
                ),
                const Divider(height: 32),
                const Text('Tiempo restante para recoger:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    _formatDuration(_remainingTime),
                    style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: _remainingTime.inMinutes < 1 ? Colors.red : Colors.black),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}