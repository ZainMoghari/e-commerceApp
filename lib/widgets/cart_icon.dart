import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';

class CartIcon extends StatelessWidget {
  const CartIcon({super.key, required this.cart});

  final CartController cart;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Badge(
        isLabelVisible: cart.totalItems > 0,

        label: Text('${cart.totalItems}'),
        backgroundColor: Colors.orange,
        textColor: Colors.white,

        child: const Icon(Icons.shopping_bag_outlined, size: 27),
      ),
    );
  }
}
