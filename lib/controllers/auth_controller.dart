import 'dart:async';

import 'package:get/get.dart';

import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  AuthController(this._api, this._service, {required this.onSessionExpired});

  final ApiClient _api;
  final AuthService _service;
  final void Function() onSessionExpired;
  final user = Rxn<AppUser>();
  final busy = false.obs;

  @override
  void onInit() {
    super.onInit();
    _api.onUnauthorized = () {
      _endSession();
      onSessionExpired();
    };
  }

  Future<void> login({required String email, required String password}) async {
    if (busy.value || user.value != null) return;
    busy.value = true;
    try {
      final response = await _service.login(email: email, password: password);
      if (isClosed) return;
      _api.setToken(response.token);
      user.value = response.user;
    } finally {
      if (!isClosed) busy.value = false;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String address,
    required String password,
  }) async {
    if (busy.value) return;
    busy.value = true;
    try {
      await _service.register(
        name: name,
        email: email,
        address: address,
        password: password,
      );
    } finally {
      if (!isClosed) busy.value = false;
    }
  }

  void logout() {
    if (user.value == null) return;
    // Start server revocation with the current token, then sign out locally.
    unawaited(_revokeToken());
    _endSession();
  }

  Future<void> _revokeToken() async {
    try {
      await _service.logout();
    } on ApiException {
      // Local sign-out still works when the server is unreachable.
    }
  }

  void _endSession() {
    _api.setToken(null);
    user.value = null;
  }

  @override
  void onClose() {
    _api.onUnauthorized = null;
    _api.setToken(null);
    user.value = null;
    super.onClose();
  }
}
