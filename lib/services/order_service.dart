import '../database/orders_database.dart';
import '../models/order_item_request.dart';

class OrderService {
  final dbProvider = OrdersDatabase.instance;

  Future<int?> createOrder(int userId, List<OrderItemRequest> items) async {
    final db = await dbProvider.database;
    try {
      return await db.transaction((txn) async {
        double total = 0;
        for (var item in items) {
          final product = await txn.query('products', where: 'id = ?', whereArgs: [item.productId]);
          if (product.isEmpty) throw Exception("No product");
          final stock = product.first['stock'] as int;
          final price = product.first['price'] as double;
          if (stock < item.quantity) throw Exception("No stock");
          total += price * item.quantity;
        }

        final orderId = await txn.insert('orders', {
          'userId': userId,
          'totalAmount': total,
          'status': 'pending',
          'createdAt': DateTime.now().toIso8601String(),
        });

        for (var item in items) {
          final product = await txn.query('products', where: 'id = ?', whereArgs: [item.productId]);
          final price = product.first['price'] as double;
          await txn.insert('order_items', {
            'orderId': orderId,
            'productId': item.productId,
            'quantity': item.quantity,
            'price': price,
          });
          await txn.rawUpdate('UPDATE products SET stock = stock - ? WHERE id = ?', [item.quantity, item.productId]);
        }
        return orderId;
      });
    } catch (e) {
      return null;
    }
  }

  Future<void> cancelOrder(int orderId) async {
    final db = await dbProvider.database;
    await db.transaction((txn) async {
      final items = await txn.query('order_items', where: 'orderId = ?', whereArgs: [orderId]);
      for (var item in items) {
        await txn.rawUpdate('UPDATE products SET stock = stock + ? WHERE id = ?', [item['quantity'], item['productId']]);
      }
      await txn.update('orders', {'status': 'cancelled'}, where: 'id = ?', whereArgs: [orderId]);
    });
  }

  Future<List<Map<String, dynamic>>> getOrders() async {
    final db = await dbProvider.database;
    return db.query('orders', orderBy: 'createdAt DESC');
  }

  Future<Map<String, dynamic>?> getOrderDetails(int id) async {
    final db = await dbProvider.database;
    final order = await db.query('orders', where: 'id=?', whereArgs: [id]);
    if (order.isEmpty) return null;
    final items = await db.rawQuery('''
      SELECT oi.*, p.name
      FROM order_items oi
      JOIN products p ON p.id = oi.productId
      WHERE oi.orderId = ?
    ''', [id]);
    return {'order': order.first, 'items': items};
  }
}