import 'package:get/get.dart';

import '../models/order.dart';
import '../services/api_client.dart';
import '../services/order_service.dart';

class OrderController extends GetxController {
  OrderController(this._service, {required this.admin});

  final OrderService _service;
  final bool admin;
  final orders = <Order>[].obs;
  final loading = false.obs;
  final saving = false.obs;
  final error = RxnString();

  Future<void> loadOrders() async {
    if (loading.value || saving.value) return;
    loading.value = true;
    error.value = null;
    try {
      final result = await _service.list(admin: admin);
      if (!isClosed) orders.assignAll(result);
    } on ApiException catch (failure) {
      if (!isClosed) error.value = failure.message;
    } finally {
      if (!isClosed) loading.value = false;
    }
  }

  Future<void> cancel(String id) => _update(() => _service.cancel(id));

  Future<void> updateStatus(String id, String status) =>
      _update(() => _service.updateStatus(id, status));

  Future<void> _update(Future<Order> Function() request) async {
    if (loading.value || saving.value) {
      throw const ApiException(
        'Please wait for the orders to finish updating.',
      );
    }
    saving.value = true;
    try {
      final updated = await request();
      if (isClosed) return;
      final index = orders.indexWhere((order) => order.id == updated.id);
      if (index != -1) orders[index] = updated;
    } finally {
      if (!isClosed) saving.value = false;
    }
  }

  Future<Order> checkout({String? paymentToken}) async {
    // A future payment SDK supplies this token. Card fields stay in the payment SDK.
    if (paymentToken == null || paymentToken.trim().isEmpty) {
      throw const ApiException('Online payments are not available yet.');
    }
    if (loading.value || saving.value) {
      throw const ApiException(
        'Please wait for the orders to finish updating.',
      );
    }
    saving.value = true;
    try {
      final order = await _service.checkout(paymentToken);
      if (!isClosed) orders.insert(0, order);
      return order;
    } finally {
      if (!isClosed) saving.value = false;
    }
  }
}
