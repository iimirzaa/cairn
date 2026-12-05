import 'dart:async';
import 'dart:convert';

import 'package:cairn/core/config/api_config.dart';
import 'package:cairn/core/storage/auth_token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

enum AuthSessionStatus { checking, authenticated, unauthenticated, unavailable }

/// The single source of truth for owner authentication.
/// The dashboard is only available after a server-validated session exists.
class AuthSessionManager extends ChangeNotifier {
  AuthSessionManager(this._storage);

  final AuthTokenStorage _storage;
  AuthSessionStatus _status = AuthSessionStatus.checking;
  Future<bool>? _refreshing;
  Timer? _refreshTimer;

  AuthSessionStatus get status => _status;
  bool get isAuthenticated => _status == AuthSessionStatus.authenticated;

  /// Always validates the refresh token with the backend before unlocking UI.
  Future<bool> restoreSession() async {
    _refreshTimer?.cancel();
    _setStatus(AuthSessionStatus.checking);
    return refreshSession();
  }

  /// Refreshes are single-flight: simultaneous 401 responses share one call.
  Future<bool> refreshSession() {
    _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
    return _refreshing!;
  }

  Future<bool> _refresh() async {
    try {
      final refreshToken = await _storage.refreshToken;
      if (refreshToken == null || refreshToken.isEmpty) {
        await expireSession();
        return false;
      }

      // Separate Dio instance prevents refresh recursion through AuthInterceptor.
      final response = await Dio(BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 12),
        sendTimeout: const Duration(seconds: 12),
        headers: {'Content-Type': 'application/json'},
      )).post<Map<String, dynamic>>(
        '/auth/owner/refresh-token',
        data: {'refreshToken': refreshToken},
      );

      final payload = _unwrap(response.data ?? <String, dynamic>{});
      final access = payload['accessToken']?.toString();
      final refresh = payload['refreshToken']?.toString();
      if (access == null || access.isEmpty || refresh == null || refresh.isEmpty) {
        await expireSession();
        return false;
      }

      final user = payload['user'] is Map
          ? Map<String, dynamic>.from(payload['user'] as Map)
          : <String, dynamic>{};
      final role = (user['role'] ?? payload['role'])?.toString().toLowerCase();
      // If the backend returns a role, never allow a non-owner token into OwnerApp.
      if (role != null && role.isNotEmpty && role != 'owner') {
        await expireSession();
        return false;
      }

      await _storage.saveSession(
        accessToken: access,
        refreshToken: refresh,
        companyName: user['companyName']?.toString() ?? payload['companyName']?.toString(),
      );
      _setStatus(AuthSessionStatus.authenticated);
      _scheduleRefresh(access);
      return true;
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      if (code == 401 || code == 403) {
        await expireSession();
      } else {
        // Keep credentials for a retry, but do not expose the dashboard offline.
        _setStatus(AuthSessionStatus.unavailable);
      }
      return false;
    } catch (_) {
      _setStatus(AuthSessionStatus.unavailable);
      return false;
    }
  }

  /// Called after OTP verification has issued an owner access/refresh pair.
  /// Do not unlock the app if secure persistence failed or tokens are missing.
  Future<void> markAuthenticated() async {
    try {
      final access = await _storage.accessToken;
      final refresh = await _storage.refreshToken;
      if (access == null || access.isEmpty || refresh == null || refresh.isEmpty) {
        await expireSession();
        throw StateError('A valid owner session could not be saved.');
      }
      _setStatus(AuthSessionStatus.authenticated);
      _scheduleRefresh(access);
    } catch (_) {
      await expireSession();
      rethrow;
    }
  }

  /// Refresh when the app returns from the background if its access token is
  /// close to expiry. The timer handles an app that remains open and idle.
  Future<void> validateOnResume() async {
    if (!isAuthenticated) return;
    // Revalidate on every foreground return so a server-side logout/revocation
    // is detected even while the access token itself has not expired yet.
    await refreshSession();
  }

  Future<void> expireSession() async {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    // Lock the UI before touching storage so a storage failure cannot leave
    // the dashboard visible.
    _setStatus(AuthSessionStatus.unauthenticated);
    try {
      await _storage.clear();
    } catch (_) {
      // The in-memory gate remains locked for this app process.
    }
  }

  Future<void> logout() async {
    // Lock the UI immediately; don't leave the dashboard usable while logout runs.
    _refreshTimer?.cancel();
    _setStatus(AuthSessionStatus.checking);
    try {
      final refreshToken = await _storage.refreshToken;
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await Dio(BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
          sendTimeout: const Duration(seconds: 8),
        )).post('/auth/owner/logout', data: {'refreshToken': refreshToken});
      }
    } catch (_) {
      // Local logout must still complete when the server cannot be reached.
    } finally {
      await expireSession();
    }
  }

  void _scheduleRefresh(String accessToken) {
    _refreshTimer?.cancel();
    final expiry = _tokenExpiry(accessToken);
    if (expiry == null) return; // 401 handling + app-resume validation remain as fallback.

    final delay = expiry.difference(DateTime.now()) - const Duration(seconds: 60);
    _refreshTimer = Timer(delay.isNegative ? Duration.zero : delay, () async {
      if (isAuthenticated) await refreshSession();
    });
  }

  DateTime? _tokenExpiry(String? token) {
    if (token == null || token.isEmpty) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (payload is! Map || payload['exp'] is! num) return null;
      return DateTime.fromMillisecondsSinceEpoch((payload['exp'] as num).toInt() * 1000);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic> body) {
    var current = body;
    while (current['accessToken'] == null && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

  void _setStatus(AuthSessionStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
