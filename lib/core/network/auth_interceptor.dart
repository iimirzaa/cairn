import 'package:cairn/core/storage/auth_session_manager.dart';
import 'package:cairn/core/storage/auth_token_storage.dart';
import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage, this._session);

  final AuthTokenStorage _storage;
  final AuthSessionManager _session;

  bool _isPublicAuthRoute(String path) {
    return path.contains('/auth/owner/login') ||
        path.contains('/auth/owner/signup') ||
        path.contains('/auth/owner/resend-otp') ||
        path.contains('/auth/owner/verify-otp') ||
        path.contains('/auth/owner/forgot-password') ||
        path.contains('/auth/owner/reset-password') ||
        path.contains('/auth/owner/refresh-token');
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublicAuthRoute(options.path)) {
      handler.next(options);
      return;
    }

    String? token;
    try {
      token = await _storage.accessToken;
    } catch (_) {
      await _session.expireSession();
    }
    if (token == null || token.isEmpty || !_session.isAuthenticated) {
      handler.reject(DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
        message: 'Authentication is required to access this resource.',
      ));
      return;
    }

    options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException error, ErrorInterceptorHandler handler) async {
    final request = error.requestOptions;
    if (_isPublicAuthRoute(request.path)) {
      handler.next(error);
      return;
    }

    // 403 means the identity was understood but lacks permission. Do not
    // destroy a valid session for ordinary resource-level authorization errors.
    // Only 401 (invalid/expired credentials) starts the refresh flow.
    if (error.response?.statusCode == 403) {
      handler.next(error);
      return;
    }

    if (error.response?.statusCode != 401) {
      handler.next(error);
      return;
    }

    // A retried request receiving 401 means the refreshed credentials are
    // also invalid. Lock the app and clear the local session immediately.
    if (request.extra['authRetried'] == true) {
      await _session.expireSession();
      handler.next(error);
      return;
    }

    final refreshed = await _session.refreshSession();
    if (!refreshed) {
      handler.next(error);
      return;
    }

    final newToken = await _storage.accessToken;
    if (newToken == null || newToken.isEmpty) {
      await _session.expireSession();
      handler.next(error);
      return;
    }

    try {
      request
        ..headers['Authorization'] = 'Bearer $newToken'
        ..extra['authRetried'] = true;
      final retryDio = Dio(BaseOptions(
        baseUrl: request.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: const {'Content-Type': 'application/json'},
      ));
      final response = await retryDio.fetch<dynamic>(request);
      handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _session.expireSession();
      }
      handler.next(retryError);
    } catch (_) {
      handler.next(error);
    }
  }
}
