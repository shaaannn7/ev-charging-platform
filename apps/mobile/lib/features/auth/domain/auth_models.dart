import 'package:flutter/foundation.dart';

@immutable
class OtpRequestResult {
  const OtpRequestResult({
    this.sent = false,
    this.isSandbox = false,
    this.isOffline = false,
    this.notConfigured = false,
    this.errorMessage,
  });

  final bool sent;
  final bool isSandbox;
  final bool isOffline;
  final bool notConfigured;
  final String? errorMessage;
}

@immutable
class OtpVerifyResult {
  const OtpVerifyResult({
    this.verified = false,
    this.userId,
    this.isSandbox = false,
    this.isOffline = false,
    this.notConfigured = false,
    this.errorMessage,
  });

  final bool verified;
  final String? userId;
  final bool isSandbox;
  final bool isOffline;
  final bool notConfigured;
  final String? errorMessage;
}

/// Repository contract — Auth screens call this interface ONLY.
/// Release builds never contain a sandbox bypass.
abstract class AuthRepository {
  bool get isSandbox;
  Future<OtpRequestResult> requestOtp(String phoneE164);
  Future<OtpVerifyResult> verifyOtp(String phoneE164, String code);
  Future<void> updateDisplayName(String name);
}
