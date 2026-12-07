import 'json_fields.dart';

class OrderItem {
  const OrderItem({required this.name, required this.quantity});

  final String name;
  final int quantity;

  factory OrderItem.fromJson(Json json) => OrderItem(
    name: json['name'] as String,
    quantity: json['quantity'] as int,
  );
}

class Order {
  const Order({
    required this.id,
    required this.email,
    required this.items,
    required this.total,
    required this.status,
    required this.canCancel,
  });

  final String id;
  final String email;
  final List<OrderItem> items;
  final double total;
  final String status;
  final bool canCancel;

  factory Order.fromJson(Json json) => Order(
    id: jsonId(json['id']),
    email: json['email'] as String,
    items: jsonList(json['items'], OrderItem.fromJson),
    total: jsonAmount(json['total']),
    status: json['status'] as String,
    canCancel: json['canCancel'] as bool,
  );
}
