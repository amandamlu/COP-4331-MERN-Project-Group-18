
import 'package:flutter/material.dart';
import '../models/application_model.dart';
import '../services/application_service.dart';
import 'email_review_screen.dart';
import 'resources_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String token;
  final VoidCallback onLogout;

  const DashboardScreen({
    super.key,
    required this.token,
    required this.onLogout,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late ApplicationService service;

  int selectedTab = 0;

  List<InternshipApplication> applications = [];
  Map<String, dynamic> stats = {};

  bool loading = true;
  String? error;

  String searchText = '';
  String selectedStatus = 'All';

  final List<String> statuses = [
    'Applied',
    'Interviewing',
    'Offer',
    'Rejected',
    'Withdrawn',
  ];

  @override
  void initState() {
    super.initState();
    service = ApplicationService(token: widget.token);
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        service.getApplications(),
        service.getStats(),
      ]);

      if (!mounted) return;

      setState(() {
        applications = results[0] as List<InternshipApplication>;
        stats = results[1] as Map<String, dynamic>;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  List<InternshipApplication> get filteredApplications {
    return applications.where((app) {
      final search = searchText.toLowerCase();

      final matchesSearch =
          app.company.toLowerCase().contains(search) ||
          app.role.toLowerCase().contains(search) ||
          app.location.toLowerCase().contains(search) ||
          app.status.toLowerCase().contains(search);

      final matchesStatus =
          selectedStatus == 'All' || app.status == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  Map<String, dynamic> buildPayload(Map<String, String> fields) {
    final payload = <String, dynamic>{
      'Company': fields['company']!.trim(),
      'Role': fields['role']!.trim(),
      'Location': fields['location']!.trim(),
      'Status': fields['status']!,
    };

    final salary = fields['salaryHourly']!.trim();

    if (salary.isNotEmpty) {
      final value = double.tryParse(salary);
      if (value != null && value >= 0) {
        payload['SalaryHourly'] = value;
      }
    }

    final date = fields['dateApplied']!.trim();

    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) {
      payload['DateApplied'] = date;
    }

    return payload;
  }


  Future<void> showApplicationDialog({
    InternshipApplication? application,
  }) async {
    final companyController =
        TextEditingController(text: application?.company ?? '');
    final roleController =
        TextEditingController(text: application?.role ?? '');
    final locationController =
        TextEditingController(text: application?.location ?? '');
    final salaryController =
        TextEditingController(text: application?.salaryHourly ?? '');
    final dateController =
        TextEditingController(text: application?.dateApplied ?? '');

    String status = application?.status ?? 'Applied';
    bool saving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                application == null
                    ? 'Add Application'
                    : 'Edit Application',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: companyController,
                      decoration: const InputDecoration(
                        labelText: 'Company *',
                      ),
                    ),
                    TextField(
                      controller: roleController,
                      decoration: const InputDecoration(
                        labelText: 'Role *',
                      ),
                    ),
                    TextField(
                      controller: locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                      ),
                      items: statuses.map<DropdownMenuItem<String>>((s) {
                        return DropdownMenuItem<String>(
                          value: s,
                          child: Text(s),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            status = value;
                          });
                        }
                      },
                    ),
                    TextField(
                      controller: salaryController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Hourly Pay (\$)',
                      ),
                    ),
                    TextField(
                      controller: dateController,
                      readOnly: true,
                      onTap: () async {
                        DateTime initialDate = DateTime.now();

                        if (dateController.text.isNotEmpty) {
                          try {
                            initialDate = DateTime.parse(dateController.text);
                          } catch (_) {}
                        }

                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: initialDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );

                        if (pickedDate != null) {
                          dateController.text =
                              '${pickedDate.year.toString().padLeft(4, '0')}-'
                              '${pickedDate.month.toString().padLeft(2, '0')}-'
                              '${pickedDate.day.toString().padLeft(2, '0')}';
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Date Applied',
                        hintText: 'Select a date',
                        suffixIcon: Icon(Icons.calendar_month),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (companyController.text.trim().isEmpty ||
                              roleController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Company and role are required.',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() {
                            saving = true;
                          });

                          final fields = {
                            'company': companyController.text,
                            'role': roleController.text,
                            'location': locationController.text,
                            'status': status,
                            'salaryHourly': salaryController.text,
                            'dateApplied': dateController.text,
                          };

                          try {
                            final payload = buildPayload(fields);

                            if (application == null) {
                              await service.createApplication(payload);
                            } else {
                              await service.updateApplication(
                                application.id,
                                payload,
                              );
                            }

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }

                            await loadData();
                          } catch (e) {
                            setDialogState(() {
                              saving = false;
                            });

                            if (dialogContext.mounted) {
                              ScaffoldMessenger.of(dialogContext)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text('Save failed: $e'),
                                ),
                              );
                            }
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          application == null
                              ? 'Add Application'
                              : 'Save Changes',
                        ),
                ),
              ],
            );
          },
        );
      },
    );

    companyController.dispose();
    roleController.dispose();
    locationController.dispose();
    salaryController.dispose();
    dateController.dispose();
  }


  Future<void> deleteApplication(
      InternshipApplication application) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Application'),
        content: Text(
          'Delete your application to ${application.company}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await service.deleteApplication(application.id);
      await loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  String formatDate(String date) {
    if (date.isEmpty) return 'Not specified';

    try {
      final parsed = DateTime.parse(date);
      return '${parsed.month}/${parsed.day}/${parsed.year}';
    } catch (_) {
      return date;
    }
  }

  Widget statCard(String label, dynamic value, IconData icon) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFF0D6EFD)),
              const SizedBox(height: 8),
              Text(
                value?.toString() ?? '0',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget applicationCard(InternshipApplication app) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    app.company,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      showApplicationDialog(application: app);
                    } else if (value == 'delete') {
                      deleteApplication(app);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
            Text(
              app.role,
              style: const TextStyle(
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text(app.status),
                  backgroundColor: app.status == 'Offer'
                      ? const Color(0xFFDCFCE7)
                      : app.status == 'Interviewing'
                          ? const Color(0xFFDBEAFE)
                          : const Color(0xFFF1F5F9),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    app.location.isEmpty
                        ? 'Location not specified'
                        : app.location,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.attach_money,
                  size: 16,
                  color: Colors.grey,
                ),
                Text(
                  app.salaryHourly.isEmpty
                      ? 'Pay not specified'
                      : '\$${app.salaryHourly}/hr',
                  style: const TextStyle(color: Colors.grey),
                ),
                const Spacer(),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  formatDate(app.dateApplied),
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

@override
Widget build(BuildContext context) {
  final tabTitles = [
    'SPLINT',
    'Email Review',
    'Resources',
  ];

  return Scaffold(
    backgroundColor: const Color(0xFFF8FAFC),

    appBar: AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Text(
        tabTitles[selectedTab],
        style: const TextStyle(
          color: Color(0xFF0D6EFD),
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        if (selectedTab == 0)
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadData,
            tooltip: 'Refresh',
          ),
        if (selectedTab == 1)
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Pull down on the Email Review tab to refresh.
            },
            tooltip: 'Pull down to refresh',
          ),
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: widget.onLogout,
          tooltip: 'Logout',
        ),
      ],
    ),

    body: IndexedStack(
      index: selectedTab,
      children: [

        // ---------------- DASHBOARD TAB ----------------
        loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          Text(error!),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: loadData,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadData,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'Dashboard',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Track and manage your internship applications.',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 20),

                        Row(
                          children: [
                            statCard(
                              'Applications',
                              stats['totalApplications'],
                              Icons.work_outline,
                            ),
                            const SizedBox(width: 8),
                            statCard(
                              'Interviewing',
                              stats['interviewing'],
                              Icons.people_outline,
                            ),
                            const SizedBox(width: 8),
                            statCard(
                              'Offers',
                              stats['offers'],
                              Icons.celebration_outlined,
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => showApplicationDialog(),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Application'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0D6EFD),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextField(
                          onChanged: (value) {
                            setState(() => searchText = value);
                          },
                          decoration: InputDecoration(
                            hintText: 'Search applications...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          decoration: InputDecoration(
                            labelText: 'Filter by status',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: [
                            'All',
                            ...statuses,
                          ].map((s) {
                            return DropdownMenuItem(
                              value: s,
                              child: Text(s),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => selectedStatus = value);
                            }
                          },
                        ),

                        const SizedBox(height: 20),

                        Text(
                          'Applications (${filteredApplications.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        if (filteredApplications.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.work_off_outlined,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  applications.isEmpty
                                      ? 'No applications yet. Add your first application!'
                                      : 'No applications match your filters.',
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        else
                          ...filteredApplications.map(applicationCard),
                      ],
                    ),
                  ),

        // ---------------- EMAIL REVIEW TAB ----------------
        EmailReviewScreen(token: widget.token),

        // ---------------- RESOURCES TAB ----------------
        ResourcesScreen(token: widget.token),
      ],
    ),

    // ---------------- BOTTOM NAVIGATION ----------------
    bottomNavigationBar: NavigationBar(
      selectedIndex: selectedTab,
      onDestinationSelected: (index) {
        setState(() {
          selectedTab = index;
        });
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.mail_outline),
          selectedIcon: Icon(Icons.mail),
          label: 'Email Review',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          selectedIcon: Icon(Icons.menu_book),
          label: 'Resources',
        ),
      ],
    ),
  );
}
}

