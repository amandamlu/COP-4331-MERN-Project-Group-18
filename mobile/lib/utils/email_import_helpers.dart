import '../models/email_import_model.dart';

bool isValidApplicationStatus(String? status) {
  return status != null && applicationStatuses.contains(status);
}

String getCompanyInitials(String? name) {
  final cleaned = (name ?? '').trim();

  if (cleaned.isEmpty) return '??';

  final words = cleaned.split(RegExp(r'\s+'));

  if (words.length >= 2) {
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  return cleaned.substring(
    0,
    cleaned.length >= 2 ? 2 : 1,
  ).toUpperCase();
}

String formatEmailDate(String? iso) {
  if (iso == null || iso.isEmpty) return 'Unknown date';

  try {
    final date = DateTime.parse(iso).toLocal();

    return '${_month(date.month)} ${date.day}, ${date.year} '
        '${date.hour % 12 == 0 ? 12 : date.hour % 12}:'
        '${date.minute.toString().padLeft(2, '0')} '
        '${date.hour >= 12 ? 'PM' : 'AM'}';
  } catch (_) {
    return iso;
  }
}

String formatApplicationDate(String? rawDate) {
  final trimmed = (rawDate ?? '').trim();

  if (trimmed.isEmpty) return '—';

  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$')
      .firstMatch(trimmed);

  if (match == null) return trimmed;

  try {
    final date = DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );

    return '${_month(date.month)} ${date.day}, ${date.year}';
  } catch (_) {
    return trimmed;
  }
}

String _month(int month) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  return months[month - 1];
}

bool needsReviewBeforeApprove(EmailImportRecord record) {
  final parsed = record.parsed;

  if (parsed == null) return true;
  if (parsed.requiresReview) return true;
  if ((parsed.company ?? '').trim().isEmpty) return true;
  if ((parsed.role ?? '').trim().isEmpty) return true;
  if (!isValidApplicationStatus(parsed.status)) return true;
  if (record.match?.action == 'review') return true;

  return false;
}

String describeMatchReason(String? reason) {
  switch (reason) {
    case 'company_only_match':
      return 'Found existing application(s) at this company. '
          'Choose one to update or create a new application.';

    case 'multiple_matches':
      return 'Multiple matching applications were found. '
          'Choose which application to update.';

    case 'reference_conflict':
      return 'Reference number conflicts with an existing application. '
          'Review details or pick the right match.';

    case 'status_change_requires_review':
      return 'The existing application is already at a later or final status. '
          'Review the status or dismiss this email.';

    case 'missing_company_or_reference':
      return 'Company name could not be extracted from the email. '
          'Please fill in the missing details.';

    case 'uncertain_email_details':
      return 'Some extracted fields need verification before '
          'this import can be approved.';

    default:
      return 'Please review and confirm the extracted details before approving.';
  }
}

class MatchSummary {
  final String badgeLabel;
  final String description;
  final bool requiresAction;

  MatchSummary({
    required this.badgeLabel,
    required this.description,
    required this.requiresAction,
  });
}

MatchSummary describeMatchAction(
  EmailImportRecord record,
  Map<String, ApplicationLookup> appById,
) {
  final parsed = record.parsed;
  final match = record.match;

  if (parsed == null ||
      parsed.requiresReview ||
      (parsed.company ?? '').isEmpty ||
      (parsed.role ?? '').isEmpty ||
      !isValidApplicationStatus(parsed.status)) {
    return MatchSummary(
      badgeLabel: 'Needs Review',
      description: describeMatchReason(
        match?.reason ?? 'uncertain_email_details',
      ),
      requiresAction: true,
    );
  }

  final matchedApp = match?.applicationId == null
      ? null
      : appById[match!.applicationId!];

  final appLabel = matchedApp != null
      ? '${matchedApp.company} — ${matchedApp.role}'
      : 'existing application';

  switch (match?.action) {
    case 'create':
      return MatchSummary(
        badgeLabel: 'Create New Application',
        description: 'Will create a new "${parsed.status}" application '
            'for ${parsed.company} (${parsed.role}).',
        requiresAction: false,
      );

    case 'update':
      return MatchSummary(
        badgeLabel: 'Update Existing Application',
        description: 'Will update $appLabel from '
            '${match?.currentStatus ?? 'current status'} to '
            '${match?.proposedStatus ?? parsed.status}.',
        requiresAction: false,
      );

    case 'none':
      return MatchSummary(
        badgeLabel: 'No Status Change',
        description: '$appLabel is already marked '
            '"${match?.currentStatus ?? parsed.status}". '
            'Approving records this email without changing the status.',
        requiresAction: false,
      );

    default:
      return MatchSummary(
        badgeLabel: 'Needs Review',
        description: describeMatchReason(match?.reason),
        requiresAction: true,
      );
  }
}