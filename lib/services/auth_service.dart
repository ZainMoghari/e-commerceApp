import '../config/api_config.dart';
import '../models/json_fields.dart';
import '../models/user.dart';
import 'api_client.dart';

class AuthService {
  AuthService(this._api);

  final ApiClient _api;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) => _api.request(
    'POST',
    ApiEndpoints.login,
    authenticated: false,
    body: {'email': email, 'password': password},
    decode: (data) => AuthResponse.fromJson(data as Json),
    unauthorizedMessage: 'Incorrect email or password.',
  );

  Future<AppUser> register({
    required String name,
    required String email,
    required String address,
    required String password,
  }) => _api.request(
    'POST',
    ApiEndpoints.register,
    authenticated: false,
    body: {
      'name': name,
      'email': email,
      'address': address,
      'password': password,
    },
    decode: (data) => AppUser.fromJson(data as Json),
  );

  Future<void> logout() =>
      _api.request<void>('POST', ApiEndpoints.logout, decode: (_) {});
}
