import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/widgets/state_views.dart';
import '../auth_state.dart';
import '../data/api_auth_repository.dart';
import '../domain/auth_models.dart';

/// Overridden ONLY by lib/main_dev.dart with DevAuthRepository.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(ref.watch(apiClientProvider)),
);

@immutable
class AuthFlowState {
  const AuthFlowState({
    this.phoneE164 = '',
    this.dataState = ScreenDataState.success,
    this.isSandbox = false,
    this.notConfigured = false,
    this.errorText,
  });

  final String phoneE164;
  final ScreenDataState dataState;
  final bool isSandbox;
  final bool notConfigured;
  final String? errorText;
}

class AuthController extends Notifier<AuthFlowState> {
  @override
  AuthFlowState build() {
    final isSandbox = ref.watch(authRepositoryProvider).isSandbox;
    return AuthFlowState(isSandbox: isSandbox);
  }

  Future<bool> requestOtp(String rawDigits) async {
    final digits = rawDigits.replaceAll(RegExp(r'\D'), '');
    final phoneE164 = '+91$digits';
    final repo = ref.read(authRepositoryProvider);
    state = AuthFlowState(
      phoneE164: phoneE164,
      dataState: ScreenDataState.loading,
      isSandbox: repo.isSandbox,
    );
    final res = await repo.requestOtp(phoneE164);
    if (res.notConfigured) {
      state = AuthFlowState(
        phoneE164: phoneE164,
        dataState: ScreenDataState.error,
        isSandbox: repo.isSandbox,
        notConfigured: true,
      );
      return false;
    }
    if (res.isOffline) {
      state = AuthFlowState(
        phoneE164: phoneE164,
        dataState: ScreenDataState.offline,
        isSandbox: repo.isSandbox,
      );
      return false;
    }
    if (!res.sent) {
      state = AuthFlowState(
        phoneE164: phoneE164,
        dataState: ScreenDataState.error,
        isSandbox: repo.isSandbox,
        errorText: res.errorMessage,
      );
      return false;
    }
    state = AuthFlowState(
      phoneE164: phoneE164,
      dataState: ScreenDataState.success,
      isSandbox: res.isSandbox || repo.isSandbox,
    );
    return true;
  }

  Future<bool> verifyOtp(String rawCode) async {
    final repo = ref.read(authRepositoryProvider);
    final phone = state.phoneE164;
    state = AuthFlowState(
      phoneE164: phone,
      dataState: ScreenDataState.loading,
      isSandbox: repo.isSandbox,
    );
    final res = await repo.verifyOtp(phone, rawCode.trim());
    if (res.notConfigured) {
      state = AuthFlowState(
        phoneE164: phone,
        dataState: ScreenDataState.error,
        isSandbox: repo.isSandbox,
        notConfigured: true,
      );
      return false;
    }
    if (res.isOffline) {
      state = AuthFlowState(
        phoneE164: phone,
        dataState: ScreenDataState.offline,
        isSandbox: repo.isSandbox,
      );
      return false;
    }
    if (!res.verified || res.userId == null) {
      state = AuthFlowState(
        phoneE164: phone,
        dataState: ScreenDataState.error,
        isSandbox: repo.isSandbox,
        errorText: res.errorMessage,
      );
      return false;
    }
    ref
        .read(sessionProvider.notifier)
        .setAuthenticated(userId: res.userId!, phoneE164: phone);
    state = AuthFlowState(
      phoneE164: phone,
      dataState: ScreenDataState.success,
      isSandbox: res.isSandbox || repo.isSandbox,
    );
    return true;
  }

  Future<void> saveDisplayName(String name) async {
    ref.read(sessionProvider.notifier).setDisplayName(name);
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    try {
      await ref.read(authRepositoryProvider).updateDisplayName(trimmed);
    } catch (_) {
      // Keep local session name even if remote sync fails offline.
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthFlowState>(AuthController.new);
