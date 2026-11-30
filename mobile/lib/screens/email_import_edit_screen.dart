import 'package:flutter/material.dart';

import '../models/email_import_model.dart';
import '../services/email_import_service.dart';
import '../utils/email_import_helpers.dart';

class EmailImportEditScreen extends StatefulWidget {
  final EmailImportRecord record;
  final Map<String, ApplicationLookup> appById;
  final EmailImportService service;
  final VoidCallback onFinished;

  const EmailImportEditScreen({
    super.key,
    required this.record,
    required this.appById,
    required this.service,
    required this.onFinished,
  });

  @override
  State<EmailImportEditScreen> createState() =>
      _EmailImportEditScreenState();
}

class _EmailImportEditScreenState extends State<EmailImportEditScreen> {
  late TextEditingController companyController;
  late TextEditingController roleController;
  late TextEditingController referenceController;
  late TextEditingController dateController;

  String? status;
  String? selectedApplicationId;
  bool createNew = false;
  bool saving = false;
  bool showEmailBody = false;

  @override
  void initState() {
    super.initState();

    final parsed = widget.record.parsed;

    companyController = TextEditingController(
      text: parsed?.company ?? '',
    );

    roleController = TextEditingController(
      text: parsed?.role ?? '',
    );

    referenceController = TextEditingController(
      text: parsed?.referenceNumber ?? '',
    );

    dateController = TextEditingController(
      text: parsed?.dateApplied ?? '',
    );

    status = isValidApplicationStatus(parsed?.status)
        ? parsed!.status
        : 'Applied';

    selectedApplicationId = widget.record.match?.applicationId;

    createNew = widget.record.match?.action == 'create';
  }

  @override
  void dispose() {
    companyController.dispose();
    roleController.dispose();
    referenceController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Map<String, dynamic> get editPayload => {
        'company': companyController.text.trim(),
        'role': roleController.text.trim(),
        'status': status,
        'referenceNumber': referenceController.text.trim().isEmpty
            ? null
            : referenceController.text.trim(),
        'dateApplied': dateController.text.trim().isEmpty
            ? null
            : dateController.text.trim(),
      };

  bool get validDate {
    final value = dateController.text.trim();

    if (value.isEmpty) return true;

    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      return false;
    }

    try {
      final date = DateTime.parse(value);
      return date.year.toString().padLeft(4, '0') == value.substring(0, 4);
    } catch (_) {
      return false;
    }
  }

  Future<void> save({required bool approve}) async {
    if (companyController.text.trim().isEmpty ||
        roleController.text.trim().isEmpty) {
      showMessage('Company and role are required.');
      return;
    }

    if (!validDate) {
      showMessage('Date must be in YYYY-MM-DD format.');
      return;
    }

    setState(() => saving = true);

    try {
      await widget.service.editImport(
        widget.record.id,
        editPayload,
      );

      if (approve) {
        Map<String, dynamic> approvePayload;

        if (createNew) {
          approvePayload = {'action': 'create'};
        } else if (selectedApplicationId != null) {
          approvePayload = {
            'applicationId': selectedApplicationId,
          };
        } else {
          approvePayload = {};
        }

        await widget.service.approveImport(
          widget.record.id,
          payload: approvePayload,
        );
      }

      if (!mounted) return;

      showMessage(approve ? 'Email approved!' : 'Changes saved!');

      widget.onFinished();
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showMessage(e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.record.match;
    final candidateIds = match?.candidateIds ?? [];

    final candidates = candidateIds
        .map((id) => widget.appById[id])
        .whereType<ApplicationLookup>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Email'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.record.subject,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('From: ${widget.record.from}'),
                    Text(
                      'Received: ${formatEmailDate(widget.record.createdAt)}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: companyController,
              decoration: const InputDecoration(
                labelText: 'Company',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: roleController,
              decoration: const InputDecoration(
                labelText: 'Role',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: status,
              decoration: const InputDecoration(
                labelText: 'Application Status',
                border: OutlineInputBorder(),
              ),
              items: applicationStatuses
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(s),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => status = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dateController,
              decoration: const InputDecoration(
                labelText: 'Date Applied',
                hintText: 'YYYY-MM-DD',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: referenceController,
              decoration: const InputDecoration(
                labelText: 'Reference Number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            if (match != null) ...[
              Text(
                describeMatchReason(match.reason),
                style: const TextStyle(
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (candidates.isNotEmpty) ...[
              const Text(
                'Matching Applications',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              RadioListTile<bool>(
                value: true,
                groupValue: createNew,
                title: const Text('Create a new application'),
                onChanged: (v) {
                  setState(() {
                    createNew = v ?? true;
                    selectedApplicationId = null;
                  });
                },
              ),
              ...candidates.map(
                (app) => RadioListTile<bool>(
                  value: false,
                  groupValue: createNew,
                  title: Text('${app.company} — ${app.role}'),
                  subtitle: Text('Current status: ${app.status}'),
                  onChanged: (v) {
                    setState(() {
                      createNew = false;
                      selectedApplicationId = app.id;
                    });
                  },
                ),
              ),
            ] else if (match?.action == 'review' ||
                match?.action == 'update' ||
                match?.action == 'none') ...[
              SwitchListTile(
                value: createNew,
                title: const Text('Create a new application instead'),
                onChanged: (value) {
                  setState(() {
                    createNew = value;
                    selectedApplicationId = null;
                  });
                },
              ),
              if (!createNew && match?.applicationId != null)
                Card(
                  child: ListTile(
                    title: Text(
                      widget.appById[match!.applicationId]?.company ??
                          'Matched application',
                    ),
                    subtitle: Text(
                      widget.appById[match.applicationId]?.role ?? '',
                    ),
                    trailing: const Icon(Icons.check_circle),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            ExpansionTile(
              title: const Text('Original Email'),
              initiallyExpanded: showEmailBody,
              onExpansionChanged: (v) {
                setState(() => showEmailBody = v);
              },
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(
                    widget.record.bodyText ?? 'No email body available.',
                  ),
                ),
                if (widget.record.bodyTruncated)
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Original email body was truncated.'),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: saving ? null : () => save(approve: true),
              child: saving
                  ? const CircularProgressIndicator()
                  : const Text('Save & Approve'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: saving ? null : () => save(approve: false),
              child: const Text('Save Changes'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}