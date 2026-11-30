import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/resource_model.dart';
import '../services/resource_service.dart';

class ResourcesScreen extends StatefulWidget {
  final String token;

  const ResourcesScreen({
    super.key,
    required this.token,
  });

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  late ResourceService service;

  List<ResourceItem> resources = [];

  String selectedCategory = 'All';
  String searchText = '';

  bool loading = true;
  String? error;

  final TextEditingController searchController = TextEditingController();
  Timer? debounceTimer;

  @override
  void initState() {
    super.initState();
    service = ResourceService(token: widget.token);
    fetchResources();
  }

  @override
  void dispose() {
    debounceTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  // Fetch resources from backend
  Future<void> fetchResources() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await service.getResources(
        category: selectedCategory,
        query: searchText,
      );

      if (!mounted) return;

      setState(() {
        resources = result;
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

  // Debounce search
  void onSearchChanged(String value) {
    debounceTimer?.cancel();

    debounceTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;

      setState(() {
        searchText = value.trim();
      });

      fetchResources();
    });
  }

  // Change category
  void changeCategory(String category) {
    if (selectedCategory == category) return;

    debounceTimer?.cancel();

    setState(() {
      selectedCategory = category;
    });

    fetchResources();
  }

  // Clear filters
  void clearFilters() {
    debounceTimer?.cancel();

    searchController.clear();

    setState(() {
      selectedCategory = 'All';
      searchText = '';
    });

    fetchResources();
  }

  // Open resource in external browser
  Future<void> openResource(String url) async {
    final Uri? uri = Uri.tryParse(url);

    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid link')),
      );

      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open link')),
        );
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link')),
      );
    }
  }

  // Category icons
  IconData categoryIcon(String category) {
    switch (category) {
      case 'Finding Internships':
        return Icons.work_outline;
      case 'Resumes and Applications':
        return Icons.description_outlined;
      case 'Interview Preparation':
        return Icons.record_voice_over_outlined;
      case 'Career Development':
        return Icons.trending_up;
      default:
        return Icons.folder_outlined;
    }
  }

  // Group resources by category
  Map<String, List<ResourceItem>> groupResources() {
    final Map<String, List<ResourceItem>> groups = {
      for (final category in resourceCategories) category: [],
    };

    for (final resource in resources) {
      if (groups.containsKey(resource.category)) {
        groups[resource.category]!.add(resource);
      } else {
        groups.putIfAbsent('Other', () => []);
        groups['Other']!.add(resource);
      }
    }

    return groups;
  }

  // Display website hostname
  String getHostname(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host.replaceFirst(RegExp(r'^www\.'), '');
    } catch (_) {
      return url;
    }
  }

  Widget buildResourceCard(ResourceItem resource, {bool showCategory = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showCategory) ...[
              Row(
                children: [
                  Icon(
                    categoryIcon(resource.category),
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      resource.category,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],

            Text(
              resource.title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              resource.description,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Text(
                    getHostname(resource.url),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const SizedBox(width: 8),

                FilledButton.tonal(
                  onPressed: () => openResource(resource.url),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Visit'),
                      SizedBox(width: 5),
                      Icon(Icons.open_in_new, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryHeader(String category, int count) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Row(
        children: [
          Icon(
            categoryIcon(category),
            size: 22,
            color: Theme.of(context).colorScheme.primary,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              category,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              count.toString(),
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildGroupedResources() {
    final groups = groupResources();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final entry in groups.entries)
          if (entry.value.isNotEmpty) ...[
            buildCategoryHeader(entry.key, entry.value.length),

            for (final resource in entry.value)
              buildResourceCard(resource),
          ],
      ],
    );
  }

  Widget buildUngroupedResources() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        for (final resource in resources)
          buildResourceCard(resource, showCategory: true),
      ],
    );
  }

  Widget buildEmptyState() {
    final bool filtered =
        selectedCategory != 'All' || searchText.isNotEmpty;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 350,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.library_books_outlined,
                    size: 56,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    filtered
                        ? 'No resources found'
                        : 'No resources available',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    filtered
                        ? 'Try adjusting your search or category filters.'
                        : 'Resources will appear here when they become available.',
                    textAlign: TextAlign.center,
                  ),

                  if (filtered) ...[
                    const SizedBox(height: 16),

                    OutlinedButton(
                      onPressed: clearFilters,
                      child: const Text('Clear filters'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 350,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Unable to load resources',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    error ?? 'Something went wrong.',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  FilledButton(
                    onPressed: fetchResources,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool grouped =
        selectedCategory == 'All' && searchText.isEmpty;

    return Column(
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search resources...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: clearFilters,
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),

        // Category filters
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              'All',
              ...resourceCategories,
            ].map((category) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(category),
                  selected: selectedCategory == category,
                  onSelected: (_) => changeCategory(category),
                ),
              );
            }).toList(),
          ),
        ),

        // Resource count
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Text(
                '${resources.length} ${resources.length == 1 ? 'resource' : 'resources'}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),

              const Spacer(),

              IconButton(
                onPressed: fetchResources,
                tooltip: 'Refresh resources',
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),

        // Main resource area
        Expanded(
          child: RefreshIndicator(
            onRefresh: fetchResources,
            child: loading
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(
                        height: 350,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ],
                  )
                : error != null
                    ? buildErrorState()
                    : resources.isEmpty
                        ? buildEmptyState()
                        : grouped
                            ? buildGroupedResources()
                            : buildUngroupedResources(),
          ),
        ),
      ],
    );
  }
}