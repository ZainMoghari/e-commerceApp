import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/product_controller.dart';
import '../../widgets/cart_icon.dart';
import '../../widgets/feedback.dart';
import '../../widgets/product_image.dart';
import 'cart_page.dart';
import 'details.dart';
import 'profile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController searchController = TextEditingController();

  final ProductController productController = Get.find<ProductController>();

  final cart = Get.find<CartController>();

  String searchQuery = '';
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FF),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        iconSize: 25,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CartPage()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfilePage()),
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

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, size: 28),
                  onPressed: Get.find<AuthController>().logout,
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: searchController,

                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                  productController.search(value);
                },
                decoration: InputDecoration(
                  hintText: 'Search products...',

                  prefixIcon: const Icon(Icons.search, color: Colors.black54),

                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            searchController.clear();
                            setState(() {
                              searchQuery = '';
                            });
                            productController.loadProducts();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 15,
                    horizontal: 12,
                  ),
                ),
              ),
              const SizedBox(height: 25),

              if (searchQuery.trim().isEmpty) ...[
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Best Selling',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              Expanded(
                child: Obx(() {
                  if (productController.loading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final error = productController.error.value;
                  if (error != null) {
                    return LoadError(
                      error,
                      onRetry: () =>
                          productController.loadProducts(searchQuery),
                    );
                  }
                  final filteredItems = productController.products.toList();
                  if (filteredItems.isEmpty) {
                    return const Center(
                      child: Text(
                        'No products found',
                        style: TextStyle(fontSize: 17, color: Colors.grey),
                      ),
                    );
                  }

                  return GridView.builder(
                    itemCount: filteredItems.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 200,
                          crossAxisSpacing: 5,
                          mainAxisSpacing: 5,
                        ),

                    itemBuilder: (context, i) {
                      final product = filteredItems[i];
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ItemDetails(product: product),
                            ),
                          );
                        },
                        child: Card(
                          surfaceTintColor: Colors.transparent,

                          child: Padding(
                            padding: const EdgeInsets.all(12.0),

                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 90,

                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),

                                  child: ProductImage(
                                    product.image,
                                    placeholder: const Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 45,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                                Text(
                                  product.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),
                                Text(
                                  product.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,

                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[400],
                                  ),
                                ),

                                const SizedBox(height: 10),
                                Text(
                                  formatPrice(product.price),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.amber[700],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
