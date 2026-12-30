// P03 – API istemcisi
import 'package:borsalig_mobile/core/errors/api_exception.dart';
import 'package:borsalig_mobile/services/token_storage.dart';
import 'package:dio/dio.dart';

/// [token], hatayı alan isteğin gittiği token'dır. Oturum bu arada değiştiyse
/// dinleyen taraf eski isteğin hatasını ayırt edebilir.
typedef AuthErrorCallback = void Function(String token, ApiException error);

/// Backend'e giden tek kapı: Bearer ekler, `RootEntity`'yi açar,
/// `ApiError`'ı [ApiException]'a çevirir.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenStorage tokenStorage,
    HttpClientAdapter? httpAdapter,
  }) : _dio = Dio(BaseOptions(baseUrl: baseUrl)) {
    if (httpAdapter != null) _dio.httpClientAdapter = httpAdapter;
    _dio.interceptors.add(_SessionInterceptor(tokenStorage, this));
  }

  static const defaultTimeout = Duration(seconds: 30);

  /// Uyuyan sunucunun açılması yaklaşık 2 dakika sürer (M20).
  static const wakeUpTimeout = Duration(seconds: 150);

  final Dio _dio;

  /// Token'lı bir istek 401 veya 403 aldığında çağrılır (P04 bağlar).
  AuthErrorCallback? onUnauthorized;
  AuthErrorCallback? onForbidden;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    Duration timeout = defaultTimeout,
    bool authenticated = true,
  }) => _send(
    'GET',
    path,
    query: query,
    timeout: timeout,
    authenticated: authenticated,
  );

  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Duration timeout = defaultTimeout,
    bool authenticated = true,
  }) => _send(
    'POST',
    path,
    data: data,
    query: query,
    timeout: timeout,
    authenticated: authenticated,
  );

  Future<dynamic> put(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Duration timeout = defaultTimeout,
    bool authenticated = true,
  }) => _send(
    'PUT',
    path,
    data: data,
    query: query,
    timeout: timeout,
    authenticated: authenticated,
  );

  Future<dynamic> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Duration timeout = defaultTimeout,
    bool authenticated = true,
  }) => _send(
    'DELETE',
    path,
    data: data,
    query: query,
    timeout: timeout,
    authenticated: authenticated,
  );

  Future<dynamic> _send(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    required Duration timeout,
    required bool authenticated,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: query,
        options: Options(
          method: method,
          connectTimeout: timeout,
          receiveTimeout: timeout,
          extra: {_authenticatedKey: authenticated},
        ),
      );
      final body = response.data;
      if (body is! Map<String, dynamic> || body['result'] != true) {
        throw ApiException(
          status: response.statusCode,
          message: _unexpectedAnswer,
        );
      }
      return body['data'];
    } on DioException catch (e) {
      final error = e.error;
      throw error is ApiException ? error : _toApiException(e);
    }
  }
}

const _authenticatedKey = 'authenticated';
const _tokenKey = 'token';
const _unexpectedAnswer = 'Sunucudan beklenmeyen bir cevap geldi';

/// dio'nun her istekte çalıştırdığı ara katman (Spring'deki filtre gibi).
class _SessionInterceptor extends Interceptor {
  _SessionInterceptor(this._tokens, this._client);

  final TokenStorage _tokens;
  final ApiClient _client;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokens.current;
    if (options.extra[_authenticatedKey] == true && token != null) {
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_tokenKey] = token;
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Login ve register token'sız gider: 401'leri form hatasıdır (M27).
    final token = err.requestOptions.extra[_tokenKey] as String?;
    final status = err.response?.statusCode;
    final isSessionError = token != null && (status == 401 || status == 403);
    final error = _toApiException(err, handledBySession: isSessionError);
    if (isSessionError) {
      final notify = status == 401
          ? _client.onUnauthorized
          : _client.onForbidden;
      notify?.call(token, error);
    }
    handler.next(err.copyWith(error: error));
  }
}

ApiException _toApiException(DioException e, {bool handledBySession = false}) {
  final response = e.response;
  if (response == null) {
    return const ApiException(message: 'Sunucuya ulaşılamadı');
  }
  final status = response.statusCode;
  if (status != null && status >= 500) {
    return ApiException(status: status, message: 'Sunucuda bir hata oluştu');
  }

  ApiException build(
    String message, {
    String? code,
    Map<String, String> fieldErrors = const {},
  }) => ApiException(
    status: status,
    code: code,
    message: message,
    fieldErrors: fieldErrors,
    handledBySession: handledBySession,
  );

  final body = response.data;
  final exception = body is Map<String, dynamic> ? body['exception'] : null;
  if (exception is! Map<String, dynamic>) return build(_unexpectedAnswer);

  final code = exception['code']?.toString();
  final message = exception['message'];
  if (message is String) return build(message, code: code);

  // Form hatası: [{field, message}] listesi (NFR-API-05).
  final fieldErrors = {
    if (message is List)
      for (final item in message)
        if (item case {
          'field': final String field,
          'message': final String text,
        })
          field: text,
  };
  return build(
    fieldErrors.isEmpty ? _unexpectedAnswer : fieldErrors.values.join('\n'),
    code: code,
    fieldErrors: fieldErrors,
  );
}
