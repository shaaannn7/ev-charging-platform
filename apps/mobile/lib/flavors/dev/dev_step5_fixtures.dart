import '../../features/account/domain/account_models.dart';
import '../../features/reports/domain/report_models.dart';

/// DEV-FLAVOR ONLY fake Reports, Photo Picker & Account repositories for Step 5.
/// Fictional names ONLY, tagged DEV_SEED_UNVERIFIED. Never imported in release.

class DevPhotoEvidencePicker implements PhotoEvidencePicker {
  const DevPhotoEvidencePicker();

  @override
  bool get isPlaceholder => false;

  @override
  Future<PhotoEvidenceAttachment?> pickPhoto() async {
    return const PhotoEvidenceAttachment(
      fileName: 'dev_sample_charger_photo.jpg (DEV_SEED_UNVERIFIED)',
      sizeBytes: 128000,
      isPlaceholder: true,
    );
  }
}

class DevReportsRepository implements ReportsRepository {
  DevReportsRepository()
      : _items = [
          const ReportHistoryItem(
            id: 'dev-rep-1',
            stationId: 'dev-sample-2',
            stationName: 'Banyan Square EV Point',
            category: ReportCategory.wrongPrice,
            note: 'Tariff board showed a different energy rate (DEV_SEED_UNVERIFIED).',
            submittedAtLabel: '2 days ago',
            statusLabel: 'Pending review',
            hasPhotoEvidence: true,
          ),
        ];

  final List<ReportHistoryItem> _items;
  int _seq = 2;

  @override
  Future<ReportSubmissionResult> submitReport({
    required String stationId,
    required ReportCategory category,
    String? note,
    PhotoEvidenceAttachment? evidence,
  }) async {
    final id = 'dev-rep-${_seq++}';
    _items.insert(
      0,
      ReportHistoryItem(
        id: id,
        stationId: stationId,
        stationName: 'Sample Station ($stationId)',
        category: category,
        note: note?.trim().isEmpty == true ? null : note?.trim(),
        submittedAtLabel: 'Just now',
        statusLabel: 'Pending review',
        hasPhotoEvidence: evidence != null,
      ),
    );
    return ReportSubmissionResult(reportId: id, isSampleData: true);
  }

  @override
  Future<ReportsHistoryResult> fetchMyReports() async {
    return ReportsHistoryResult(items: List.unmodifiable(_items), isSampleData: true);
  }
}

class DevAccountRepository implements AccountRepository {
  DevAccountRepository()
      : _tickets = [
          const SupportTicketItem(
            id: 'dev-tkt-1',
            subject: 'Sample ticket: connector label mismatch',
            message: 'Example preview entry (DEV_SEED_UNVERIFIED).',
            statusLabel: 'Open',
            createdAtLabel: '1 day ago',
          ),
        ];

  final List<SupportTicketItem> _tickets;
  int _seq = 2;

  @override
  Future<SupportTicketsResult> fetchTickets() async {
    return SupportTicketsResult(
      tickets: List.unmodifiable(_tickets),
      isSampleData: true,
    );
  }

  @override
  Future<AccountActionResult> createTicket({
    required String subject,
    required String message,
  }) async {
    _tickets.insert(
      0,
      SupportTicketItem(
        id: 'dev-tkt-${_seq++}',
        subject: subject.trim(),
        message: message.trim(),
        statusLabel: 'Open',
        createdAtLabel: 'Just now',
      ),
    );
    return const AccountActionResult(ok: true);
  }

  @override
  Future<AccountActionResult> requestDataExport() async =>
      const AccountActionResult(ok: true);

  @override
  Future<AccountActionResult> deleteAccount() async =>
      const AccountActionResult(ok: true);

  @override
  Future<void> logout() async {}
}
