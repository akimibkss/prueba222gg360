import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'business_details_screen.dart';

class BusinessesScreen extends StatefulWidget {
  const BusinessesScreen({Key? key}) : super(key: key);

  @override
  State<BusinessesScreen> createState() => _BusinessesScreenState();
}

class _BusinessesScreenState extends State<BusinessesScreen> {
  String? _selectedCategory;
  static const List<String> _categories = [
    'Restaurantes',
    'Impresoras',
    'Boticas',
    'Barberías',
    'Papelerías',
  ];
  static const Map<String, String> _categoryEmojis = {
    'Restaurantes': '🍔',
    'Impresoras': '🖨️',
    'Boticas': '💊',
    'Barberías': '✂️',
    'Papelerías': '📚',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Negocios Cercanos'),
        foregroundColor: Colors.black87,
      ),
      body: Column(
        children: [
          // Fila de categorías (Filtros)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selectedColor: const Color(0xFF0040FF),
                  labelStyle: TextStyle(color: _selectedCategory == null ? Colors.white : Colors.black87),
                  selected: _selectedCategory == null,
                  onSelected: (s) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                ..._categories.map((cat) => Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        selectedColor: const Color(0xFF0040FF),
                        labelStyle: TextStyle(color: _selectedCategory == cat ? Colors.white : Colors.black87),
                        label: Text('${_categoryEmojis[cat] ?? ''} $cat'),
                        selected: _selectedCategory == cat,
                        onSelected: (selected) => setState(() {
                          _selectedCategory = selected ? cat : null;
                        }),
                      ),
                    )),
              ],
            ),
          ),

          // Lista de negocios
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: (_selectedCategory == null)
                  ? FirebaseFirestore.instance.collection('businesses').snapshots()
                  : FirebaseFirestore.instance
                      .collection('businesses')
                      .where('category', isEqualTo: _selectedCategory)
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Error al cargar negocios'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text('No hay negocios en esta categoría.'));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final name = data['name']?.toString() ?? 'Sin nombre';
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BusinessDetailsScreen(
                                businessId: docs[index].id,
                                businessName: name,
                              ),
                            ),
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
      ),
    );
  }
}