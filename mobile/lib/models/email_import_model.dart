const applicationStatuses = [
  'Applied',
  'Interviewing',
  'Offer',
  'Rejected',
  'Withdrawn',
];

class ParsedEmail {
  final String? event;
  final String? status;
  final String? company;
  final String? role;
  final String? referenceNumber;
  final String? dateApplied;
  final bool requiresReview;

  ParsedEmail({
    this.event,
    this.status,
    this.company,
    this.role,
    this.referenceNumber,
    this.dateApplied,
    this.requiresReview = false,
  });

  factory ParsedEmail.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ParsedEmail();

    return ParsedEmail(
      event: json['event']?.toString(),
      status: json['status']?.toString(),
      company: json['company']?.toString(),
      role: json['role']?.toString(),
      referenceNumber: json['referenceNumber']?.toString(),
      dateApplied: json['dateApplied']?.toString(),
      requiresReview: json['requiresReview'] == true,
    );
  }
}

class ApplicationMatch {
  final String? action;
  final String? reason;
  final String? applicationId;
  final List<String> candidateIds;
  final String? currentStatus;
  final String? proposedStatus;

  ApplicationMatch({
    this.action,
    this.reason,
    this.applicationId,
    this.candidateIds = const [],
    this.currentStatus,
    this.proposedStatus,
  });

  factory ApplicationMatch.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ApplicationMatch();

    return ApplicationMatch(
      action: json['action']?.toString(),
      reason: json['reason']?.toString(),
      applicationId: json['applicationId']?.toString(),
      candidateIds: (json['candidateIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      currentStatus: json['currentStatus']?.toString(),
      proposedStatus: json['proposedStatus']?.toString(),
    );
  }
}

class EmailImportRecord {
  final String id;
  final String from;
  final String subject;
  final String? bodyText;
  final bool bodyTruncated;
  final ParsedEmail? parsed;
  final ApplicationMatch? match;
  final String? applicationId;
  final String status;
  final String? createdAt;

  EmailImportRecord({
    required this.id,
    required this.from,
    required this.subject,
    this.bodyText,
    this.bodyTruncated = false,
    this.parsed,
    this.match,
    this.applicationId,
    required this.status,
    this.createdAt,
  });

  factory EmailImportRecord.fromJson(Map<String, dynamic> json) {
    return EmailImportRecord(
      id: json['_id']?.toString() ?? '',
      from: json['From']?.toString() ?? '',
      subject: json['Subject']?.toString() ?? '(No subject)',
      bodyText: json['BodyText']?.toString(),
      bodyTruncated: json['BodyTruncated'] == true,
      parsed: json['Parsed'] == null
          ? null
          : ParsedEmail.fromJson(
              Map<String, dynamic>.from(json['Parsed']),
            ),
      match: json['Match'] == null
          ? null
          : ApplicationMatch.fromJson(
              Map<String, dynamic>.from(json['Match']),
            ),
      applicationId: json['ApplicationId']?.toString(),
      status: json['Status']?.toString() ?? 'pending',
      createdAt: json['CreatedAt']?.toString(),
    );
  }
}

class ApplicationLookup {
  final String id;
  final String company;
  final String role;
  final String status;
  final String dateApplied;

  ApplicationLookup({
    required this.id,
    required this.company,
    required this.role,
    required this.status,
    required this.dateApplied,
  });

  factory ApplicationLookup.fromJson(Map<String, dynamic> json) {
    return ApplicationLookup(
      id: json['_id']?.toString() ?? '',
      company: json['Company']?.toString() ?? '',
      role: json['Role']?.toString() ?? '',
      status: json['Status']?.toString() ?? 'Applied',
      dateApplied: json['DateApplied']?.toString() ?? '',
    );
  }
}