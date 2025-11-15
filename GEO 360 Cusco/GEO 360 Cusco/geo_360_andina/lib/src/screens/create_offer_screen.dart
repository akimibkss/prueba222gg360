import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreateOfferScreen extends StatefulWidget {
  final String businessId;
  const CreateOfferScreen({Key? key, required this.businessId}) : super(key: key);

  @override
  _CreateOfferScreenState createState() => _CreateOfferScreenState();
}

class _CreateOfferScreenState extends State<CreateOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isLoading = false;

  Future<void> _saveOffer() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final offerData = {
        'name': _nameController.text,
        'price': double.tryParse(_priceController.text) ?? 0.0,
        'isActive': true, // Para controlar si la oferta se muestra o no
      };

      try {
        await FirebaseFirestore.instance
            .collection('businesses')
            .doc(widget.businessId)
            .update({'specialOffer': offerData});

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Oferta creada con éxito!')),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al crear la oferta: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Oferta/Promoción'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre de la Oferta', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Este campo es requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Precio de Oferta (S/)', border: OutlineInputBorder()),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) => (double.tryParse(value!) == null) ? 'Ingrese un precio válido' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveOffer,
                child: _isLoading ? const CircularProgressIndicator() : const Text('Guardar Oferta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}