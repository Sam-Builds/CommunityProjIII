import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ApiClient', () {
    test('attaches bearer token and clears session on 401', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeToken('jwt-test-token');

      var unauthorizedCalled = false;
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'));
      final adapter = _FakeHttpAdapter((options) {
        return ResponseBody.fromString(
          'Unauthorized',
          401,
          headers: {
            Headers.contentTypeHeader: ['text/plain'],
          },
        );
      });
      dio.httpClientAdapter = adapter;

      final client = ApiClient(
        baseUrl: 'http://localhost:5000',
        tokenStorage: tokenStorage,
        dio: dio,
        onUnauthorized: () {
          unauthorizedCalled = true;
        },
      );

      await expectLater(
        client.getProducts(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );

      expect(
        adapter.lastRequest?.headers['Authorization'],
        'Bearer jwt-test-token',
      );
      expect(unauthorizedCalled, isTrue);
      expect(await tokenStorage.readToken(), isNull);
    });
  });
}
