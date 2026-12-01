class Governorate {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final String? culturalSummary;
  final bool isDemo;

  const Governorate({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.culturalSummary,
    this.isDemo = false,
  });

  factory Governorate.fromJson(Map<String, dynamic> json) {
    return Governorate(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      culturalSummary: json['culturalSummary'] as String?,
      isDemo: json['demo'] as bool? ?? false,
    );
  }
}
