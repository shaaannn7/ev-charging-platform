import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/widgets/state_views.dart';
import '../data/api_account_repository.dart';
import '../domain/account_models.dart';

/// Overridden ONLY by lib/main_dev.dart with DevAccountRepository.
final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => ApiAccountRepository(ref.watch(apiClientProvider)),
);

@immutable
class SupportViewState {
  const SupportViewState({
    this.dataState = ScreenDataState.loading,
    this.tickets = const [],
    this.isSampleData = false,
    this.requiresSignIn = false,
    this.notConfigured = false,
  });

  final ScreenDataState dataState;
  final List<SupportTicketItem> tickets;
  final bool isSampleData;
  final bool requiresSignIn;
  final bool notConfigured;
}

class SupportController extends Notifier<SupportViewState> {
  bool _disposed = false;

  @override
  SupportViewState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(load);
    return const SupportViewState();
  }

  Future<void> load({bool retrying = false}) async {
    if (_disposed) return;
    state = SupportViewState(
      dataState: retrying ? ScreenDataState.retrying : ScreenDataState.skeleton,
      tickets: state.tickets,
      isSampleData: state.isSampleData,
    );
    try {
      final res = await ref.read(accountRepositoryProvider).fetchTickets();
      if (_disposed) return;
      if (res.notConfigured) {
        state = const SupportViewState(
          dataState: ScreenDataState.error,
          notConfigured: true,
        );
      } else if (res.isOffline) {
        state = SupportViewState(
          dataState: ScreenDataState.offline,
          tickets: res.tickets,
          isSampleData: res.isSampleData,
        );
      } else if (res.requiresSignIn) {
        state = SupportViewState(
          dataState: ScreenDataState.partial,
          tickets: res.tickets,
          requiresSignIn: true,
        );
      } else if (res.tickets.isEmpty) {
        state = SupportViewState(
          dataState: ScreenDataState.empty,
          tickets: const [],
          isSampleData: res.isSampleData,
        );
      } else {
        state = SupportViewState(
          dataState: ScreenDataState.success,
          tickets: res.tickets,
          isSampleData: res.isSampleData,
        );
      }
    } catch (_) {
      if (_disposed) return;
      state = const SupportViewState(dataState: ScreenDataState.error);
    }
  }

  Future<AccountActionResult> submitTicket({
    required String subject,
    required String message,
  }) async {
    final res = await ref
        .read(accountRepositoryProvider)
        .createTicket(subject: subject, message: message);
    if (res.ok) await load();
    return res;
  }
}

final supportControllerProvider =
    NotifierProvider<SupportController, SupportViewState>(
  SupportController.new,
);
