class ApiConfig {
  static const baseUrl = String.fromEnvironment('API_BASE_URL');
  static const timeout = Duration(seconds: 15);
}

// These routes are provisional. See BACKEND_INTEGRATION.md.
class ApiEndpoints {
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const logout = '/auth/logout';
  static const products = '/products';
  static const cart = '/cart';
  static const cartItems = '/cart/items';
  static const profile = '/me';
  static const address = '/me/address';
  static const orders = '/orders';
  static const adminOrders = '/admin/orders';
  static const adminProducts = '/admin/products';

  static String product(String id) =>
      '$adminProducts/${Uri.encodeComponent(id)}';
  static String cartItem(String id) => '$cartItems/${Uri.encodeComponent(id)}';
  static String cancelOrder(String id) =>
      '$orders/${Uri.encodeComponent(id)}/cancel';
  static String orderStatus(String id) =>
      '$adminOrders/${Uri.encodeComponent(id)}/status';
}
