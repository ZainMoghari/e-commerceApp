import '../config/api_config.dart';
import '../models/json_fields.dart';
import '../models/order.dart';
import 'api_client.dart';

class OrderService {
  OrderService(this._api);

  final ApiClient _api;

  Future<List<Order>> list({required bool admin}) => _api.request(
    'GET',
    admin ? ApiEndpoints.adminOrders : ApiEndpoints.orders,
    decode: (data) => jsonList(data, Order.fromJson),
  );

  Future<Order> checkout(String paymentToken) => _api.request(
    'POST',
    ApiEndpoints.orders,
    body: {'paymentToken': paymentToken},
    decode: _decodeOrder,
  );

  Future<Order> cancel(String id) =>
      _api.request('POST', ApiEndpoints.cancelOrder(id), decode: _decodeOrder);

  Future<Order> updateStatus(String id, String status) => _api.request(
    'PATCH',
    ApiEndpoints.orderStatus(id),
    body: {'status': status},
    decode: _decodeOrder,
  );

  Order _decodeOrder(Object? data) => Order.fromJson(data as Json);
}
