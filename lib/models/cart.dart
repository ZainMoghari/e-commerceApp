import 'json_fields.dart';
import 'product.dart';

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  factory CartItem.fromJson(Json json) => CartItem(
    product: Product.fromJson(json['product'] as Json),
    quantity: json['quantity'] as int,
  );
}

class Cart {
  const Cart({
    required this.items,
    required this.totalItems,
    required this.total,
  });

  final List<CartItem> items;
  final int totalItems;
  final double total;

  factory Cart.fromJson(Json json) => Cart(
    items: jsonList(json['items'], CartItem.fromJson),
    totalItems: json['totalItems'] as int,
    total: jsonAmount(json['total']),
  );
}
