import 'dart:io'; // Necesario para File
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart'; // <--- PAQUETE INSTALADO
import 'package:firebase_storage/firebase_storage.dart'; // <--- PAQUETE INSTALADO
import '../models/cart_model.dart';
import 'cart_screen.dart';
import 'full_screen_image_screen.dart';

class BusinessDetailsScreen extends StatefulWidget {
  final String businessId;
  final String businessName;

  const BusinessDetailsScreen({
    Key? key,
    required this.businessId,
    required this.businessName,
  }) : super(key: key);

  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> {
  // Función para lanzar WhatsApp
  Future<void> _launchWhatsApp() async {
    final Uri url = Uri.parse('https://wa.me/51971431359');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // Manejar error
    }
  }

  // Función para lanzar Llamada
  Future<void> _launchPhoneCall() async {
    final Uri url = Uri.parse('tel:+51971431359');
    if (!await launchUrl(url)) {
      // Manejar error
    }
  }

  // --- LÓGICA PARA SUBIR ARCHIVOS (PDF, DOCX, JPG) ---
  Future<void> _pickAndUploadFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'jpg', 'png'],
    );

    if (result != null) {
      File file = File(result.files.single.path!);

      // Verificar tamaño (Máximo 25MB)
      int fileSize = await file.length();
      if (fileSize > 25 * 1024 * 1024) {
        // 25MB
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: El archivo excede los 25MB.')),
          );
        }
        return;
      }

      // Subir a Firebase Storage
      try {
        String fileName =
            'uploads/${widget.businessId}/${DateTime.now().millisecondsSinceEpoch}_${result.files.single.name}';
        await FirebaseStorage.instance.ref(fileName).putFile(file);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Documento subido con éxito.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al subir el archivo: $e')),
          );
        }
      }
    } else {
      // El usuario canceló la selección
    }
  }
  // --- FIN DE LA LÓGICA DE SUBIDA ---

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('businesses')
          .doc(widget.businessId)
          .snapshots(),
      builder: (context, snapshot) {
        // --- Caso 1: Cargando ---
        if (!snapshot.hasData) {
          return Scaffold(
              appBar: AppBar(title: Text(widget.businessName)),
              body: const Center(child: CircularProgressIndicator()));
        }

        final data = snapshot.data!.data();

        // --- Caso 2: Negocio no encontrado ---
        if (data == null) {
          return Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Negocio no encontrado')));
        }

        // Extraer datos del negocio
        final String address =
            data['address']?.toString() ?? 'Dirección no disponible';
        final String imageUrl = data['imageUrl']?.toString() ?? '';
        final String openTime = data['openTime']?.toString() ?? '07:00';
        final String closeTime = data['closeTime']?.toString() ?? '21:00';
        final String weekdayOpen = data['weekdayOpen']?.toString() ?? 'Lunes a Viernes';
        final String category = data['category']?.toString() ?? ''; // Obtenemos la categoría

        bool isOpen = false;
        try {
          final now = DateTime.now();
          final open = TimeOfDay(
              hour: int.parse(openTime.split(':')[0]),
              minute: int.parse(openTime.split(':')[1]));
          final close = TimeOfDay(
              hour: int.parse(closeTime.split(':')[0]),
              minute: int.parse(closeTime.split(':')[1]));
          final currentTime = TimeOfDay.fromDateTime(now);

          if (now.weekday >= 1 && now.weekday <= 5) {
            if (currentTime.hour > open.hour ||
                (currentTime.hour == open.hour &&
                    currentTime.minute >= open.minute)) {
              if (currentTime.hour < close.hour ||
                  (currentTime.hour == close.hour &&
                      currentTime.minute < close.minute)) {
                isOpen = true;
              }
            }
          }
        } catch (e) {
          isOpen = false;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.businessName),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (imageUrl.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => FullScreenImageScreen(
                        imageUrl: imageUrl,
                      ),
                    ));
                  },
                  child: Image.network(
                    imageUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: Colors.grey,
                        child: const Icon(Icons.store, size: 50)),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOpen ? 'Abierto' : 'Cerrado',
                      style: TextStyle(
                        color: isOpen ? Colors.green[700] : Colors.red[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Dirección: $address'),
                    Text('Horario: $weekdayOpen de $openTime a $closeTime'),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.call),
                            label: const Text('Llamar'),
                            onPressed: _launchPhoneCall,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.chat_bubble_outline),
                            label: const Text('WhatsApp'),
                            onPressed: _launchWhatsApp,
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green[600]),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // --- CONTENIDO CONDICIONAL: IMPRESORAS VS OTROS NEGOCIOS ---
              if (category == 'Impresoras') ...[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(Icons.print_outlined, size: 64, color: Colors.blueAccent),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.upload_file),
                          label: const Text('SUBE TU DOCUMENTO'),
                          onPressed: _pickAndUploadFile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Máximo 25MB (PDF, DOCX, JPG, PNG)',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                )
              ] else ...[
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Menú de Productos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('businesses')
                        .doc(widget.businessId)
                        .collection('products')
                        .snapshots(),
                    builder: (context, productSnapshot) {
                      if (!productSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final products = productSnapshot.data!.docs;
                      if (products.isEmpty) {
                        return const Center(child: Text('Este negocio aún no tiene productos.'));
                      }
                      return ListView.separated(
                        itemCount: products.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final productData = products[index].data();
                          final productImageUrl = productData['imageUrl']?.toString() ?? '';
                          final product = CartItem(
                            businessId: widget.businessId,
                            businessName: widget.businessName,
                            productName: productData['name']?.toString() ?? 'Producto',
                            price: (productData['price'] as num?)?.toDouble() ?? 0.0,
                            imageUrl: productImageUrl,
                          );
                          return ListTile(
                            leading: GestureDetector(
                              onTap: productImageUrl.isNotEmpty ? () {
                                Navigator.of(context).push(MaterialPageRoute(builder: (_) => FullScreenImageScreen(imageUrl: productImageUrl)));
                              } : null,
                              child: SizedBox(
                                width: 50, height: 50,
                                child: productImageUrl.isNotEmpty
                                    ? Image.network(productImageUrl, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.fastfood))
                                    : const Icon(Icons.fastfood, color: Colors.grey),
                              ),
                            ),
                            title: Text(product.productName),
                            subtitle: Text('S/ ${product.price.toStringAsFixed(2)}'),
                            trailing: ElevatedButton(
                              child: const Text('Añadir'),
                              onPressed: () {
                                final cart = Provider.of<CartModel>(context, listen: false);
                                cart.addItem(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Añadido al carrito'), duration: Duration(seconds: 1)),
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Revisar Carrito y Pagar'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}