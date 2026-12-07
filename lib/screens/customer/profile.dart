import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../services/api_client.dart';
import '../../widgets/cart_icon.dart';
import '../../widgets/feedback.dart';
import '../../widgets/my_text_field.dart';
import '../../widgets/product_image.dart';
import 'cart_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final profile = Get.find<ProfileController>();
  final cart = Get.find<CartController>();
  final orderController = Get.find<OrderController>();
  final addressController = TextEditingController();
  static const bg = Color(0xFFFFF7FF);
  static const orange = Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    addressController.text = profile.profile.value?.address ?? '';
    loadProfile();
    orderController.loadOrders();
  }

  Future<void> loadProfile() async {
    final initialAddress = addressController.text;
    await profile.loadProfile();
    if (mounted && addressController.text == initialAddress) {
      addressController.text = profile.profile.value?.address ?? '';
    }
  }

  Future<void> saveAddress() async {
    final address = addressController.text.trim();
    if (address.isEmpty) {
      showMessage(context, 'Please enter your address');
      return;
    }
    try {
      await profile.saveAddress(address);
      if (!mounted) return;
      if (addressController.text.trim() == address) {
        addressController.text = profile.profile.value?.address ?? address;
      }
      showMessage(context, 'Address saved successfully!');
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    }
  }

  Future<void> cancelOrder(String id) async {
    try {
      await orderController.cancel(id);
      if (mounted) showMessage(context, 'Order cancelled successfully');
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    }
  }

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        iconSize: 25,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => CartPage()),
            );
          }
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: CartIcon(cart: cart),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'My Profile',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Obx(() {
        final user = profile.profile.value;
        final profileError = profile.error.value;
        final addressBusy = profile.busy.value;
        final orders = orderController.orders.toList();
        final ordersLoading = orderController.loading.value;
        final ordersSaving = orderController.saving.value;
        final ordersError = orderController.error.value;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.black,
                        child: Icon(
                          Icons.person,
                          size: 65,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        user == null || user.name.isEmpty
                            ? 'My Account'
                            : user.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user?.email ?? '',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Address',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 8),

                MyTextField(
                  hint: 'Enter your address',
                  controller: addressController,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: addressBusy ? null : saveAddress,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Save Address',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                if (profileError != null)
                  LoadError(profileError, onRetry: loadProfile),
                const SizedBox(height: 35),
                const Divider(),
                const SizedBox(height: 15),
                const Text(
                  'My Orders',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),

                if (ordersLoading)
                  const Center(child: CircularProgressIndicator())
                else if (ordersError != null)
                  LoadError(ordersError, onRetry: orderController.loadOrders)
                else if (orders.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'You have no orders yet.',
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ),
                  ),

                if (!ordersLoading && ordersError == null)
                  ...orders.map((order) {
                    final items = order.items;
                    final status = order.status;
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.shopping_bag_outlined),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Order #${order.id}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            ...items.map<Widget>((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),

                                child: Text(
                                  '${item.name} x${item.quantity}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }),
                            const SizedBox(height: 8),
                            Text(
                              'Total: ${formatPrice(order.total)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Text(
                                  'Status: ',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  status,

                                  style: TextStyle(
                                    color: status == 'Pending'
                                        ? orange
                                        : status == 'Cancelled'
                                        ? Colors.red
                                        : Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            if (order.canCancel) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: ordersSaving
                                      ? null
                                      : () => cancelOrder(order.id),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                  ),
                                  child: const Text('Cancel Order'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: Get.find<AuthController>().logout,
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: const Text(
                      'Log Out',
                      style: TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
