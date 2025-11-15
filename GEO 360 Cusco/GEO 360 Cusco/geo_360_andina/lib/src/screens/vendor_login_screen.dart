import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geo_360_andina/src/screens/vendor_home_screen.dart';

class VendorLoginScreen extends StatefulWidget {
  const VendorLoginScreen({Key? key}) : super(key: key);

  @override
  _VendorLoginScreenState createState() => _VendorLoginScreenState();
}

class _VendorLoginScreenState extends State<VendorLoginScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchTerm = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Muestra un diálogo para que el vendedor ingrese la contraseña.
  Future<void> _showPasswordDialog(String businessId, String businessName) async {
    final passwordController = TextEditingController();
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Ingresar a "$businessName"'),
          content: TextField(
            controller: passwordController,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Contraseña',
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            ElevatedButton(
              child: const Text('Confirmar'),
              onPressed: () {
                // Lógica de autenticación con contraseña fija.
                if (passwordController.text == 'geo360') {
                  Navigator.of(dialogContext).pop(); // Cierra el diálogo
                  Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (_) => VendorHomeScreen(businessId: businessId),
                  ));
                } else {
                  Navigator.of(dialogContext).pop(); // Cierra el diálogo
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Contraseña incorrecta.')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar mi Negocio'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Nombre del negocio',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _searchTerm.isEmpty
                  ? FirebaseFirestore.instance.collection('businesses').snapshots()
                  : FirebaseFirestore.instance
                      .collection('businesses')
                      .where('name', isGreaterThanOrEqualTo: _searchTerm)
                      .where('name', isLessThanOrEqualTo: '$_searchTerm\uf8ff')
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                if (snapshot.data!.docs.isEmpty) return const Center(child: Text('No se encontraron negocios.'));

                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final businessName = doc['name'] as String? ?? 'Sin Nombre';

                    return ListTile(
                      title: Text(businessName),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () => _showPasswordDialog(doc.id, businessName),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}