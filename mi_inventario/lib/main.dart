import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'carrito_page.dart';
import 'item_carrito.dart';
import 'login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ElGranMolinoApp());
}

class ElGranMolinoApp extends StatefulWidget {
  const ElGranMolinoApp({super.key});

  @override
  State<ElGranMolinoApp> createState() => _ElGranMolinoAppState();
}

class _ElGranMolinoAppState extends State<ElGranMolinoApp> {
  List<ItemCarrito> listaCarrito = [];
  bool estaLogueado = false;

  void iniciarSesion() {
    setState(() {
      estaLogueado = true;
    });
  }

  void agregarAlCarrito(String nombre, int cantidad, double precio) {
    setState(() {
      listaCarrito.add(
        ItemCarrito(nombre: nombre, cantidad: cantidad, precio: precio),
      );
    });
  }

  int get conteoTotal =>
      listaCarrito.fold(0, (sum, item) => sum + item.cantidad);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'El Gran Molino',
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.teal,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
      ),
      home: CatalogoPage(
        totalCarrito: conteoTotal,
        alAgregar: agregarAlCarrito,
        itemsCarrito: listaCarrito,
        estaLogueado: estaLogueado,
        onLogin: iniciarSesion,
      ),
    );
  }
}

class CatalogoPage extends StatelessWidget {
  final int totalCarrito;
  final Function(String, int, double) alAgregar;
  final List<ItemCarrito> itemsCarrito;
  final bool estaLogueado;
  final VoidCallback onLogin;

  const CatalogoPage({
    super.key,
    required this.totalCarrito,
    required this.alAgregar,
    required this.itemsCarrito,
    required this.estaLogueado,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "El Gran Molino",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CarritoPage(items: itemsCarrito),
                    ),
                  );
                },
              ),
              if (totalCarrito > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$totalCarrito',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('productos')
            .where('activo', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    "Error al cargar productos",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${snapshot.error}",
                    style: const TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.teal),
            );
          }

          final productos = snapshot.data!.docs;

          if (productos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay productos disponibles',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Los productos aparecerán aquí cuando estén activos',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 0.62,
            padding: const EdgeInsets.all(12),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: productos.map((doc) {
              final data = doc.data() as Map<String, dynamic>;

              // Manejo seguro de valores nulos
              final nombre = data['nombre'] ?? 'Sin nombre';
              final precio = (data['precio'] ?? 0).toDouble();
              final subtexto = data['subtexto'] ?? '';
              final imagen = data['imagen'] ?? 'assets/logo.png';

              return TarjetaProducto(
                nombre: nombre,
                precio: precio,
                subtexto: subtexto,
                imagen: imagen,
                estaLogueado: estaLogueado,
                onAdd: (cantidad) => alAgregar(nombre, cantidad, precio),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: estaLogueado
          ? null
          : FloatingActionButton.extended(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.lock_open),
              label: const Text(
                "Iniciar sesión",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LoginPage(onLogin: onLogin),
                  ),
                );
              },
            ),
    );
  }
}

class TarjetaProducto extends StatefulWidget {
  final String nombre;
  final double precio;
  final String subtexto;
  final String imagen;
  final Function(int) onAdd;
  final bool estaLogueado;

  const TarjetaProducto({
    super.key,
    required this.nombre,
    required this.precio,
    required this.subtexto,
    required this.imagen,
    required this.onAdd,
    required this.estaLogueado,
  });

  @override
  State<TarjetaProducto> createState() => _TarjetaProductoState();
}

class _TarjetaProductoState extends State<TarjetaProducto> {
  int contador = 1;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen del producto con altura fija
            SizedBox(
              height: 120,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  widget.imagen,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.image_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Nombre del producto
            Text(
              widget.nombre,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),

            // Subtexto/descripción
            Text(
              widget.subtexto,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),

            // Precio
            Text(
              "\$ ${widget.precio.toStringAsFixed(0)}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const Spacer(),

            // Controles de cantidad
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  iconSize: 28,
                  color: contador > 1 ? Colors.teal : Colors.grey,
                  onPressed: () {
                    if (contador > 1) setState(() => contador--);
                  },
                ),
                Text(
                  '$contador',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  iconSize: 28,
                  color: Colors.teal,
                  onPressed: () => setState(() => contador++),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Botón agregar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: () {
                  if (widget.estaLogueado) {
                    widget.onAdd(contador);
                    
                    // Mostrar confirmación
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.white),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '$contador × ${widget.nombre} agregado',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        duration: const Duration(seconds: 2),
                        backgroundColor: Colors.teal,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                    
                    setState(() => contador = 1);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Row(
                          children: [
                            Icon(Icons.lock_outline, color: Colors.white),
                            SizedBox(width: 8),
                            Text("Debes iniciar sesión primero"),
                          ],
                        ),
                        backgroundColor: Colors.orange,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  }
                },
                child: const Text(
                  "Agregar",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}