import 'package:flutter/material.dart';
import 'carrito_page.dart';
import 'item_carrito.dart';
import 'login_page.dart';

void main() => runApp(const ElGranMolinoApp());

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
      listaCarrito.add(ItemCarrito(
        nombre: nombre, 
        cantidad: cantidad, 
        precio: precio
      ));
    });
  }

  int get conteoTotal => listaCarrito.fold(0, (sum, item) => sum + item.cantidad);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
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

class CatalogoPage extends StatefulWidget {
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
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  List<Map<String, dynamic>> productosFiltrados = [];
  bool estaBuscando = false; 
  final TextEditingController _searchController = TextEditingController();
  String categoriaSeleccionada = "Todos";

  final List<Map<String, dynamic>> productosOriginales = [
    {"nombre": "Harina de Trigo 1kg", "precio": 3.50, "subtexto": "Ideal para todo uso", "imagen": "assets/productos/harina.png", "categoria": "Harinas"},
    {"nombre": "Leche Evaporada 400g", "precio": 2.20, "subtexto": "Sabor cremoso", "imagen": "assets/productos/harina.png", "categoria": "Lácteos"},
    {"nombre": "Salsa de Tomate 500g", "precio": 4.00, "subtexto": "Hecha con tomates frescos", "imagen": "assets/productos/harina.png", "categoria": "Salsas"},
    {"nombre": "Queso Mozzarella 200g", "precio": 5.75, "subtexto": "Perfecto para pizzas", "imagen": "assets/productos/harina.png", "categoria": "Lácteos"},
  ];

  @override
  void initState() {
    super.initState();
    productosFiltrados = productosOriginales;
  }

  void _filtrarPorCategoria(String categoria) {
    setState(() {
      _searchController.clear();
      categoriaSeleccionada = categoria;
      if (categoria == "Todos") {
        productosFiltrados = productosOriginales;
      } else {
        productosFiltrados = productosOriginales
            .where((p) => p['categoria'] == categoria)
            .toList();
      }
    });
  }

  void _filtrarProductos(String consulta) {
    setState(() {
      productosFiltrados = productosOriginales
          .where((p) => p['nombre'].toLowerCase().contains(consulta.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 90,
        title: estaBuscando 
          ? TextField(
              controller: _searchController,
              autofocus: true,
              decoration: const InputDecoration(hintText: "Buscar producto...", border: InputBorder.none),
              onChanged: _filtrarProductos,
            )
          : Row(
              children: [
                Image.asset('assets/logo.png', height: 60, 
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.store, color: Colors.teal, size: 50)),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("El Gran Molino", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)),
                    Text("- Insumos Mayoristas", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
              ],
            ), 
        actions: [
          IconButton(
            icon: Icon(estaBuscando ? Icons.close : Icons.search, color: Colors.grey),
            onPressed: () {
              setState(() {
                estaBuscando = !estaBuscando;
                if (!estaBuscando) {
                  _searchController.clear();
                  productosFiltrados = productosOriginales;
                }
              });
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => CarritoPage(items: widget.itemsCarrito)));
                },
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.teal, size: 30),
              ),
              if (widget.totalCarrito > 0)
                Positioned(
                  right: 8, top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text('${widget.totalCarrito}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          _buildCategorias(),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 0.62,
              padding: const EdgeInsets.all(10),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: productosFiltrados.map((producto) {
                return TarjetaProducto(
                  nombre: producto['nombre'],
                  precio: producto['precio'],
                  subtexto: producto['subtexto'],
                  imagen: producto['imagen'] ?? 'assets/logo.png',
                  estaLogueado: widget.estaLogueado,
                  onAdd: (cantidad) => widget.alAgregar(producto['nombre'], cantidad, producto['precio']),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: widget.estaLogueado 
        ? null 
        : FloatingActionButton.extended(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => LoginPage(onLogin: widget.onLogin))),
            backgroundColor: Colors.teal,
            icon: const Icon(Icons.lock_open, color: Colors.white),
            label: const Text("Iniciar Sesión", style: TextStyle(color: Colors.white)),
          ),
    );
  }

  Widget _buildCategorias() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      child: Row(
        children: [
          _buildChip("Todos"),
          _buildChip("Harinas"),
          _buildChip("Lácteos"),
          _buildChip("Salsas"),
        ],
      ),
    );
  }

  Widget _buildChip(String texto) {
    bool estaSeleccionado = categoriaSeleccionada == texto; 
    return GestureDetector(
      onTap: () => _filtrarPorCategoria(texto), 
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: estaSeleccionado ? Colors.teal : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: estaSeleccionado ? Colors.teal : Colors.grey.shade300),
        ),
        child: Text(texto, style: TextStyle(color: estaSeleccionado ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }
} // <--- AQUÍ TERMINA _CatalogoPageState

// LA CLASE TARJETA DEBE ESTAR AFUERA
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity, 
                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)), 
                child: ClipRRect( 
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(widget.imagen, fit: BoxFit.cover, 
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, size: 40, color: Colors.grey)),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(widget.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Text(widget.subtexto, style: const TextStyle(color: Colors.grey, fontSize: 11)),
            const SizedBox(height: 5),
            Text("S/ ${widget.precio.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(icon: const Icon(Icons.remove_circle_outline, size: 20, color: Colors.redAccent), onPressed: () => setState(() { if(contador > 1) contador--; })),
                Text('$contador', style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.add_circle_outline, size: 20, color: Colors.teal), onPressed: () => setState(() => contador++)),
              ],
            ),
            SizedBox(
              width: double.infinity,
              height: 35,
              child: ElevatedButton(
                onPressed: () {
                  if (widget.estaLogueado) {
                    widget.onAdd(contador);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Agregado: $contador ${widget.nombre}"), backgroundColor: Colors.teal));
                    setState(() => contador = 1);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Inicia sesión para comprar"), backgroundColor: Colors.redAccent));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                child: const Text("Agregar", style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}