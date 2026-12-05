import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../config/app_theme.dart';
import '../models/career.dart';
import '../models/resource_item.dart';
import '../models/trait.dart';
import 'youtube_helper.dart';

/// Loads bundled JSON career, psychometric trait, degree, and resource data,
/// and prepares flattened + per-career searchable resource indexes.
class LocalDataRepository {
  LocalDataRepository();

  List<Career> _careers = const [];
  TraitsBundle? _traitsBundle;
  List<DegreeCategory> _degreeCategories = const [];
  List<ResourceItem> _featuredResources = const [];
  bool _loaded = false;

  bool get isLoaded => _loaded || _careers.isNotEmpty;
  List<Career> get careers => _careers;
  TraitsBundle? get traitsBundle => _traitsBundle;
  List<DegreeCategory> get degreeCategories => _degreeCategories;
  List<ResourceItem> get featuredResources => _featuredResources;

  Future<void> loadAll() async {
    if (_loaded) return;

    final results = await Future.wait([
      rootBundle.loadString('assets/data/careers.json'),
      rootBundle.loadString('assets/data/traits.json'),
      rootBundle.loadString('assets/data/degrees.json'),
      rootBundle.loadString('assets/data/resources.json'),
    ]);

    final rawCareers = jsonDecode(results[0]) as List;
    _careers = rawCareers
        .whereType<Map>()
        .map((e) => Career.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final rawTraits = jsonDecode(results[1]) as Map;
    _traitsBundle = TraitsBundle.fromJson(Map<String, dynamic>.from(rawTraits));

    final rawDegrees = jsonDecode(results[2]) as List;
    _degreeCategories = rawDegrees
        .whereType<Map>()
        .map((e) => DegreeCategory.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final rawFeatured = jsonDecode(results[3]) as List;
    _featuredResources = rawFeatured
        .whereType<Map>()
        .map((e) => ResourceItem.fromFeaturedJson(Map<String, dynamic>.from(e)))
        .toList();

    _loaded = true;
  }

  Career? findCareerById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final c in _careers) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<String> get orderedCategories {
    final ordered = <String>[];
    for (final k in AppTheme.sectorRegistry.keys) {
      if (k == 'All' || _careers.any((c) => c.category == k)) {
        ordered.add(k);
      }
    }
    for (final c in _careers) {
      if (!ordered.contains(c.category)) {
        ordered.add(c.category);
      }
    }
    return ordered;
  }

  /// Generates all resources across all 82 careers + standalone featured cards:
  /// Video + Direct URL, 4-Phase Roadmap, Courses, and Official Guides per career.
  List<ResourceItem> buildAllResources() {
    final items = <ResourceItem>[];

    for (final career in _careers) {
      final primaryVideo = YoutubeHelper.resolvePrimaryVideo(career: career);

      // 1. Video lecture
      items.add(
        ResourceItem(
          id: 'career-video-${career.id}',
          careerId: career.id,
          careerName: career.name,
          category: career.category,
          kind: ResourceKind.video,
          title: primaryVideo.title.isNotEmpty
              ? primaryVideo.title
              : '${career.name} Complete Video Guide',
          description:
              career.tagline.isNotEmpty ? career.tagline : career.description,
          url: primaryVideo.watchUrl,
          embedId: primaryVideo.embedId,
          channel: primaryVideo.channel,
          duration: 'In-App HD Video',
          career: career,
        ),
      );

      // 2. Roadmap syllabus
      items.add(
        ResourceItem(
          id: 'career-roadmap-${career.id}',
          careerId: career.id,
          careerName: career.name,
          category: career.category,
          kind: ResourceKind.roadmap,
          title: '${career.name} — 4-Phase Syllabus Roadmap',
          description: career.roadmap.isNotEmpty
              ? career.roadmap.map((p) => p.phase).join(' • ')
              : career.description,
          url: '/career/${career.id}',
          duration: '${career.roadmap.isNotEmpty ? career.roadmap.length : 4} Phases',
          career: career,
        ),
      );

      // 3. Accredited courses
      for (var i = 0; i < career.courses.length; i++) {
        final course = career.courses[i];
        items.add(
          ResourceItem(
            id: 'career-course-${career.id}-$i',
            careerId: career.id,
            careerName: career.name,
            category: career.category,
            kind: ResourceKind.course,
            title: course.name,
            description:
                '${career.name} • Platform: ${course.platform} (${course.provider})',
            url: course.url,
            platform: course.platform,
            provider: course.provider,
            freeOption: course.freeOption,
            duration:
                course.freeOption ? 'Free Audit Available' : 'Self-paced Course',
            career: career,
          ),
        );
      }

      // 4. Guides & official bodies
      for (var i = 0; i < career.knowledge.length; i++) {
        final guide = career.knowledge[i];
        items.add(
          ResourceItem(
            id: 'career-guide-${career.id}-$i',
            careerId: career.id,
            careerName: career.name,
            category: career.category,
            kind: ResourceKind.guide,
            title: guide.title,
            description: guide.desc.isNotEmpty
                ? '${career.name} — ${guide.desc}'
                : '${career.name} — Official reference & standards documentation.',
            url: guide.url,
            guideType: guide.type,
            duration: guide.type,
            career: career,
          ),
        );
      }
    }

    // Include standalone non-duplicate roadmap/guide cards matching web ResourcesPage.jsx
    for (final res in _featuredResources) {
      if (res.kind == ResourceKind.roadmap || res.kind == ResourceKind.guide) {
        items.add(
          ResourceItem(
            id: 'featured-${res.id}',
            careerName: 'Featured Industry Guide',
            title: res.title,
            category: res.category,
            kind: res.kind,
            url: res.url,
            embedId: res.embedId,
            description: res.description,
            duration: res.duration ?? 'Interactive Guide',
            isFeatured: true,
          ),
        );
      }
    }

    return items;
  }
}
