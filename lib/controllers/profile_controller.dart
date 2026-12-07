import 'package:get/get.dart';

import '../models/user.dart';
import '../services/api_client.dart';
import '../services/user_service.dart';

class ProfileController extends GetxController {
  ProfileController(this._service, AppUser? signedInUser) {
    profile.value = signedInUser;
  }

  final UserService _service;
  final profile = Rxn<AppUser>();
  final busy = false.obs;
  final error = RxnString();

  Future<void> loadProfile() async {
    if (busy.value) return;
    try {
      await _update(_service.getProfile);
    } on ApiException catch (failure) {
      if (!isClosed) error.value = failure.message;
    }
  }

  Future<void> saveAddress(String address) =>
      _update(() => _service.updateAddress(address));

  Future<void> _update(Future<AppUser> Function() request) async {
    if (busy.value) {
      throw const ApiException(
        'Please wait for the profile to finish updating.',
      );
    }
    busy.value = true;
    try {
      final result = await request();
      if (isClosed) return;
      profile.value = result;
      error.value = null;
    } finally {
      if (!isClosed) busy.value = false;
    }
  }
}
