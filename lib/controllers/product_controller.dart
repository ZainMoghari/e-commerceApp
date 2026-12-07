import 'dart:async';

import 'package:get/get.dart';

import '../models/product.dart';
import '../services/api_client.dart';
import '../services/product_service.dart';

class ProductController extends GetxController {
  ProductController(this._service);

  final ProductService _service;
  final products = <Product>[].obs;
  final loading = true.obs;
  final saving = false.obs;
  final error = RxnString();
  Timer? _searchDelay;
  int _requestId = 0;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  void search(String query) {
    _searchDelay?.cancel();
    // Invalidate the previous search before waiting for the user to stop typing.
    _requestId++;
    loading.value = true;
    error.value = null;
    _searchDelay = Timer(
      const Duration(milliseconds: 300),
      () => loadProducts(query),
    );
  }

  Future<void> loadProducts([String query = '']) async {
    _searchDelay?.cancel();
    final id = ++_requestId;
    loading.value = true;
    error.value = null;
    try {
      final result = await _service.list(search: query.trim());
      if (!isClosed && id == _requestId) products.assignAll(result);
    } on ApiException catch (failure) {
      if (!isClosed && id == _requestId) error.value = failure.message;
    } finally {
      if (!isClosed && id == _requestId) loading.value = false;
    }
  }

  Future<void> addProduct(ProductInput product) =>
      _save(() => _service.create(product));

  Future<void> updateProduct(String id, ProductInput product) =>
      _save(() => _service.update(id, product));

  Future<void> deleteProduct(String id) => _save(() => _service.delete(id));

  Future<void> _save(Future<void> Function() change) async {
    if (saving.value) {
      throw const ApiException('A product update is already in progress.');
    }
    saving.value = true;
    try {
      await change();
      if (!isClosed) await loadProducts();
    } finally {
      if (!isClosed) saving.value = false;
    }
  }

  @override
  void onClose() {
    _searchDelay?.cancel();
    super.onClose();
  }
}
