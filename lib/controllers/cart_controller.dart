import 'package:get/get.dart';

import '../models/cart.dart';
import '../services/api_client.dart';
import '../services/cart_service.dart';

class CartController extends GetxController {
  CartController(this._service);

  final CartService _service;
  final cart = Rxn<Cart>();
  final busy = false.obs;
  final error = RxnString();

  int get totalItems => cart.value?.totalItems ?? 0;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    if (busy.value) return;
    try {
      await _change(_service.getCart);
    } on ApiException catch (failure) {
      if (!isClosed) error.value = failure.message;
    }
  }

  Future<void> addToCart(String productId) =>
      _change(() => _service.add(productId));

  Future<void> updateQuantity(CartItem item, int quantity) => quantity == 0
      ? removeItem(item.product.id)
      : _change(() => _service.updateQuantity(item.product.id, quantity));

  Future<void> removeItem(String productId) =>
      _change(() => _service.remove(productId));

  Future<void> refreshAfterCheckout() async {
    // Checkout consumes the cart on the server. Fetch its current snapshot.
    cart.value = null;
    await loadCart();
  }

  Future<void> clearCart() => _change(_service.clear);

  Future<void> _change(Future<Cart> Function() request) async {
    if (busy.value) {
      throw const ApiException('Please wait for the cart to finish updating.');
    }
    busy.value = true;
    try {
      final result = await request();
      if (isClosed) return;
      cart.value = result;
      error.value = null;
    } finally {
      if (!isClosed) busy.value = false;
    }
  }
}
