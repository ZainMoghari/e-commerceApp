import '../config/api_config.dart';
import '../models/json_fields.dart';
import '../models/user.dart';
import 'api_client.dart';

class UserService {
  UserService(this._api);

  final ApiClient _api;

  Future<AppUser> getProfile() => _api.request(
    'GET',
    ApiEndpoints.profile,
    decode: (data) => AppUser.fromJson(data as Json),
  );

  Future<AppUser> updateAddress(String address) => _api.request(
    'PUT',
    ApiEndpoints.address,
    body: {'address': address},
    decode: (data) => AppUser.fromJson(data as Json),
  );
}
