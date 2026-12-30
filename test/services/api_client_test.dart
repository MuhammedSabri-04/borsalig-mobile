// P03 – API istemcisi testleri
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const unexpected = 'Sunucudan beklenmeyen bir cevap geldi';
  late TokenStorage tokens;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'token-1'});
    tokens = TokenStorage();
    await tokens.read();
  });

  ApiClient clientOf(FakeHttpAdapter adapter) => ApiClient(
    baseUrl: 'https://example.com/api/v1',
    tokenStorage: tokens,
    httpAdapter: adapter,
  );

  /// İsteği atar ve beklenen hatayı döner.
  Future<ApiException> errorOf(Future<dynamic> request) async {
    try {
      await request;
    } on ApiException catch (e) {
      return e;
    }
    fail('ApiException bekleniyordu');
  }

  Future<ApiException> errorFor(ResponseBody answer) =>
      errorOf(clientOf(FakeHttpAdapter((_) => answer)).get('/x'));

  group('Başarılı cevap', () {
    test('NFR-API-03 RootEntity açılır, bilinmeyen alan sorun olmaz', () async {
      final adapter = FakeHttpAdapter((_) => okAnswer({'count': 3}));
      expect(await clientOf(adapter).get('/x', query: {'page': 0}), {
        'count': 3,
      });
      expect(
        adapter.requests.single.uri.toString(),
        'https://example.com/api/v1/x?page=0',
      );
    });

    test('NFR-API-03 data boş olabilir', () async {
      final client = clientOf(FakeHttpAdapter((_) => okAnswer(null)));
      expect(await client.post('/x'), isNull);
    });

    test('NFR-API-03 dört metot gövdeyi ve metodu doğru gönderir', () async {
      final adapter = FakeHttpAdapter((_) => okAnswer(null));
      final client = clientOf(adapter);
      await client.get('/x');
      await client.post('/x', data: {'a': 1});
      await client.put('/x', data: {'a': 2});
      await client.delete('/x');

      expect(adapter.requests.map((r) => r.method), [
        'GET',
        'POST',
        'PUT',
        'DELETE',
      ]);
      expect(adapter.requests[2].data, {'a': 2});
    });
  });

  group('Oturum', () {
    test('FR-MOB-04 token Bearer başlığıyla gider', () async {
      final adapter = FakeHttpAdapter((_) => okAnswer(null));
      await clientOf(adapter).get('/x');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer token-1',
      );
    });

    test('FR-MOB-04 401 isteğin kendi token\'ıyla bildirilir', () async {
      final client = clientOf(
        FakeHttpAdapter((_) async {
          // Cevap gelmeden başka bir hesapla giriş yapılmış.
          await tokens.write('token-2');
          return errorAnswer(401, '1005', 'Kimlik doğrulaması gerekli');
        }),
      );
      final reported = <String>[];
      client.onUnauthorized = (token, error) =>
          reported.add('$token ${error.code}');

      final error = await errorOf(client.get('/x'));
      expect(reported, ['token-1 1005']);
      expect(error.handledBySession, isTrue);
    });

    test('FR-MOB-04 token\'sız istekteki 401 oturumu etkilemez', () async {
      final adapter = FakeHttpAdapter(
        (_) => errorAnswer(401, '1008', 'E-posta veya şifre hatalı'),
      );
      final client = clientOf(adapter);
      var calls = 0;
      client.onUnauthorized = (_, _) => calls++;

      final error = await errorOf(client.post('/x', authenticated: false));
      expect(calls, 0);
      expect(error.handledBySession, isFalse);
      expect(error.message, 'E-posta veya şifre hatalı');
      expect(
        adapter.requests.single.headers.containsKey('Authorization'),
        isFalse,
      );
    });

    test('FR-MOB-05 403 ayrı bildirilir ve oturum mesajıdır', () async {
      final client = clientOf(
        FakeHttpAdapter(
          (_) => errorAnswer(403, '1006', 'Bu işlem için yetkiniz yok'),
        ),
      );
      final reported = <String>[];
      client
        ..onUnauthorized = ((_, _) => reported.add('401'))
        ..onForbidden = ((_, error) => reported.add(error.message));

      final error = await errorOf(client.get('/x'));
      expect(reported, ['Bu işlem için yetkiniz yok']);
      expect(error.handledBySession, isTrue);
    });
  });

  group('Hata çözümleme', () {
    test('NFR-MOB-02 düz metin mesaj aynen alınır', () async {
      final error = await errorFor(errorAnswer(422, '1004', 'Yetersiz bakiye'));
      expect(error.status, 422);
      expect(error.code, '1004');
      expect(error.message, 'Yetersiz bakiye');
      expect(error.handledBySession, isFalse);
    });

    test('NFR-API-05 alan hataları alan adıyla ayrılır', () async {
      final error = await errorFor(
        errorAnswer(400, '1002', [
          {'field': 'email', 'message': 'E-posta boş olamaz'},
          {'field': 'password', 'message': 'Şifre boş olamaz'},
        ]),
      );
      expect(error.fieldErrors, {
        'email': 'E-posta boş olamaz',
        'password': 'Şifre boş olamaz',
      });
      expect(error.message, 'E-posta boş olamaz\nŞifre boş olamaz');
    });

    test('NFR-MOB-02 5xx gövdesi kullanıcıya gösterilmez', () async {
      for (final answer in [
        errorAnswer(500, '9999', 'NullPointerException'),
        textAnswer(502, '<html>Bad gateway</html>'),
      ]) {
        final error = await errorFor(answer);
        expect(error.message, 'Sunucuda bir hata oluştu');
        expect(error.isNetwork, isFalse);
      }
    });

    test('NFR-MOB-02 beklenmeyen cevap uygulamayı çökertmez', () async {
      for (final answer in [
        textAnswer(200, '<html>Sunucu uyanıyor</html>'),
        jsonAnswer(200, {'result': false}),
        jsonAnswer(200, [1, 2]),
        textAnswer(401, ''),
        jsonAnswer(404, {'hata': 'başka biçim'}),
        errorAnswer(400, '1002', null),
        errorAnswer(400, '1002', [
          1,
          {'field': 'email'},
        ]),
      ]) {
        final error = await errorFor(answer);
        expect(error.message, unexpected);
        expect(error.isNetwork, isFalse);
      }
    });

    test('NFR-MOB-02 cevap gelmezse ağ hatasıdır', () async {
      final client = clientOf(
        FakeHttpAdapter(
          (request) => throw DioException.connectionTimeout(
            timeout: ApiClient.defaultTimeout,
            requestOptions: request,
          ),
        ),
      );
      final error = await errorOf(client.get('/x'));
      expect(error.message, 'Sunucuya ulaşılamadı');
      expect(error.isNetwork, isTrue);
    });
  });

  test('NFR-MOB-03 istek 30 saniye, uyanma beklenirken 150 saniye', () async {
    final adapter = FakeHttpAdapter((_) => okAnswer(null));
    final client = clientOf(adapter);
    await client.get('/x');
    await client.get('/x', timeout: ApiClient.wakeUpTimeout);

    expect(adapter.requests.map((r) => r.connectTimeout?.inSeconds), [30, 150]);
    expect(adapter.requests.map((r) => r.receiveTimeout?.inSeconds), [30, 150]);
  });

  test('NFR-MOB-04 hata metninde token ve gövde yoktur', () async {
    final client = clientOf(
      FakeHttpAdapter((_) => errorAnswer(409, '1003', 'Bu e-posta kayıtlı')),
    );
    final error = await errorOf(
      client.post('/x', data: {'password': 'gizli-deger'}),
    );
    expect('$error', isNot(contains('token-1')));
    expect('$error', isNot(contains('gizli-deger')));
  });
}
