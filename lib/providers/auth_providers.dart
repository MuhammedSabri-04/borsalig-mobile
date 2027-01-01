// P04 – Oturum provider'ları, P10 – ad ve şifre değiştirme, giriş geçişi
import 'dart:async';

import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/models/auth_result.dart';
import 'package:borsalig_mobile/models/login_request.dart';
import 'package:borsalig_mobile/models/register_request.dart';
import 'package:borsalig_mobile/models/user.dart';
import 'package:borsalig_mobile/providers/app_providers.dart';
import 'package:borsalig_mobile/providers/core_providers.dart';
import 'package:borsalig_mobile/providers/welcome_provider.dart';
import 'package:borsalig_mobile/repositories/auth_repository.dart';
import 'package:borsalig_mobile/repositories/impl/auth_repository_impl.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Oturumun üç hâli. `sealed` olduğu için `switch` üçünü de ister, biri
/// unutulursa kod derlenmez.
sealed class AuthState {
  const AuthState();
}

/// Açılışta `/users/me` bekleniyor. [error] doluysa cevap alınamadı.
final class AuthChecking extends AuthState {
  const AuthChecking({this.error});

  final ApiException? error;
}

final class SignedOut extends AuthState {
  const SignedOut();
}

final class SignedIn extends AuthState {
  const SignedIn(this.user);

  final User user;
}

final authRepositoryProvider = Provider<IAuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(apiClientProvider)),
);

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

/// Girişli kullanıcı. Girişsizken null.
final currentUserProvider = Provider<User?>(
  (ref) => switch (ref.watch(authProvider)) {
    SignedIn(:final user) => user,
    AuthChecking() || SignedOut() => null,
  },
);

/// Oturumu açar, sürdürür ve kapatır. Token'a `ApiClient` dışında sadece
/// burası dokunur.
class AuthNotifier extends Notifier<AuthState> {
  bool _signingOut = false;
  String? _refreshingToken;

  /// Kullanıcı adını değiştirdikçe artar. Öncesinde istenmiş `/users/me`
  /// cevabı böyle elenir.
  int _profileChanges = 0;

  TokenStorage get _tokens => ref.read(tokenStorageProvider);
  IAuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    final api = ref.watch(apiClientProvider)
      ..onUnauthorized = _onUnauthorized
      ..onForbidden = _onForbidden;
    ref.onDispose(() {
      api
        ..onUnauthorized = null
        ..onForbidden = null;
    });
    ref.listen(appActiveProvider, (_, active) {
      if (active) unawaited(refreshUser());
    });
    // `build` bitmeden durum değiştirilemez, okuma hemen ardından başlar.
    Future.microtask(restore);
    return const AuthChecking();
  }

  /// Saklı token'la oturumu geri açar (FR-AUTH-12). "Tekrar dene" de bunu
  /// çağırır.
  Future<void> restore() async {
    state = const AuthChecking();
    final token = await _tokens.read();
    if (!ref.mounted) return;
    if (token == null) {
      state = const SignedOut();
      return;
    }
    try {
      final user = await _repository.getMe(startup: true);
      if (_isCurrent(token)) state = SignedIn(user);
    } on ApiException catch (e) {
      // 401'de oturumu [_onUnauthorized] kapatır, burada hata gösterilmez.
      if (e.status != 401 && _isCurrent(token)) state = AuthChecking(error: e);
    }
  }

  /// Hata ekrana fırlatılır, durum değişmez.
  Future<void> login(LoginRequest request) async =>
      _open(await _repository.login(request));

  Future<void> register(RegisterRequest request) async =>
      _open(await _repository.register(request));

  Future<void> _open(AuthResult result) async {
    await _tokens.write(result.token);
    if (!ref.mounted) return;
    // Durumdan önce: geçiş, başlayacağı yeri Login ekrandayken okur.
    ref.read(welcomeProvider.notifier).start(result.user.displayName);
    state = SignedIn(result.user);
  }

  Future<void> logout() async {
    final token = _tokens.current;
    _signingOut = true;
    try {
      await _repository.logout();
    } on ApiException {
      // Sunucuda oturum tutulmaz (S7): cevap ne olursa olsun çıkılır.
    } finally {
      _signingOut = false;
    }
    if (token != null && _isCurrent(token)) await discardSession();
  }

  /// İstek atmadan çıkar: token silinir, kullanıcı bellekten kalkar.
  Future<void> discardSession() {
    // Bellekteki kopya hemen silinir, depo arkadan gelir.
    final deletion = _tokens.delete();
    state = const SignedOut();
    return deletion;
  }

  /// Yetkileri yeniden okur. Aynı oturum için aynı anda tek istek gider.
  Future<void> refreshUser() async {
    final token = _tokens.current;
    if (state is! SignedIn || token == null || token == _refreshingToken) {
      return;
    }
    _refreshingToken = token;
    final changes = _profileChanges;
    try {
      final user = await _repository.getMe();
      if (_isCurrent(token) && !_signingOut && changes == _profileChanges) {
        state = SignedIn(user);
      }
    } on ApiException {
      // Yenilenemezse eldeki yetkiler kalır. 401'i [_onUnauthorized] işler.
    } finally {
      if (_refreshingToken == token) _refreshingToken = null;
    }
  }

  /// Görünen adı değiştirir (FR-AUTH-13). Cevap `/users/me` ile aynı nesnedir
  /// ve oturumdaki kullanıcının yerine geçer, ayrıca okunmaz (FR-MOB-06). Hata
  /// ekrana fırlatılır.
  Future<void> updateDisplayName(String displayName) async {
    final token = _tokens.current;
    final user = await _repository.updateProfile(displayName);
    if (token == null || !_isCurrent(token) || _signingOut) return;
    _profileChanges++;
    state = SignedIn(user);
  }

  /// Oturum açık kalır, token değişmez (FR-AUTH-14). Hata ekrana fırlatılır.
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) => _repository.changePassword(
    oldPassword: oldPassword,
    newPassword: newPassword,
  );

  /// Cevap geldiğinde oturum hâlâ isteğin gittiği oturum mu? Çıkıştan veya
  /// yeni girişten sonra gelen eski cevap böyle elenir (FR-MOB-07).
  bool _isCurrent(String token) => ref.mounted && _tokens.current == token;

  void _onUnauthorized(String token, ApiException error) {
    if (!_isCurrent(token)) return;
    final signingOut = _signingOut;
    unawaited(discardSession());
    if (signingOut) return;
    _showMessage(
      error.code == _inactiveAccount
          ? error.message
          : 'Oturumun sona erdi, yeniden giriş yap',
    );
  }

  void _onForbidden(String token, ApiException error) {
    if (!_isCurrent(token) || _signingOut) return;
    _showMessage(error.message);
    unawaited(refreshUser());
  }

  void _showMessage(String text) =>
      ref.read(messageProvider.notifier).show(text);

  /// Backend'in "Hesabınız pasif" kodu.
  static const _inactiveAccount = '1007';
}
