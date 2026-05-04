class Scholarship {
  const Scholarship({
    required this.name,
    required this.provider,
    required this.country,
    required this.level,
    required this.status,
    required this.deadlineLabel,
    required this.summary,
    required this.url,
    this.amount,
    this.currency,
  });

  final String name;
  final String provider;
  final String country;
  final String level;
  final String status;
  final String deadlineLabel;
  final String summary;
  final String url;
  final num? amount;
  final String? currency;

  factory Scholarship.fromApi(Map<String, dynamic> json) {
    final closeDate = json['closeDate'];
    String deadline = 'Deadline not listed';
    if (closeDate is num) {
      deadline = DateTime.fromMillisecondsSinceEpoch(closeDate.toInt())
          .toLocal()
          .toString()
          .split(' ')
          .first;
    } else if (json['deadline'] is String) {
      deadline = json['deadline'] as String;
    }

    final university = json['university']?.toString() ?? '';
    return Scholarship(
      name: json['name']?.toString() ?? 'Unnamed scholarship',
      provider: json['provider']?.toString().trim().isNotEmpty == true
          ? json['provider'].toString()
          : university.isNotEmpty
              ? university
              : 'Scholarship provider',
      country: _inferCountry(json),
      level: _firstString(json['academicLevels']) ??
          json['level']?.toString() ??
          'All levels',
      status: json['status']?.toString() ?? 'open',
      deadlineLabel: deadline,
      summary: json['eligibilitySummary']?.toString() ??
          json['summary']?.toString() ??
          json['generalSummary']?.toString() ??
          'Open this scholarship to review eligibility, deadline, and application details.',
      url: json['url']?.toString() ??
          json['link']?.toString() ??
          json['applyUrl']?.toString() ??
          'https://scholarshipapi.com/',
      amount: json['amount'] is num ? json['amount'] as num : null,
      currency: json['currency']?.toString(),
    );
  }

  static String _inferCountry(Map<String, dynamic> json) {
    final explicit = json['country']?.toString();
    if (explicit != null && explicit.trim().isNotEmpty) return explicit;
    final university = json['university']?.toString().toLowerCase() ?? '';
    if (university.startsWith('au/')) return 'Australia';
    if (university.startsWith('nz/')) return 'New Zealand';
    return 'Global';
  }

  static String? _firstString(Object? value) {
    if (value is List && value.isNotEmpty) return value.first.toString();
    if (value is String && value.trim().isNotEmpty) return value;
    return null;
  }
}
