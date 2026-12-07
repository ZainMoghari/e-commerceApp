import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/order_controller.dart';
import '../../models/order.dart';
import '../../services/api_client.dart';
import '../../widgets/feedback.dart';

class OrdersManagement extends StatefulWidget {
  const OrdersManagement({super.key});

  @override
  State<OrdersManagement> createState() => _OrdersManagementState();
}

class _OrdersManagementState extends State<OrdersManagement> {
  final controller = Get.find<OrderController>();
  static const statuses = ['Pending', 'Processing', 'Completed', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    controller.loadOrders();
  }

  Future<void> updateOrderStatus(Order order, String newStatus) async {
    try {
      await controller.updateStatus(order.id, newStatus);
      if (mounted) showMessage(context, 'Order status updated');
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;

      case 'Processing':
        return Colors.blue;

      case 'Completed':
        return Colors.green;

      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      final error = controller.error.value;
      final orders = controller.orders.toList();
      final saving = controller.saving.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Manage Orders',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: saving ? null : controller.loadOrders,
                  tooltip: 'Refresh orders',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Total orders: ${orders.length}',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: error != null
                ? LoadError(error, onRetry: controller.loadOrders)
                : orders.isEmpty
                ? const Center(child: Text('No orders available'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: orders.length,

                    itemBuilder: (context, index) {
                      final order = orders[index];

                      final status = order.status;
                      final options = statuses.contains(status)
                          ? statuses
                          : [...statuses, status];
                      final items = order.items;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                'Order #${order.id}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text('Customer: ${order.email}'),
                              const SizedBox(height: 12),
                              const Text(
                                'Products:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              if (items.isEmpty)
                                const Text('No product details')
                              else
                                ...items.map((item) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 3),
                                    child: Text(
                                      '${item.name} × ${item.quantity}',
                                    ),
                                  );
                                }),

                              const Divider(height: 24),

                              Text(
                                'Total: \$${order.total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Text(
                                    'Status:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: DropdownButton<String>(
                                      value: status,
                                      isExpanded: true,
                                      items: options.map((value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(
                                            value,
                                            style: TextStyle(
                                              color: statusColor(value),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: saving
                                          ? null
                                          : (newStatus) {
                                              if (newStatus == null ||
                                                  newStatus == status) {
                                                return;
                                              }

                                              updateOrderStatus(
                                                order,
                                                newStatus,
                                              );
                                            },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }
}
