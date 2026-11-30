import 'package:flutter/material.dart';

import '../models/email_import_model.dart';
import '../services/email_import_service.dart';
import '../utils/email_import_helpers.dart';
import '../widgets/email_forwarding_card.dart';
import '../widgets/email_import_card.dart';
import 'email_import_edit_screen.dart';

class EmailReviewScreen extends StatefulWidget {
  final String token;

  const EmailReviewScreen({
    super.key,
    required this.token,
  });

  @override
  State<EmailReviewScreen> createState() => _EmailReviewScreenState();
}

class _EmailReviewScreenState extends State<EmailReviewScreen> {
  late EmailImportService service;

  String? forwardingAddress;
  String? forwardingError;

  bool forwardingLoading = true;
  bool loading = true;
  bool busy = false;

  List<EmailImportRecord> imports = [];
  List<ApplicationLookup> applications = [];

  String search = '';
  String? error;

  int approvedCount = 0;
  int dismissedCount = 0;

  @override
  void initState() {
    super.initState();
    service = EmailImportService(token: widget.token);
    refresh();
  }

  Map<String, ApplicationLookup> get appById {
    return {
      for (final app in applications) app.id: app,
    };
  }

  List<EmailImportRecord> get filteredImports {
    final query = search.toLowerCase().trim();

    if (query.isEmpty) return imports;

    return imports.where((record) {
      return (record.parsed?.company ?? '').toLowerCase().contains(query) ||
          (record.parsed?.role ?? '').toLowerCase().contains(query) ||
          (record.parsed?.status ?? '').toLowerCase().contains(query) ||
          record.subject.toLowerCase().contains(query) ||
          record.from.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> refresh() async {
    setState(() {
      loading = true;
      error = null;
    });

    await Future.wait([
      refreshAddress(),
      refreshData(),
    ]);

    if (mounted) setState(() => loading = false);
  }

  Future<void> refreshAddress() async {
    if (mounted) {
      setState(() => forwardingLoading = true);
    }

    try {
      final address = await service.getForwardingAddress();

      if (!mounted) return;

      setState(() {
        forwardingAddress = address;
        forwardingError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        forwardingError = e.toString();
      });
    } finally {
      if (mounted) setState(() => forwardingLoading = false);
    }
  }

  Future<void> refreshData() async {
    try {
      final results = await Future.wait([
        service.getImports(),
        service.getApplications(),
      ]);

      if (!mounted) return;

      setState(() {
        imports = results[0] as List<EmailImportRecord>;
        applications = results[1] as List<ApplicationLookup>;
        error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => error = e.toString());
    }
  }

  Future<void> openReview(EmailImportRecord record) async {
    // Fetch the latest version of the email before reviewing it.
    EmailImportRecord latest = record;

    try {
      latest = await service.getImportDetails(record.id);
    } catch (_) {
      // Use the queue record if the detail request fails.
    }

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmailImportEditScreen(
          record: latest,
          appById: appById,
          service: service,
          onFinished: () {},
        ),
      ),
    );

    await refreshData();
  }

  Future<void> approve(EmailImportRecord record) async {
    if (needsReviewBeforeApprove(record)) {
      await openReview(record);
      return;
    }

    final action = record.match?.action;

    Map<String, dynamic> payload = {};

    if (action == 'create') {
      payload = {'action': 'create'};
    } else if (action == 'update' || action == 'none') {
      final id = record.match?.applicationId;

      if (id != null && id.isNotEmpty) {
        payload = {'applicationId': id};
      }
    }

    setState(() => busy = true);

    try {
      await service.approveImport(
        record.id,
        payload: payload,
      );

      if (!mounted) return;

      setState(() => approvedCount++);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email approved!')),
      );

      await refreshData();
    } catch (e) {
      if (!mounted) return;

      if (e is EmailApiException &&
          (e.statusCode == 409 || e.statusCode == 422)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This email requires additional review.'),
          ),
        );

        await openReview(record);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> dismiss(EmailImportRecord record) async {
    setState(() => busy = true);

    try {
      await service.dismissImport(record.id);

      if (!mounted) return;

      setState(() => dismissedCount++);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dismissed')),
      );

      await refreshData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredImports;

    return Scaffold(
      appBar: null,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  EmailForwardingCard(
                    address: forwardingAddress,
                    loading: forwardingLoading,
                    error: forwardingError,
                    onRetry: refreshAddress,
                  ),
                  if (approvedCount > 0 || dismissedCount > 0)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Session: $approvedCount approved · '
                          '$dismissedCount dismissed',
                        ),
                      ),
                    ),
                  Text(
                    '${imports.length} pending email${imports.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search emails...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() => search = value);
                    },
                  ),
                  const SizedBox(height: 20),
                  if (error != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(error!),
                            TextButton(
                              onPressed: refresh,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 60),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.mark_email_read,
                              size: 70,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              imports.isEmpty
                                  ? 'All caught up!'
                                  : 'No matching emails found.',
                              style: const TextStyle(fontSize: 18),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 620,
                      child: _SwipeDeck(
                        records: filtered,
                        appById: appById,
                        busy: busy,
                        onApprove: approve,
                        onDismiss: dismiss,
                        onEdit: openReview,
                      ),
                    ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const Text(
                    'Pending Queue',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ...filtered.map(
                    (record) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            getCompanyInitials(record.parsed?.company),
                          ),
                        ),
                        title: Text(
                          record.parsed?.company ?? record.subject,
                        ),
                        subtitle: Text(
                          record.parsed?.role ?? record.from,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: busy
                              ? null
                              : () => openReview(record),
                        ),
                        onTap: busy ? null : () => openReview(record),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _SwipeDeck extends StatefulWidget {
  final List<EmailImportRecord> records;
  final Map<String, ApplicationLookup> appById;
  final bool busy;
  final Future<void> Function(EmailImportRecord) onApprove;
  final Future<void> Function(EmailImportRecord) onDismiss;
  final Future<void> Function(EmailImportRecord) onEdit;

  const _SwipeDeck({
    required this.records,
    required this.appById,
    required this.busy,
    required this.onApprove,
    required this.onDismiss,
    required this.onEdit,
  });

  @override
  State<_SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<_SwipeDeck> {
  int index = 0;
  double dragX = 0;

  @override
  void didUpdateWidget(covariant _SwipeDeck oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.records.length < oldWidget.records.length) {
      index = 0;
    }

    if (index >= widget.records.length) {
      index = 0;
    }
  }

  void next() {
    setState(() {
      index++;
      dragX = 0;
    });
  }

  Future<void> swipeRight() async {
    if (index >= widget.records.length || widget.busy) return;

    final record = widget.records[index];

    if (needsReviewBeforeApprove(record)) {
      await widget.onEdit(record);
    } else {
      await widget.onApprove(record);
    }

    if (mounted && index < widget.records.length) {
      next();
    }
  }

  Future<void> swipeLeft() async {
    if (index >= widget.records.length || widget.busy) return;

    final record = widget.records[index];

    await widget.onEdit(record);

    if (mounted && index < widget.records.length) {
      next();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (index >= widget.records.length) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 75),
            SizedBox(height: 12),
            Text(
              'All caught up!',
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
      );
    }

    final record = widget.records[index];

    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onHorizontalDragUpdate: widget.busy
                ? null
                : (details) {
                    setState(() {
                      dragX += details.delta.dx;
                    });
                  },
            onHorizontalDragEnd: widget.busy
                ? null
                : (_) {
                    if (dragX > 95) {
                      swipeRight();
                    } else if (dragX < -95) {
                      swipeLeft();
                    } else {
                      setState(() => dragX = 0);
                    }
                  },
            child: Transform.translate(
              offset: Offset(dragX, 0),
              child: Transform.rotate(
                angle: dragX / 1200,
                child: EmailImportCard(
                  record: record,
                  appById: widget.appById,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            OutlinedButton.icon(
              onPressed: widget.busy ? null : swipeLeft,
              icon: const Icon(Icons.edit),
              label: const Text('Review'),
            ),
            FilledButton.icon(
              onPressed: widget.busy ? null : swipeRight,
              icon: const Icon(Icons.check),
              label: const Text('Accept'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('${index + 1} of ${widget.records.length}'),
      ],
    );
  }
}