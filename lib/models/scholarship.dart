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
    this.heroImageAsset,
    this.locationName = 'Global',
    this.locationCountry = 'International',
    this.latitude = 0,
    this.longitude = 0,
    this.about,
    this.fundingLabel = 'Full / Partial',
    this.scopeLabel = 'International',
    this.requirements = const [],
    this.importantDates = const {},
    this.completionTime = '45 minutes',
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
  final String? heroImageAsset;
  final String locationName;
  final String locationCountry;
  final double latitude;
  final double longitude;
  final String? about;
  final String fundingLabel;
  final String scopeLabel;
  final List<ScholarshipRequirement> requirements;
  final Map<String, String> importantDates;
  final String completionTime;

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
      about: json['description']?.toString(),
    );
  }

  factory Scholarship.fromMap(Map<String, Object?> map) {
    return Scholarship(
      name: map['name'] as String? ?? 'Unnamed scholarship',
      provider: map['provider'] as String? ?? 'Scholarship provider',
      country: map['country'] as String? ?? 'Global',
      level: map['level'] as String? ?? 'All levels',
      status: map['status'] as String? ?? 'open',
      deadlineLabel: map['deadline_label'] as String? ?? 'Deadline varies',
      summary: map['summary'] as String? ?? '',
      url: map['url'] as String? ??
          'https://www.google.com/search?q=scholarship',
      heroImageAsset: map['hero_image_asset'] as String?,
      locationName: map['location_name'] as String? ?? 'Global',
      locationCountry: map['location_country'] as String? ?? 'International',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      about: map['about'] as String?,
      fundingLabel: map['funding_label'] as String? ?? 'Full / Partial',
      scopeLabel: map['scope_label'] as String? ?? 'International',
      requirements: _decodeRequirements(map['requirements'] as String?),
      importantDates: _decodeDates(map['important_dates'] as String?),
      completionTime: map['completion_time'] as String? ?? '45 minutes',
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

  static List<ScholarshipRequirement> _decodeRequirements(String? value) {
    if (value == null || value.trim().isEmpty) return const [];
    return value.split('||').map((item) {
      final parts = item.split('::');
      return ScholarshipRequirement(
        title: parts.isNotEmpty ? parts.first : 'Requirement',
        detail: parts.length > 1 ? parts.sublist(1).join('::') : '',
      );
    }).toList();
  }

  static Map<String, String> _decodeDates(String? value) {
    if (value == null || value.trim().isEmpty) return const {};
    return Map.fromEntries(
      value.split('||').map((item) {
        final parts = item.split('::');
        return MapEntry(
          parts.isNotEmpty ? parts.first : 'Date',
          parts.length > 1 ? parts.sublist(1).join('::') : '',
        );
      }),
    );
  }
}

class ScholarshipRequirement {
  const ScholarshipRequirement({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}
