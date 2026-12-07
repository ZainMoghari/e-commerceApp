import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  const ProductImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    required this.placeholder,
  });

  final String? source;
  final double? width;
  final double? height;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    final path = source?.trim() ?? '';
    final uri = Uri.tryParse(path);
    Widget fallback(BuildContext context, Object error, StackTrace? stack) =>
        SizedBox(width: width, height: height, child: placeholder);

    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: fallback,
      );
    }
    if (path.startsWith('images/')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: fallback,
      );
    }
    return SizedBox(width: width, height: height, child: placeholder);
  }
}

String formatPrice(double price) =>
    '\$${price.toStringAsFixed(price == price.truncateToDouble() ? 0 : 2)}';
