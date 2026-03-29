import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../database/orders_database.dart';
import 'order_details_screen.dart';
import 'create_order_screen.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  final service = OrderService();
  List orders = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final db = await OrdersDatabase.instance.database;

    final existing = await db.query('products');
    if (existing.isEmpty) {
      await db.insert('products', {'name': 'Phone', 'price': 500, 'stock': 10});
      await db.insert('products', {'name': 'Laptop', 'price': 1000, 'stock': 5});
    }

    final data = await service.getOrders();
    setState(() => orders = data);
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Orders")),
      body: ListView.builder(
        itemCount: orders.length,
        itemBuilder: (_, i) {
          final o = orders[i];
          return ListTile(
            title: Text("Order #${o['id']}"),
            subtitle: Text("Total: ${o['totalAmount']}"),
            trailing: Text(
              o['status'],
              style: TextStyle(color: getStatusColor(o['status'])),
            ),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: o['id'])),
              );
              if (result == true) load();
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateOrderScreen()),
          );
          if (result == true) load();
        },
      ),
    );
  }
}