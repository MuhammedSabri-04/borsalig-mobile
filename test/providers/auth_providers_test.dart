// P04 – Oturum testleri, P10 – ad ve şifre değiştirme
import 'dart:async';

import 'package:borsalig_mobile/core/constants/permissions.dart';
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/login_request.dart';
import 'package:borsalig_mobile/models/register_request.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/auth_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/permission_providers.dart';
import 'package:borsalig_mobile/services/api_client.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_http_adapter.dart';
import '../support/test_users.dart';

const _expired = 'Oturumun sona erdi, yeniden giriş yap';
const _network = ApiException(message: 'Sunucuya ulaşılamadı');
const _login = LoginRequest(email: 'elif@example.com', password: 'ornek-sifre');

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthRepository repository;
  late ProviderContainer container;
  late List<String> messages;

  /// Oturumu açılış anından başlatır. [http] verilirse sahte repository yerine
  /// gerçek repository ve `ApiClient` çalışır, sadece ağ sahtedir.
  void start({String? savedToken, FakeHttpAdapter? http}) {
    FlutterSecureStorage.setMockInitialValues({'auth_token': ?savedToken});
    messages = [];
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        if (http == null)
          authRepositoryProvider.overrideWithValue(repository)
        else
          apiClientProvider.overrideWith(
            (ref) => ApiClient(
              baseUrl: 'https://example.com/api/v1',
              tokenStorage: ref.watch(tokenStorageProvider),
              httpAdapter: http,
            ),
          ),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(messageProvider, (_, message) => messages.add(message!.text))
      ..listen(authProvider, (_, _) {});
  }

  AuthState state() => container.read(authProvider);
  AuthNotifier auth() => container.read(authProvider.notifier);
  String? name() => container.read(currentUserProvider)?.displayName;
  Future<Map<String, String>> stored() =>
      const FlutterSecureStorage().readAll();

  /// Bekleyen bütün cevapların işlenmesini sağlar.
  Future<void> settle() => pumpEventQueue();

  setUp(() => repository = FakeAuthRepository());

  group('Açılış', () {
    test('FR-MOB-02 token yoksa istek atılmadan girişsiz başlar', () async {
      start();
      expect(state(), isA<AuthChecking>());
      await settle();
      expect(state(), isA<SignedOut>());
      expect(repository.meRequests, isEmpty);
    });

    test('FR-MOB-02 token geçerliyse oturum geri açılır', () async {
      start(savedToken: 'token-1');
      await settle();
      expect(name(), 'Elif Demir');
      expect(container.read(permissionsProvider), investor.permissions);
      expect(repository.meRequests, [true]);
    });

    test('FR-MOB-02 token geçersizse silinir ve girişsiz başlar', () async {
      final http = FakeHttpAdapter(
        (_) => errorAnswer(401, '1005', 'Kimlik doğrulaması gerekli'),
      );
      start(savedToken: 'token-1', http: http);
      final states = <AuthState>[];
      container.listen(authProvider, (_, next) => states.add(next));
      await settle();
      expect(state(), isA<SignedOut>());
      expect(await stored(), isEmpty);
      expect(messages, [_expired]);
      expect(states.whereType<AuthChecking>(), isEmpty, reason: 'hata yok');
    });

    test(
      'FR-MOB-02 sunucuya ulaşılamazsa token kalır, yeniden denenir',
      () async {
        repository.error = _network;
        start(savedToken: 'token-1');
        await settle();
        expect((state() as AuthChecking).error, same(_network));
        expect(await stored(), {'auth_token': 'token-1'});

        repository.error = null;
        await auth().restore();
        expect(name(), 'Elif Demir');
      },
    );

    test('FR-MOB-02 açılıştaki çıkış istek atmaz', () async {
      repository.error = _network;
      start(savedToken: 'token-1');
      await settle();
      await auth().discardSession();
      expect(state(), isA<SignedOut>());
      expect(await stored(), isEmpty);
      expect(repository.logoutCount, 0);
    });
  });

  group('Giriş ve kayıt', () {
    test('FR-AUTH-05 giriş token\'ı yazar ve oturumu açar', () async {
      start();
      await settle();
      await auth().login(_login);
      expect(name(), 'Elif Demir');
      expect(await stored(), {'auth_token': 'token-1'});
    });

    test('FR-AUTH-01 kayıt ayrıca giriş istemez', () async {
      start();
      await settle();
      await auth().register(
        const RegisterRequest(
          email: 'elif@example.com',
          password: 'ornek-sifre',
          displayName: 'Elif Demir',
        ),
      );
      expect(state(), isA<SignedIn>());
      expect(await stored(), {'auth_token': 'token-1'});
      expect(repository.logins, isEmpty);
    });

    test('FR-AUTH-06 başarısız giriş ekrana fırlatılır', () async {
      const error = ApiException(
        status: 401,
        code: '1008',
        message: 'E-posta veya şifre hatalı',
      );
      repository.error = error;
      start();
      await settle();
      await expectLater(auth().login(_login), throwsA(same(error)));
      expect(state(), isA<SignedOut>());
      expect(await stored(), isEmpty);
      expect(messages, isEmpty);
    });
  });

  group('401', () {
    test('FR-MOB-04 aynı anda gelen iki 401 oturumu bir kez kapatır', () async {
      var open = true;
      final http = FakeHttpAdapter(
        (request) => open
            ? okAnswer(userJson(investor))
            : errorAnswer(401, '1005', 'Kimlik doğrulaması gerekli'),
      );
      start(savedToken: 'token-1', http: http);
      await settle();
      expect(state(), isA<SignedIn>());
      open = false;
      final closed = <AuthState>[];
      container.listen(authProvider, (_, next) => closed.add(next));

      final api = container.read(apiClientProvider);
      await Future.wait([
        for (final path in ['/orders', '/portfolios'])
          expectLater(api.get(path), throwsA(isA<ApiException>())),
      ]);
      await settle();
      expect(closed, [isA<SignedOut>()]);
      expect(messages, [_expired]);
      expect(await stored(), isEmpty);
    });

    test('FR-MOB-04 eski token\'ın 401\'i yeni oturumu kapatmaz', () async {
      start(savedToken: 'token-1');
      await settle();
      await auth().logout();
      repository.token = 'token-2';
      await auth().login(_login);

      container.read(apiClientProvider).onUnauthorized!(
        'token-1',
        const ApiException(status: 401, code: '1005', message: 'x'),
      );
      await settle();
      expect(state(), isA<SignedIn>());
      expect(await stored(), {'auth_token': 'token-2'});
      expect(messages, isEmpty);
    });

    test('FR-MOB-04 pasif hesapta backend mesajı gösterilir', () async {
      start(savedToken: 'token-1');
      await settle();
      container.read(apiClientProvider).onUnauthorized!(
        'token-1',
        const ApiException(
          status: 401,
          code: '1007',
          message: 'Hesabınız pasif',
        ),
      );
      expect(state(), isA<SignedOut>());
      expect(messages, ['Hesabınız pasif']);
    });
  });

  group('Yetki yenileme', () {
    const forbidden = ApiException(
      status: 403,
      code: '1006',
      message: 'Bu işlem için yetkiniz yok',
    );

    test(
      'FR-MOB-05 403 oturumu kapatmaz, yetkiler bir kez yenilenir',
      () async {
        start(savedToken: 'token-1');
        await settle();
        repository
          ..user = viewer
          ..gate = Completer();
        final onForbidden = container.read(apiClientProvider).onForbidden!;
        onForbidden('token-1', forbidden);
        onForbidden('token-1', forbidden);
        expect(messages, [forbidden.message, forbidden.message]);
        expect(repository.meRequests, [true, false], reason: 'tek yenileme');

        repository.gate!.complete();
        await settle();
        expect(state(), isA<SignedIn>());
        expect(container.read(permissionsProvider), {Permissions.leagueRead});
      },
    );

    test('FR-MOB-05 yenileme hata alırsa eldeki yetkiler kalır', () async {
      start(savedToken: 'token-1');
      await settle();
      repository.error = _network;
      await auth().refreshUser();
      expect(container.read(permissionsProvider), investor.permissions);
      expect(messages, isEmpty);

      repository
        ..error = null
        ..user = viewer;
      await auth().refreshUser();
      expect(container.read(permissionsProvider), viewer.permissions);
    });

    test('FR-MOB-06 uygulama öne gelince yetkiler yenilenir', () async {
      addTearDown(
        () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      start(savedToken: 'token-1');
      await settle();
      for (final lifecycle in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        binding.handleAppLifecycleStateChanged(lifecycle);
      }
      expect(container.read(appActiveProvider), isFalse);
      expect(repository.meRequests, [true]);

      repository.user = viewer;
      for (final lifecycle in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        binding.handleAppLifecycleStateChanged(lifecycle);
      }
      await settle();
      expect(repository.meRequests, [true, false]);
      expect(name(), 'Can Kaya');
    });

    test('FR-MOB-06 girişsizken öne gelmek istek atmaz', () async {
      start();
      await settle();
      await auth().refreshUser();
      expect(repository.meRequests, isEmpty);
    });
  });

  group('Profil', () {
    test('FR-AUTH-13 yeni ad oturumdaki kullanıcıya geçer', () async {
      start(savedToken: 'token-1');
      await settle();
      await auth().updateDisplayName('Elif D.');
      expect(name(), 'Elif D.');
      expect(repository.names, ['Elif D.']);
    });

    test('FR-MOB-06 ad değişince `/users/me` ayrıca okunmaz', () async {
      start(savedToken: 'token-1');
      await settle();
      await auth().updateDisplayName('Elif D.');
      expect(repository.meRequests, [true], reason: 'sadece açılıştaki');
      expect(container.read(permissionsProvider), investor.permissions);
    });

    test(
      'FR-MOB-06 ad değişirken süren okuma eski adı geri getirmez',
      () async {
        start(savedToken: 'token-1');
        await settle();
        final late = repository.gate = Completer();
        final refresh = auth().refreshUser();
        repository.gate = null;
        await auth().updateDisplayName('Elif D.');

        late.complete();
        await refresh;
        expect(name(), 'Elif D.');
        await auth().refreshUser();
        expect(name(), 'Elif D.', reason: 'sonraki okuma yine çalışır');
        expect(repository.meRequests, [true, false, false]);
      },
    );

    test('FR-AUTH-13 hata ekrana fırlatılır, ad değişmez', () async {
      start(savedToken: 'token-1');
      await settle();
      repository.profileError = _network;
      await expectLater(
        auth().updateDisplayName('Elif D.'),
        throwsA(same(_network)),
      );
      expect(name(), 'Elif Demir');
      expect(messages, isEmpty);
    });

    test('FR-MOB-07 ad kaydı sürerken çıkılırsa kullanıcı geri '
        'gelmez', () async {
      start(savedToken: 'token-1');
      await settle();
      final late = repository.gate = Completer();
      final update = auth().updateDisplayName('Elif D.');
      repository.gate = null;
      await auth().logout();
      late.complete();
      await update;
      expect(state(), isA<SignedOut>());

      // Yeni kullanıcının adı da değişmez.
      repository
        ..token = 'token-2'
        ..user = viewer;
      await auth().login(_login);
      expect(name(), 'Can Kaya');
    });

    test('FR-AUTH-14 şifre değişince oturum olduğu gibi kalır', () async {
      start(savedToken: 'token-1');
      await settle();
      final before = state();
      await auth().changePassword(
        oldPassword: 'eski-ornek',
        newPassword: 'yeni-ornek',
      );
      expect(repository.passwords.single, (
        oldPassword: 'eski-ornek',
        newPassword: 'yeni-ornek',
      ));
      expect(state(), same(before));
      expect(await stored(), {'auth_token': 'token-1'});
    });

    test('FR-AUTH-14 yanlış eski şifre oturumu kapatmaz', () async {
      final http = FakeHttpAdapter(
        (request) => request.method == 'PUT'
            ? errorAnswer(422, '1004', 'Eski şifre yanlış')
            : okAnswer(userJson(investor)),
      );
      start(savedToken: 'token-1', http: http);
      await settle();
      await expectLater(
        auth().changePassword(oldPassword: 'x', newPassword: 'yeni-ornek'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Eski şifre yanlış',
          ),
        ),
      );
      expect(state(), isA<SignedIn>());
      expect(messages, isEmpty);
    });
  });

  group('Çıkış', () {
    test('FR-AUTH-15 istek hata alsa da çıkış tamamlanır', () async {
      start(savedToken: 'token-1');
      await settle();
      repository.error = _network;
      await auth().logout();
      expect(repository.logoutCount, 1);
      expect(state(), isA<SignedOut>());
      expect(await stored(), isEmpty);
      expect(messages, isEmpty);
    });

    test('FR-AUTH-15 çıkış sürerken gelen 401 mesaj üretmez', () async {
      start(savedToken: 'token-1');
      await settle();
      repository.gate = Completer();
      final logout = auth().logout();
      container.read(apiClientProvider).onUnauthorized!(
        'token-1',
        const ApiException(status: 401, code: '1005', message: 'x'),
      );
      repository.gate!.complete();
      await logout;
      expect(state(), isA<SignedOut>());
      expect(messages, isEmpty);
    });

    test('FR-MOB-07 çıkıştan sonra gelen eski kullanıcı atılır', () async {
      start(savedToken: 'token-1');
      await settle();
      final late = repository.gate = Completer();
      final refresh = auth().refreshUser();
      repository.gate = null;
      await auth().logout();
      repository
        ..token = 'token-2'
        ..user = viewer;
      await auth().login(_login);

      late.complete();
      await refresh;
      expect(name(), 'Can Kaya');
    });

    test('FR-MOB-07 çıkış sürerken gelen kullanıcı bilgisi atılır', () async {
      start(savedToken: 'token-1');
      await settle();
      final answer = repository.gate = Completer();
      repository.user = viewer;
      final refresh = auth().refreshUser();
      final logoutAnswer = repository.gate = Completer();
      final logout = auth().logout();

      answer.complete();
      await refresh;
      expect(name(), 'Elif Demir', reason: 'eski bilgi değişmez');
      logoutAnswer.complete();
      await logout;
      expect(state(), isA<SignedOut>());
    });
  });
}
