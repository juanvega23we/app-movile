import 'package:flutter/material.dart';
import 'item_carrito.dart'; 

class CarritoPage extends StatelessWidget {
  final List<ItemCarrito> items;

  // El constructor que recibe la lista de productos
  const CarritoPage({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    // Calculamos el total sumando (precio * cantidad) de cada item
    double total = items.fold(0, (sum, item) => sum + (item.precio * item.cantidad));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Confirmar Pedido - El Gran Molino"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: items.isEmpty
          ? const Center(child: Text("No has agregado productos aún"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.shopping_basket, color: Colors.teal)),
                        title: Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("${item.cantidad} unidades x S/ ${item.precio}"),
                        trailing: Text("S/ ${(item.cantidad * item.precio).toStringAsFixed(2)}"),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("TOTAL A PAGAR", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          Text("S/ ${total.toStringAsFixed(2)}", 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.teal)),
                        ],
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Aquí programaremos el envío a WhatsApp después
                          },
                          icon: const Icon(Icons.send),
                          label: const Text("PEDIR POR WHATSAPP"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green, 
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(15)
                          ),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
    );
  }
}