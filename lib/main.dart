import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/auth_controller.dart';
import 'controllers/cart_controller.dart';
import 'controllers/order_controller.dart';
import 'controllers/product_controller.dart';
import 'controllers/profile_controller.dart';
import 'models/user.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/auth/login.dart';
import 'screens/customer/home_page.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/order_service.dart';
import 'services/product_service.dart';
import 'services/user_service.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.apiClient});

  final ApiClient? apiClient;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _navigator = GlobalKey<NavigatorState>();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final ApiClient _api;
  late final AuthController _auth;
  late final Worker _sessionWorker;

  @override
  void initState() {
    super.initState();
    _api = widget.apiClient ?? ApiClient();
    _auth = Get.put(
      AuthController(
        _api,
        AuthService(_api),
        onSessionExpired: () => _messenger.currentState?.showSnackBar(
          const SnackBar(
            content: Text('Your session has expired. Please log in again.'),
          ),
        ),
      ),
    );
    _sessionWorker = ever(_auth.user, (AppUser? user) {
      if (user == null) {
        _messenger.currentState?.clearSnackBars();
        _navigator.currentState?.popUntil((route) => route.isFirst);
        _deleteFeatureControllers();
      } else {
        _registerFeatureControllers(user);
      }
    });
  }

  void _registerFeatureControllers(AppUser user) {
    Get.lazyPut(() => ProductController(ProductService(_api)));
    Get.lazyPut(() => CartController(CartService(_api)));
    Get.lazyPut(() => ProfileController(UserService(_api), user));
    Get.lazyPut(
      () => OrderController(
        OrderService(_api),
        admin: user.role == UserRole.admin,
      ),
    );
  }

  void _deleteFeatureControllers() {
    if (Get.isRegistered<ProductController>()) Get.delete<ProductController>();
    if (Get.isRegistered<CartController>()) Get.delete<CartController>();
    if (Get.isRegistered<ProfileController>()) Get.delete<ProfileController>();
    if (Get.isRegistered<OrderController>()) Get.delete<OrderController>();
  }

  @override
  void dispose() {
    _sessionWorker.dispose();
    _deleteFeatureControllers();
    Get.delete<AuthController>();
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigator,
      scaffoldMessengerKey: _messenger,
      debugShowCheckedModeBanner: false,
      home: Obx(
        () => switch (_auth.user.value?.role) {
          UserRole.admin => const AdminDashboard(),
          UserRole.customer => const HomePage(),
          null => const LoginPage(),
        },
      ),
    );
  }
}
