class University {
  const University({
    required this.name,
    required this.country,
    required this.webPages,
  });

  final String name;
  final String country;
  final List<String> webPages;

  factory University.fromJson(Map<String, dynamic> json) {
    final pages = (json['web_pages'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    return University(
      name: json['name']?.toString() ?? 'Unknown University',
      country: json['country']?.toString() ?? 'Unknown Country',
      webPages: pages,
    );
  }
}
