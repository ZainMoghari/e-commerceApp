import 'json_fields.dart';

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.price,
    this.image,
  });

  final String id;
  final String title;
  final String subtitle;
  final double price;
  final String? image;

  factory Product.fromJson(Json json) => Product(
    id: jsonId(json['id']),
    title: json['title'] as String,
    subtitle: json['subtitle'] as String,
    price: jsonAmount(json['price']),
    image: json['image'] as String?,
  );
}

class ProductInput {
  const ProductInput({
    required this.title,
    required this.subtitle,
    required this.price,
  });

  final String title;
  final String subtitle;
  final double price;

  Map<String, Object> toJson() => {
    'title': title,
    'subtitle': subtitle,
    'price': price,
  };
}
