class ResourceItem {
  final String id;
  final String category;
  final String title;
  final String description;
  final String url;

  const ResourceItem({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.url,
  });

  factory ResourceItem.fromJson(Map<String, dynamic> json) {
    return ResourceItem(
      id: json['_id']?.toString() ?? '',
      category: json['Category']?.toString() ?? 'Other',
      title: json['Title']?.toString() ?? '',
      description: json['Description']?.toString() ?? '',
      url: json['URL']?.toString() ?? '',
    );
  }
}

const List<String> resourceCategories = [
  'Finding Internships',
  'Resumes and Applications',
  'Interview Preparation',
  'Career Development',
];