import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Token storage wrapper backed by Android Keystore / iOS Keychain.
class SecureTokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _accessKey = 'ev_access_token';
  static const _refreshKey = 'ev_refresh_token';

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);
  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _accessKey, value: accessToken),
      _storage.write(key: _refreshKey, value: refreshToken),
    ]);
  }

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _accessKey),
      _storage.delete(key: _refreshKey),
    ]);
  }
}

/// Configured Dio client with X-Request-Id, idempotent retry, and token refresh.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.tokenStore,
  }) : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            headers: const {'Accept': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.headers['X-Request-Id'] ??= _generateRequestId();
          final token = await tokenStore.readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (err, handler) async {
          // Single refresh attempt on 401 when refresh token exists
          final req = err.requestOptions;
          if (err.response?.statusCode == 401 &&
              req.extra['_retriedAuth'] != true &&
              !req.path.contains('/auth/')) {
            final refresh = await tokenStore.readRefreshToken();
            if (refresh != null && refresh.isNotEmpty) {
              try {
                final refreshRes = await dio.post<Map<String, dynamic>>(
                  '/auth/refresh',
                  data: {'refreshToken': refresh},
                );
                final data = refreshRes.data?['data'] as Map<String, dynamic>?;
                final newAccess = data?['accessToken'] as String?;
                final newRefresh = data?['refreshToken'] as String?;
                if (newAccess != null && newRefresh != null) {
                  await tokenStore.saveTokens(
                    accessToken: newAccess,
                    refreshToken: newRefresh,
                  );
                  req.extra['_retriedAuth'] = true;
                  req.headers['Authorization'] = 'Bearer $newAccess';
                  final retryRes = await dio.fetch<dynamic>(req);
                  return handler.resolve(retryRes);
                }
              } catch (_) {
                await tokenStore.clear();
              }
            }
          }
          // Retry once for transient network timeouts on safe idempotent GETs
          if (req.method.toUpperCase() == 'GET' &&
              req.extra['_retriedNet'] != true &&
              (err.type == DioExceptionType.connectionTimeout ||
                  err.type == DioExceptionType.receiveTimeout)) {
            req.extra['_retriedNet'] = true;
            try {
              final res = await dio.fetch<dynamic>(req);
              return handler.resolve(res);
            } catch (_) {
              return handler.next(err);
            }
          }
          handler.next(err);
        },
      ),
    );
  }

  final Dio dio;
  final SecureTokenStore tokenStore;

  static String _generateRequestId() {
    final rng = Random.secure();
    final bytes = List<int>.generate(12, (_) => rng.nextInt(256));
    return 'mob-${bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
  }
}

/// Runtime API base URL passed via --dart-define=API_BASE_URL=https://.../api/v1
final apiBaseUrlProvider = Provider<String>(
  (_) => const String.fromEnvironment('API_BASE_URL'),
);

/// Null when API_BASE_URL is unset so release builds report an unconfigured state
/// instead of silently serving sample fixtures.
final apiClientProvider = Provider<ApiClient?>((ref) {
  final raw = ref.watch(apiBaseUrlProvider).trim();
  if (raw.isEmpty) return null;
  final normalized = raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  return ApiClient(baseUrl: normalized, tokenStore: SecureTokenStore());
});
