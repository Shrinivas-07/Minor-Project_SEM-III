import 'career.dart';

enum ResourceKind { video, roadmap, course, guide }

/// Unified model for both featured standalone resources and flattened
/// per-career resources (Video, Roadmap, Course, Official Guide).
class ResourceItem {
  ResourceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.kind,
    required this.url,
    required this.description,
    this.careerId,
    this.careerName,
    this.embedId,
    this.channel,
    this.platform,
    this.provider,
    this.duration,
    this.guideType,
    this.freeOption = false,
    this.isFeatured = false,
    this.career,
  });

  final String id;
  final String? careerId;
  final String? careerName;
  final String category;
  final ResourceKind kind;
  final String title;
  final String description;
  final String url;
  final String? embedId;
  final String? channel;
  final String? platform;
  final String? provider;
  final String? duration;
  final String? guideType;
  final bool freeOption;
  final bool isFeatured;
  final Career? career;

  factory ResourceItem.fromFeaturedJson(Map<String, dynamic> json) {
    final typeStr = (json['type'] ?? 'guide').toString().toLowerCase();
    final kind = switch (typeStr) {
      'video' => ResourceKind.video,
      'roadmap' => ResourceKind.roadmap,
      'course' => ResourceKind.course,
      _ => ResourceKind.guide,
    };

    return ResourceItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Resource').toString(),
      category: (json['category'] ?? 'General').toString(),
      kind: kind,
      url: (json['url'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      embedId: json['embedId']?.toString(),
      duration: json['duration']?.toString(),
      isFeatured: json['isFeatured'] == true,
    );
  }
}
