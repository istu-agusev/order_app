import 'package:flutter/material.dart';
import '../services/order_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final service = OrderService();
  Map? data;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() async {
    final d = await service.getOrderDetails(widget.orderId);
    setState(() => data = d);
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) return const Center(child: CircularProgressIndicator());

    final items = data!['items'];

    return Scaffold(
      appBar: AppBar(title: Text("Order ${widget.orderId}")),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];
          return ListTile(
            title: Text(item['name']),
            subtitle: Text("Qty: ${item['quantity']}"),
          );
        },
      ),
    );
  }
}