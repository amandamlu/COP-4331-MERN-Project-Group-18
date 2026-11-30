class InternshipApplication {
  final String id;
  final String company;
  final String role;
  final String location;
  final String status;
  final String salaryHourly;
  final String dateApplied;

  InternshipApplication({
    required this.id,
    required this.company,
    required this.role,
    required this.location,
    required this.status,
    required this.salaryHourly,
    required this.dateApplied,
  });

  factory InternshipApplication.fromJson(Map<String, dynamic> json) {
    return InternshipApplication(
      id: json['_id']?.toString() ?? '',
      company: json['Company']?.toString() ?? '',
      role: json['Role']?.toString() ?? '',
      location: json['Location']?.toString() ?? '',
      status: json['Status']?.toString() ?? 'Applied',
      salaryHourly: json['SalaryHourly']?.toString() ?? '',
      dateApplied: json['DateApplied']?.toString() ?? '',
    );
  }
}