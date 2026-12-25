import 'package:dio/dio.dart';

import '../../../core/api_client.dart';
import '../domain/auth_models.dart';

/// Release Auth repository wired to /api/v1/auth/otp/{request,verify} and /users/me.
/// Contains ZERO fake tokens or OTP bypass logic.
class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._client);

  final ApiClient? _client;

  @override
  bool get isSandbox => false;

  @override
  Future<OtpRequestResult> requestOtp(String phoneE164) async {
    final client = _client;
    if (client == null) return const OtpRequestResult(notConfigured: true);
    try {
      await client.dio.post<Map<String, dynamic>>(
        '/auth/otp/request',
        data: {'phone': phoneE164},
      );
      return const OtpRequestResult(sent: true);
    } on DioException catch (err) {
      if (_isOffline(err)) return const OtpRequestResult(isOffline: true);
      return OtpRequestResult(errorMessage: err.message);
    }
  }

  @override
  Future<OtpVerifyResult> verifyOtp(String phoneE164, String code) async {
    final client = _client;
    if (client == null) return const OtpVerifyResult(notConfigured: true);
    try {
      final res = await client.dio.post<Map<String, dynamic>>(
        '/auth/otp/verify',
        data: {'phone': phoneE164, 'code': code},
      );
      final data = res.data?['data'] as Map<String, dynamic>?;
      final access = data?['accessToken'] as String?;
      final refresh = data?['refreshToken'] as String?;
      final user = data?['user'] as Map<String, dynamic>?;
      if (access == null || refresh == null) {
        return const OtpVerifyResult(verified: false);
      }
      await client.tokenStore.saveTokens(
        accessToken: access,
        refreshToken: refresh,
      );
      return OtpVerifyResult(
        verified: true,
        userId: user?['id'] as String?,
      );
    } on DioException catch (err) {
      if (_isOffline(err)) return const OtpVerifyResult(isOffline: true);
      return OtpVerifyResult(errorMessage: err.message);
    }
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final client = _client;
    if (client == null) return;
    await client.dio.patch<void>('/users/me', data: {'fullName': name});
  }

  bool _isOffline(DioException err) =>
      err.type == DioExceptionType.connectionError ||
      err.type == DioExceptionType.connectionTimeout;
}
