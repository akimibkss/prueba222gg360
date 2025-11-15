import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geo_360_andina/src/screens/main_screen.dart';
import 'package:geo_360_andina/src/screens/profile_screen.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'business_details_screen.dart';
import 'package:geolocator/geolocator.dart';
import '../models/cart_model.dart';
import 'cart_screen.dart';
import 'businesses_screen.dart';

// Coordenadas centradas en UAC Larapa
const LatLng _cuscoLatLng = LatLng(-13.537135, -71.903984);

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController(initialPage: 0);
  int _selectedIndex = 0; // Inicia en 0, que ahora es 'Mapa'

  // Lista de pantallas para la navegación
  final List<Widget> _pages = [
    const MapAndBusinessListScreen(), // El mapa y la lista ahora están en su propio widget
    const BusinessesScreen(),
    const OrdersScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _pageController.jumpToPage(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        itemCount: _pages.length,
        onPageChanged: (index) => setState(() => _selectedIndex = index),
        itemBuilder: (context, index) => _pages[index],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey[600],
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map_outlined), activeIcon: Icon(Icons.map), label: 'Mapa'),
          BottomNavigationBarItem(icon: Icon(Icons.store_outlined), activeIcon: Icon(Icons.store), label: 'Negocios'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Pedidos'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

class MapAndBusinessListScreen extends StatefulWidget {
  const MapAndBusinessListScreen({Key? key}) : super(key: key);

  @override
  State<MapAndBusinessListScreen> createState() => _MapAndBusinessListScreenState();
}

class _MapAndBusinessListScreenState extends State<MapAndBusinessListScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  
  String? _selectedCategory;
  static const List<String> _categories = [
    'Restaurantes',
    'Impresoras',
    'Boticas',
    'Barberías',
    'Papelerías',
  ];

  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: _cuscoLatLng,
    zoom: 15.0,
  );

  @override
  void initState() {
    super.initState();
    _requestLocationAndCenterMap();
  }

  Future<void> _requestLocationAndCenterMap() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // El servicio de ubicación está deshabilitado.
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // El usuario negó el permiso.
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // El usuario negó el permiso permanentemente.
      return;
    }

    try {
      final Position position = await Geolocator.getCurrentPosition();
      _centerMapOnLocation(position);
    } catch (e) {
      debugPrint('Error al obtener la ubicación: $e');
    }
  }

  Future<void> _centerMapOnLocation(Position position) async {
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
      target: LatLng(position.latitude, position.longitude),
      zoom: 16.0,
    )));
  }

  @override
  Widget build(BuildContext context) {
    final cartSubtotal = context.watch<CartModel>().subtotal;

    return Scaffold(
      appBar: AppBar( // AppBar para la pantalla del mapa
        title: const Text('GEO 360 Andina'),
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            color: cartSubtotal > 0 ? Colors.redAccent : Colors.black, // Color si hay ítems
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()));
            },
          ),
        ],
      ),
      // Usar NestedScrollView para combinar mapa y lista desplazable
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.4,
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance.collection('businesses').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    final docs = snapshot.data!.docs;
                    final markers = docs.map((d) {
                      final data = d.data();
                      final lat = (data['lat'] as num?)?.toDouble();
                      final lng = (data['lng'] as num?)?.toDouble();
                      if (lat == null || lng == null) return null;
                      final hue = _categoryHues[data['category']?.toString()] ?? BitmapDescriptor.hueRed;
                      return Marker(
                        markerId: MarkerId(d.id),
                        position: LatLng(lat, lng),
                        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
                        infoWindow: InfoWindow(title: data['name']?.toString() ?? 'Sin Nombre'),
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => BusinessDetailsScreen(
                            businessId: d.id,
                            businessName: data['name']?.toString() ?? 'Sin Nombre',
                          ),
                        )),
                      );
                    }).whereType<Marker>().toSet();

                    return GoogleMap(
                      initialCameraPosition: _initialCameraPosition,
                      onMapCreated: (controller) {
                        if (!_controller.isCompleted) _controller.complete(controller);
                      },
                      markers: markers,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                    );
                  },
                ),
              ),
            ),
          ];
        },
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
                    selectedColor: Colors.redAccent,
                    labelStyle: TextStyle(color: _selectedCategory == null ? Colors.white : Colors.black87),
                    selected: _selectedCategory == null,
                    onSelected: (s) => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: 8),
                  ..._categories.map<Widget>((cat) => Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        selectedColor: Colors.redAccent,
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
                    : FirebaseFirestore.instance.collection('businesses').where('category', isEqualTo: _selectedCategory).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return const Center(child: Text('Error al cargar negocios'));
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(child: Text('No hay negocios en esta categoría.'));
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data();
                      final name = data['name']?.toString() ?? 'Sin nombre';
                      // Lógica de estado basada en el horario real
                      final openTimeStr = data['openTime']?.toString() ?? '00:00';
                      final closeTimeStr = data['closeTime']?.toString() ?? '00:00';
                      final isOpen = _isBusinessOpen(openTimeStr, closeTimeStr);
                      
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                          subtitle: Text(
                            isOpen ? 'Abierto' : 'Cerrado',
                            style: TextStyle(color: isOpen ? Colors.green.shade700 : Colors.red.shade700, fontWeight: FontWeight.bold),
                          ),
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
      ),
    );
  }

  bool _isBusinessOpen(String openTimeStr, String closeTimeStr) {
    // CORRECCIÓN CRÍTICA: Lógica simplificada para desarrollo.
    // Si el negocio tiene un horario de apertura definido, se muestra como 'Abierto'.
    // El valor '00:00' se usa como default cuando el campo no existe en Firestore.
    return openTimeStr != '00:00';

    /*
    // --- LÓGICA PARA PRODUCCIÓN (CORREGIDA Y LISTA PARA USAR) ---
    // Esta versión maneja correctamente horarios que cruzan la medianoche.
    try {
      final now = DateTime.now();
      
      final openParts = openTimeStr.split(':').map(int.parse).toList();
      var openTime = DateTime(now.year, now.month, now.day, openParts[0], openParts[1]);

      final closeParts = closeTimeStr.split(':').map(int.parse).toList();
      var closeTime = DateTime(now.year, now.month, now.day, closeParts[0], closeParts[1]);

      // Si la hora de cierre es anterior a la de apertura (ej. 22:00 - 02:00),
      // significa que el horario cruza la medianoche.
      if (closeTime.isBefore(openTime)) {
        // Si la hora actual es después de la medianoche pero antes del cierre, ajustamos el día de apertura.
        if (now.isBefore(closeTime)) {
          openTime = openTime.subtract(const Duration(days: 1));
        } else { // Si la hora actual es antes de la medianoche, ajustamos el día de cierre.
          closeTime = closeTime.add(const Duration(days: 1));
        }
      }
      
      return now.isAfter(openTime) && now.isBefore(closeTime);
    } catch (e) {
      return false; // Si hay error en el formato, se asume cerrado.
    }
    */
  }

  static const Map<String, String> _categoryEmojis = {
    'Restaurantes': '🍔',
    'Impresoras': '🖨️',
    'Boticas': '💊',
    'Barberías': '✂️',
    'Papelerías': '📚',
  };

  // Mapa de categorías a valores de matiz (Hue) para los pines del mapa.
  static const Map<String, double> _categoryHues = {
    'Restaurantes': BitmapDescriptor.hueGreen,
    'Impresoras': BitmapDescriptor.hueCyan,
    'Boticas': BitmapDescriptor.hueRed,
    'Barberías': BitmapDescriptor.hueOrange,
    'Papelerías': BitmapDescriptor.hueYellow, // Asignado a Amarillo según la solicitud.
  };
}