import 'dart:async';

import 'package:ecommerceapp1/models/json_fields.dart';
import 'package:ecommerceapp1/services/api_client.dart';
import 'package:ecommerceapp1/services/product_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('sends authenticated search to the configured API prefix', () async {
    final api = ApiClient(
      baseUrl: 'https://store.example/api/',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/products');
        expect(request.url.queryParameters, {'search': 'mouse & keyboard'});
        expect(request.headers['authorization'], 'Bearer session-token');
        return http.Response('[]', 200);
      }),
    )..setToken('session-token');
    addTearDown(api.close);
    expect(await ProductService(api).list(search: 'mouse & keyboard'), isEmpty);
  });

  test(
    'handles missing configuration, timeouts, and connection failures',
    () async {
      final offline = ApiClient(baseUrl: '');
      addTearDown(offline.close);
      await expectLater(
        offline.request('GET', '/products', decode: (data) => data),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('API_BASE_URL'),
          ),
        ),
      );

      final waitingResponse = Completer<http.Response>();
      final slow = ApiClient(
        baseUrl: 'https://store.example',
        timeout: const Duration(milliseconds: 1),
        client: MockClient((_) => waitingResponse.future),
      )..setToken('token');
      addTearDown(slow.close);
      await expectLater(
        ProductService(slow).list(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('timed out'),
          ),
        ),
      );
      waitingResponse.complete(http.Response('[]', 200));

      final disconnected = ApiClient(
        baseUrl: 'https://store.example',
        client: MockClient(
          (_) async => throw http.ClientException('No connection'),
        ),
      )..setToken('token');
      addTearDown(disconnected.close);
      await expectLater(
        ProductService(disconnected).list(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('Could not connect'),
          ),
        ),
      );
    },
  );

  test(
    'normalizes malformed responses and preserves structured API errors',
    () async {
      final responses = [
        http.Response('{"total": 12}', 200),
        http.Response('{"message":"Out of stock","code":"OUT_OF_STOCK"}', 409),
        http.Response('<html>upstream error</html>', 502),
        http.Response('', 204),
      ];
      final api = ApiClient(
        baseUrl: 'https://store.example',
        client: MockClient((_) async => responses.removeAt(0)),
      )..setToken('token');
      addTearDown(api.close);

      await expectLater(
        ProductService(api).list(),
        throwsA(isA<ApiException>()),
      );
      await expectLater(
        api.request('POST', '/cart/items', decode: (data) => data as Json),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'status', 409)
              .having((e) => e.code, 'code', 'OUT_OF_STOCK')
              .having((e) => e.message, 'message', 'Out of stock'),
        ),
      );
      await expectLater(
        ProductService(api).list(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 502)),
      );
      await api.request<void>('DELETE', '/admin/products/1', decode: (_) {});
    },
  );

  test(
    'a delayed unauthorized response from an old session leaves the new session active',
    () async {
      final delayed = Completer<http.Response>();
      final api = ApiClient(
        baseUrl: 'https://store.example',
        client: MockClient((request) async {
          if (request.headers['authorization'] == 'Bearer old-token') {
            return delayed.future;
          }
          expect(request.headers['authorization'], 'Bearer new-token');
          return http.Response('[]', 200);
        }),
      )..setToken('old-token');
      addTearDown(api.close);
      api.onUnauthorized = () =>
          fail('The old request must not expire the new session');
      final oldRequest = ProductService(api).list();
      final oldRequestRejected = expectLater(
        oldRequest,
        throwsA(isA<ApiException>()),
      );
      api.setToken('new-token');
      delayed.complete(http.Response('', 401));
      await oldRequestRejected;
      expect(await ProductService(api).list(), isEmpty);
    },
  );
}
