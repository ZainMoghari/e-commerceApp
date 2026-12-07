import 'dart:convert';

import 'package:ecommerceapp1/controllers/cart_controller.dart';
import 'package:ecommerceapp1/controllers/order_controller.dart';
import 'package:ecommerceapp1/controllers/profile_controller.dart';
import 'package:ecommerceapp1/main.dart';
import 'package:ecommerceapp1/services/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const product = {
  'id': 10,
  'title': 'Test Headphones',
  'subtitle': 'Wireless headphones',
  'price': '50.25',
  'image': 'images/headphone.png',
};

Map<String, Object?> user(String role, {String address = 'Original address'}) =>
    {
      'id': 7,
      'name': 'Test User',
      'email': 'student@example.test',
      'role': role,
      'address': address,
    };

const order = {
  'id': 31,
  'email': 'student@example.test',
  'status': 'Pending',
  'items': [
    {'name': 'Test Headphones', 'quantity': 1},
  ],
  'total': 42.95,
  'canCancel': true,
};

http.Response jsonResponse(Object data, [int status = 200]) => http.Response(
  jsonEncode(data),
  status,
  headers: {'content-type': 'application/json'},
);

Future<void> pumpStore(WidgetTester tester, MockClient client) async {
  await tester.pumpWidget(
    MyApp(
      apiClient: ApiClient(
        baseUrl: 'https://store.example/api',
        client: client,
      ),
    ),
  );
}

