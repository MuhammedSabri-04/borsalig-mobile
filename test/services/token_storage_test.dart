// P03 – Token saklama testleri
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Okurken hep hata veren depo: şifre anahtarı kaybolmuş cihaz.
class _BrokenStorage implements FlutterSecureStorage {
  final deletedKeys = <String>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #read) {
      return Future<String?>.error(PlatformException(code: 'unwrap'));
    }
    if (invocation.memberName == #delete) {
      deletedKeys.add(invocation.namedArguments[#key] as String);
      return Future<void>.value();
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('FR-MOB-01 token şifreli depoda tek anahtarla saklanır', () async {
    FlutterSecureStorage.setMockInitialValues({});
    await TokenStorage().write('token-1');

    expect(await const FlutterSecureStorage().readAll(), {
      'auth_token': 'token-1',
    });
  });

  test('FR-MOB-01 uygulama yeniden açılınca token okunur', () async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'token-1'});
    final storage = TokenStorage();
    expect(storage.current, isNull);

    expect(await storage.read(), 'token-1');
    expect(storage.current, 'token-1');
  });

  test('FR-MOB-01 silinen token bellekte ve depoda kalmaz', () async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'token-1'});
    final storage = TokenStorage();
    await storage.read();
    await storage.delete();

    expect(storage.current, isNull);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
  });

  test('FR-MOB-01 okunamayan token silinir ve yok sayılır', () async {
    final broken = _BrokenStorage();
    final storage = TokenStorage(broken);

    expect(await storage.read(), isNull);
    expect(storage.current, isNull);
    expect(broken.deletedKeys, ['auth_token']);
  });
}
