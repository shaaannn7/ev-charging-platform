import 'package:dio/dio.dart';

import '../../../core/api_client.dart';
import '../domain/account_models.dart';

/// Release Account & Support repository wired to /support/tickets, /users/me/export,
/// /auth/account, and /auth/logout. Contains ZERO fake fixtures.
class ApiAccountRepository implements AccountRepository {
  const ApiAccountRepository(this._client);

  final ApiClient? _client;

  @override
  Future<SupportTicketsResult> fetchTickets() async {
    final client = _client;
    if (client == null) {
      return const SupportTicketsResult(tickets: [], notConfigured: true);
    }
    try {
      final res =
          await client.dio.get<Map<String, dynamic>>('/support/tickets');
      final raw = (res.data?['data'] as List<dynamic>?) ?? const [];
      final tickets = raw.map((e) {
        final t = e as Map<String, dynamic>;
        return SupportTicketItem(
          id: t['id'] as String? ?? '',
          subject: t['subject'] as String? ?? '',
          message: t['message'] as String? ?? '',
          statusLabel: t['status'] as String? ?? 'Open',
          createdAtLabel: t['created_at'] as String? ?? '',
        );
      }).toList();
      return SupportTicketsResult(tickets: tickets);
    } on DioException catch (err) {
      if (err.response?.statusCode == 401) {
        return const SupportTicketsResult(tickets: [], requiresSignIn: true);
      }
      if (_isOffline(err)) {
        return const SupportTicketsResult(tickets: [], isOffline: true);
      }
      rethrow;
    }
  }

  @override
  Future<AccountActionResult> createTicket({
    required String subject,
    required String message,
  }) async {
    final client = _client;
    if (client == null) return const AccountActionResult(notConfigured: true);
    try {
      await client.dio.post<void>(
        '/support/tickets',
        data: {'subject': subject.trim(), 'message': message.trim()},
      );
      return const AccountActionResult(ok: true);
    } on DioException catch (err) {
      return _mapError(err);
    }
  }

  @override
  Future<AccountActionResult> requestDataExport() async {
    final client = _client;
    if (client == null) return const AccountActionResult(notConfigured: true);
    try {
      await client.dio.get<void>('/users/me/export');
      return const AccountActionResult(ok: true);
    } on DioException catch (err) {
      return _mapError(err);
    }
  }

  @override
  Future<AccountActionResult> deleteAccount() async {
    final client = _client;
    if (client == null) return const AccountActionResult(notConfigured: true);
    try {
      await client.dio.delete<void>('/auth/account');
      await client.tokenStore.clear();
      return const AccountActionResult(ok: true);
    } on DioException catch (err) {
      return _mapError(err);
    }
  }

  @override
  Future<void> logout() async {
    final client = _client;
    if (client == null) return;
    try {
      await client.dio.post<void>('/auth/logout');
    } finally {
      await client.tokenStore.clear();
    }
  }

  AccountActionResult _mapError(DioException err) {
    if (err.response?.statusCode == 401) {
      return const AccountActionResult(requiresSignIn: true);
    }
    if (_isOffline(err)) return const AccountActionResult(isOffline: true);
    return AccountActionResult(errorMessage: err.message);
  }

  bool _isOffline(DioException err) =>
      err.type == DioExceptionType.connectionError ||
      err.type == DioExceptionType.connectionTimeout;
}