Future<void> login(WidgetTester tester) async {
  await tester.enterText(
    find.byType(EditableText).at(0),
    'student@example.test',
  );
  await tester.enterText(find.byType(EditableText).at(1), 'test-password');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'starts without an API and keeps login and registration accessible',
    (tester) async {
      await tester.pumpWidget(
        MyApp(
          apiClient: ApiClient(
            baseUrl: '',
            client: MockClient(
              (_) async => fail('An unconfigured app cannot send requests'),
            ),
          ),
        ),
      );
      expect(
        find.text('Welcome to our online technical store'),
        findsOneWidget,
      );
      await login(tester);
      expect(find.textContaining('API_BASE_URL'), findsOneWidget);
      expect(find.text('Best Selling'), findsNothing);
      expect(find.text('Admin Dashboard'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sign Up'));
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
      expect(find.text('Address'), findsOneWidget);
    },
  );

  testWidgets('customer sees a retryable catalog and backend search results', (
    tester,
  ) async {
    var catalogCalls = 0;
    await pumpStore(
      tester,
      MockClient((request) async {
        switch (request.url.path) {
          case '/api/auth/login':
            expect(request.headers['authorization'], isNull);
            return jsonResponse({
              'token': 'customer-token',
              'user': user('customer'),
            });
          case '/api/products':
            catalogCalls++;
            if (catalogCalls == 1) return http.Response('', 503);
            if (request.url.queryParameters['search'] == 'headphones') {
              return jsonResponse([product]);
            }
            return jsonResponse([]);
          case '/api/cart':
            return jsonResponse({'items': [], 'total': 0, 'totalItems': 0});
          default:
            fail('Unexpected request ${request.method} ${request.url}');
        }
      }),
    );
    await login(tester);
    expect(find.text('Best Selling'), findsOneWidget);
    expect(find.text('Admin Dashboard'), findsNothing);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No products found'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'headphones');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Test Headphones'), findsOneWidget);
    expect(find.text(r'$50.25'), findsOneWidget);
    await tester.tap(find.text('Test Headphones'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Add To Cart'), 150);
    expect(find.text('Add To Cart'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cart uses the server total and payment waits for a provider', (
    tester,
  ) async {
    var orderPosts = 0;
    var cartQuantity = 0;
    Map<String, Object> cart() => {
      'items': cartQuantity == 0
          ? []
          : [
              {'product': product, 'quantity': cartQuantity},
            ],
      'totalItems': cartQuantity,
      'total': cartQuantity == 0
          ? 0
          : cartQuantity == 1
          ? 42.95
          : 80.50,
    };
    await pumpStore(
      tester,
      MockClient((request) async {
        switch (request.url.path) {
          case '/api/auth/login':
            return jsonResponse({
              'token': 'customer-token',
              'user': user('customer'),
            });
          case '/api/products':
            return jsonResponse([product]);
          case '/api/cart':
            return jsonResponse(cart());
          case '/api/cart/items':
            expect(request.method, 'POST');
            expect(jsonDecode(request.body), {
              'productId': '10',
              'quantity': 1,
            });
            cartQuantity = 1;
            return jsonResponse(cart());
          case '/api/cart/items/10':
            expect(request.method, 'PUT');
            expect(jsonDecode(request.body), {'quantity': 2});
            cartQuantity = 2;
            return jsonResponse(cart());
          case '/api/orders':
            orderPosts++;
            expect(jsonDecode(request.body), {
              'paymentToken': 'test-provider-token',
            });
            return jsonResponse(order, 201);
          default:
            fail('Unexpected request ${request.method} ${request.url}');
        }
      }),
    );
    await login(tester);
    await tester.tap(find.text('Test Headphones'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Add To Cart'), 150);
    await tester.tap(find.text('Add To Cart'));
    await tester.pumpAndSettle();
    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text(r'$42.95'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text(r'$80.50'), findsOneWidget);
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Payment Details'), findsOneWidget);
    expect(
      find
          .byType(EditableText)
          .evaluate()
          .every((element) => (element.widget as EditableText).readOnly),
      isTrue,
    );
    await tester.tap(find.text('Pay Now'));
    await tester.pumpAndSettle();
    expect(find.text('Online payments are not available yet.'), findsOneWidget);
    expect(find.text('Order Placed Successfully!'), findsNothing);
    expect(orderPosts, 0);
    expect(cartQuantity, 2);

    final created = await Get.find<OrderController>().checkout(
      paymentToken: 'test-provider-token',
    );
    expect(created.id, '31');
    expect(orderPosts, 1);
  });

  testWidgets(
    'profile saves and cancels through the API and logout clears state',
    (tester) async {
      await pumpStore(
        tester,
        MockClient((request) async {
          switch (request.url.path) {
            case '/api/auth/login':
              return jsonResponse({
                'token': 'customer-token',
                'user': user('customer'),
              });
            case '/api/products':
              return jsonResponse([]);
            case '/api/cart':
              return jsonResponse({'items': [], 'totalItems': 0, 'total': 0});
            case '/api/me':
              return jsonResponse(user('customer'));
            case '/api/me/address':
              expect(request.method, 'PUT');
              expect(jsonDecode(request.body), {'address': 'New address'});
              return jsonResponse(user('customer', address: 'New address'));
            case '/api/orders':
              return jsonResponse([order]);
            case '/api/orders/31/cancel':
              expect(request.method, 'POST');
              return jsonResponse({
                ...order,
                'status': 'Cancelled',
                'canCancel': false,
              });
            case '/api/auth/logout':
              expect(request.headers['authorization'], 'Bearer customer-token');
              return http.Response('', 204);
            default:
              fail('Unexpected request ${request.method} ${request.url}');
          }
        }),
      );
      await login(tester);
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Order #31'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'New address');
      await tester.tap(find.text('Save Address'));
      await tester.pumpAndSettle();
      expect(find.text('Address saved successfully!'), findsOneWidget);
      await tester.ensureVisible(find.text('Cancel Order'));
      await tester.tap(find.text('Cancel Order'));
      await tester.pumpAndSettle();
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Cancel Order'), findsNothing);
      await tester.ensureVisible(find.text('Log Out'));
      await tester.tap(find.text('Log Out'));
      await tester.pumpAndSettle();
      expect(find.text('Login to your account'), findsOneWidget);
      expect(Get.isRegistered<CartController>(), isFalse);
      expect(Get.isRegistered<ProfileController>(), isFalse);
      expect(Get.isRegistered<OrderController>(), isFalse);
    },
  );

  testWidgets(
    'admin saves product fields and displays the returned order status',
    (tester) async {
      var products = <Map<String, Object?>>[product];
      await pumpStore(
        tester,
        MockClient((request) async {
          switch (request.url.path) {
            case '/api/auth/login':
              return jsonResponse({
                'token': 'admin-token',
                'user': user('admin'),
              });
            case '/api/products':
              return jsonResponse(products);
            case '/api/admin/products':
              expect(request.method, 'POST');
              final body = jsonDecode(request.body) as Map<String, dynamic>;
              expect(body, {
                'title': 'Keyboard',
                'subtitle': 'Compact',
                'price': 20.0,
              });
              final created = {'id': 11, ...body};
              products = [...products, created];
              return jsonResponse(created, 201);
            case '/api/admin/orders':
              return jsonResponse([order]);
            case '/api/admin/orders/31/status':
              expect(request.method, 'PATCH');
              expect(jsonDecode(request.body), {'status': 'Processing'});
              return jsonResponse({
                ...order,
                'status': 'Completed',
                'canCancel': false,
              });
            default:
              fail('Unexpected request ${request.method} ${request.url}');
          }
        }),
      );
      await login(tester);
      await tester.tap(find.text('Add Product'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).at(0), 'Keyboard');
      await tester.enterText(find.byType(EditableText).at(1), 'Compact');
      await tester.enterText(find.byType(EditableText).at(2), '20');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Keyboard'), findsOneWidget);

      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(find.text('Manage Orders'), findsOneWidget);
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Processing').last);
      await tester.pumpAndSettle();
      final dropdown = tester.widget<DropdownButton<String>>(
        find.byType(DropdownButton<String>),
      );
      expect(dropdown.value, 'Completed');
    },
  );

  testWidgets(
    'admin displays both management tabs and a 401 closes the session',
    (tester) async {
      await pumpStore(
        tester,
        MockClient((request) async {
          switch (request.url.path) {
            case '/api/auth/login':
              return jsonResponse({
                'token': 'admin-token',
                'user': user('admin'),
              });
            case '/api/products':
              return jsonResponse([]);
            case '/api/admin/orders':
              expect(request.headers['authorization'], 'Bearer admin-token');
              return http.Response('', 401);
            default:
              fail('Unexpected request ${request.method} ${request.url}');
          }
        }),
      );
      await login(tester);
      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.text('Manage Products'), findsOneWidget);
      expect(find.text('No products available'), findsOneWidget);
      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(find.text('Login to your account'), findsOneWidget);
      expect(find.textContaining('session has expired'), findsOneWidget);
      expect(find.text('Admin Dashboard'), findsNothing);
    },
  );

  testWidgets('the four bundled product assets are available', (tester) async {
    for (final path in [
      'images/elden.jpg',
      'images/headphone.png',
      'images/smart.png',
      'images/smartwatch.png',
    ]) {
      expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0));
    }
  });
}
