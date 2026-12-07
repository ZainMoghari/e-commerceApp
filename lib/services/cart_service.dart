import '../config/api_config.dart';
import '../models/cart.dart';
import '../models/json_fields.dart';
import 'api_client.dart';

class CartService {
  CartService(this._api);

  final ApiClient _api;

  Future<Cart> getCart() =>
      _api.request('GET', ApiEndpoints.cart, decode: _decodeCart);

  Future<Cart> add(String productId) => _api.request(
    'POST',
    ApiEndpoints.cartItems,
    body: {'productId': productId, 'quantity': 1},
    decode: _decodeCart,
  );

  Future<Cart> updateQuantity(String productId, int quantity) => _api.request(
    'PUT',
    ApiEndpoints.cartItem(productId),
    body: {'quantity': quantity},
    decode: _decodeCart,
  );

  Future<Cart> remove(String productId) => _api.request(
    'DELETE',
    ApiEndpoints.cartItem(productId),
    decode: _decodeCart,
  );

  Future<Cart> clear() =>
      _api.request('DELETE', ApiEndpoints.cart, decode: _decodeCart);

  Cart _decodeCart(Object? data) => Cart.fromJson(data as Json);
}
