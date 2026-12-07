import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/product_controller.dart';
import '../../models/product.dart';
import '../../services/api_client.dart';
import '../../widgets/feedback.dart';
import '../../widgets/product_image.dart';
import 'product_form_dialog.dart';

class ProductsManagement extends StatefulWidget {
  const ProductsManagement({super.key});

  @override
  State<ProductsManagement> createState() => _ProductsManagementState();
}

class _ProductsManagementState extends State<ProductsManagement> {
  final controller = Get.find<ProductController>();

  Future<void> showProductForm(
    BuildContext context,
    ProductController controller, {
    Product? product,
  }) async {
    final result = await showDialog<ProductInput>(
      context: context,
      builder: (context) => ProductFormDialog(product: product),
    );

    if (result == null || !context.mounted) return;

    try {
      if (product == null) {
        await controller.addProduct(result);
      } else {
        await controller.updateProduct(product.id, result);
      }
      if (context.mounted) {
        showMessage(
          context,
          product == null
              ? 'Product added successfully'
              : 'Product updated successfully',
        );
      }
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, error.message);
    }
  }

  Future<void> deleteProduct(
    BuildContext context,
    ProductController controller,
    Product product,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete ${product.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    try {
      await controller.deleteProduct(product.id);
      if (context.mounted) showMessage(context, 'Product deleted successfully');
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Manage Products',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add, edit or delete products',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,

            child: Obx(
              () => ElevatedButton.icon(
                onPressed: controller.saving.value
                    ? null
                    : () => showProductForm(context, controller),
                icon: const Icon(Icons.add),
                label: const Text('Add Product'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: Obx(() {
              if (controller.loading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final error = controller.error.value;
              if (error != null) {
                return LoadError(error, onRetry: controller.loadProducts);
              }
              final saving = controller.saving.value;
              final products = controller.products.toList();
              if (products.isEmpty) {
                return const Center(child: Text('No products available'));
              }

              return ListView.builder(
                itemCount: products.length,

                itemBuilder: (context, index) {
                  final product = products[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),

                    child: ListTile(
                      contentPadding: const EdgeInsets.all(10),

                      leading: ProductImage(
                        product.image,
                        width: 55,
                        height: 55,
                        placeholder: const Icon(
                          Icons.image_not_supported_outlined,
                        ),
                      ),
                      title: Text(
                        product.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      subtitle: Text(
                        '${product.subtitle}\n'
                        'Price: ${formatPrice(product.price)}',
                      ),

                      isThreeLine: true,

                      trailing: PopupMenuButton<String>(
                        enabled: !saving,
                        onSelected: (value) {
                          if (value == 'edit') {
                            showProductForm(
                              context,
                              controller,
                              product: product,
                            );
                          } else if (value == 'delete') {
                            deleteProduct(context, controller, product);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
