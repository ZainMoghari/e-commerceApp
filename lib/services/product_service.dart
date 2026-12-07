import '../config/api_config.dart';
import '../models/json_fields.dart';
import '../models/product.dart';
import 'api_client.dart';

class ProductService {
  ProductService(this._api);

  final ApiClient _api;

  Future<List<Product>> list({String search = ''}) => _api.request(
    'GET',
    ApiEndpoints.products,
    query: search.isEmpty ? null : {'search': search},
    decode: (data) => jsonList(data, Product.fromJson),
  );

  Future<Product> create(ProductInput product) => _api.request(
    'POST',
    ApiEndpoints.adminProducts,
    body: product.toJson(),
    decode: (data) => Product.fromJson(data as Json),
  );

  Future<Product> update(String id, ProductInput product) => _api.request(
    'PATCH',
    ApiEndpoints.product(id),
    body: product.toJson(),
    decode: (data) => Product.fromJson(data as Json),
  );

  Future<void> delete(String id) =>
      _api.request<void>('DELETE', ApiEndpoints.product(id), decode: (_) {});
}
