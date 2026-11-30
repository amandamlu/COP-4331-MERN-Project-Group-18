
import 'package:flutter/material.dart';

import '../models/email_import_model.dart';
import '../utils/email_import_helpers.dart';

class EmailImportCard extends StatelessWidget {
  final EmailImportRecord record;
  final Map<String, ApplicationLookup> appById;

  const EmailImportCard({
    super.key,
    required this.record,
    required this.appById,
  });

  @override
  Widget build(BuildContext context) {
    final parsed = record.parsed;
    final summary = describeMatchAction(record, appById);

    return Card(
      elevation: 5,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.indigo.shade100,
                  child: Text(
                    getCompanyInitials(parsed?.company),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  parsed?.company ?? 'Unknown Company',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  parsed?.role ?? 'Unknown Role',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Chip(
                  label: Text(parsed?.status ?? 'Unknown Status'),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: summary.requiresAction
                      ? Colors.orange.shade50
                      : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.badgeLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(summary.description),
                  ],
                ),
              ),
              const Divider(height: 30),
              _detail('Subject', record.subject),
              _detail('From', record.from),
              _detail('Received', formatEmailDate(record.createdAt)),
              _detail(
                'Date Applied',
                formatApplicationDate(parsed?.dateApplied),
              ),
              if (parsed?.referenceNumber?.isNotEmpty == true)
                _detail('Reference', parsed!.referenceNumber!),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Swipe left to review  •  Swipe right to accept',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
