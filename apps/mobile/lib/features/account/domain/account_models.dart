import 'package:flutter/foundation.dart';

@immutable
class SupportTicketItem {
  const SupportTicketItem({
    required this.id,
    required this.subject,
    required this.message,
    required this.statusLabel,
    required this.createdAtLabel,
  });

  final String id;
  final String subject;
  final String message;
  final String statusLabel;
  final String createdAtLabel;
}

@immutable
class SupportTicketsResult {
  const SupportTicketsResult({
    required this.tickets,
    this.isSampleData = false,
    this.isOffline = false,
    this.notConfigured = false,
    this.requiresSignIn = false,
  });

  final List<SupportTicketItem> tickets;
  final bool isSampleData;
  final bool isOffline;
  final bool notConfigured;
  final bool requiresSignIn;
}

@immutable
class AccountActionResult {
  const AccountActionResult({
    this.ok = false,
    this.isOffline = false,
    this.notConfigured = false,
    this.requiresSignIn = false,
    this.errorMessage,
  });

  final bool ok;
  final bool isOffline;
  final bool notConfigured;
  final bool requiresSignIn;
  final String? errorMessage;
}

/// Repository contract — Account, privacy export, support & deletion read here.
abstract class AccountRepository {
  Future<SupportTicketsResult> fetchTickets();
  Future<AccountActionResult> createTicket({
    required String subject,
    required String message,
  });
  Future<AccountActionResult> requestDataExport();
  Future<AccountActionResult> deleteAccount();
  Future<void> logout();
}
