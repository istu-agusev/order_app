import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../models/order_item_request.dart';
import '../database/orders_database.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final service = OrderService();
  List<Map<String, dynamic>> products = [];
  final Map<int, int> selected = {};

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  void loadProducts() async {
    final db = await OrdersDatabase.instance.database;
    final data = await db.query('products');
    setState(() => products = data);
  }

  void createOrder() async {
    final items = selected.entries
        .map((e) => OrderItemRequest(productId: e.key, quantity: e.value))
        .toList();

    if (items.isEmpty) return;

    final result = await service.createOrder(1, items);

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order created")),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error (maybe no stock)")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Order")),
      body: ListView(
        children: products.map((p) {
          final id = p['id'];
          return ListTile(
            title: Text(p['name']),
            subtitle: Text("Stock: ${p['stock']}"),
            trailing: SizedBox(
              width: 120,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selected[id] = (selected[id] ?? 0) - 1;
                        if (selected[id]! <= 0) selected.remove(id);
                      });
                    },
                    icon: const Icon(Icons.remove),
                  ),
                  Text("${selected[id] ?? 0}"),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selected[id] = (selected[id] ?? 0) + 1;
                      });
                    },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: createOrder,
        child: const Icon(Icons.check),
      ),
    );
  }
}