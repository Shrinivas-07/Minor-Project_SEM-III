/// Data models for the 36-dimension psychometric matrix, presets, and degree catalog.
class PsychometricTrait {
  PsychometricTrait({
    required this.key,
    required this.label,
    required this.icon,
    required this.description,
  });

  final String key;
  final String label;
  final String icon;
  final String description;

  factory PsychometricTrait.fromJson(Map<String, dynamic> json) {
    return PsychometricTrait(
      key: (json['key'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      icon: (json['icon'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

class TraitCategory {
  TraitCategory({
    required this.id,
    required this.name,
    required this.fullTitle,
    required this.description,
    required this.color,
    required this.traits,
  });

  final String id;
  final String name;
  final String fullTitle;
  final String description;
  final String color;
  final List<PsychometricTrait> traits;

  factory TraitCategory.fromJson(Map<String, dynamic> json) {
    return TraitCategory(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      fullTitle: (json['fullTitle'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      color: (json['color'] ?? 'slate').toString(),
      traits: ((json['traits'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => PsychometricTrait.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class ArchetypePreset {
  ArchetypePreset({
    required this.name,
    required this.sector,
    required this.tagline,
    required this.scores,
  });

  final String name;
  final String sector;
  final String tagline;
  final Map<String, double> scores;

  factory ArchetypePreset.fromJson(Map<String, dynamic> json) {
    final raw = (json['scores'] as Map?) ?? {};
    final parsed = <String, double>{};
    raw.forEach((k, v) {
      if (v is num) parsed[k.toString()] = v.toDouble();
    });
    return ArchetypePreset(
      name: (json['name'] ?? '').toString(),
      sector: (json['sector'] ?? '').toString(),
      tagline: (json['tagline'] ?? '').toString(),
      scores: parsed,
    );
  }
}

class TraitsBundle {
  TraitsBundle({
    required this.traitCategories,
    required this.archetypePresets,
    required this.neutralBaselineScores,
  });

  final List<TraitCategory> traitCategories;
  final List<ArchetypePreset> archetypePresets;
  final Map<String, double> neutralBaselineScores;

  factory TraitsBundle.fromJson(Map<String, dynamic> json) {
    final rawBaseline = (json['NEUTRAL_BASELINE_SCORES'] as Map?) ?? {};
    final baseline = <String, double>{};
    rawBaseline.forEach((k, v) {
      if (v is num) baseline[k.toString()] = v.toDouble();
    });

    return TraitsBundle(
      traitCategories: ((json['traitCategories'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => TraitCategory.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      archetypePresets: ((json['archetypePresets'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => ArchetypePreset.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      neutralBaselineScores: baseline,
    );
  }
}

class DegreeCategory {
  DegreeCategory({required this.category, required this.degrees});

  final String category;
  final List<String> degrees;

  factory DegreeCategory.fromJson(Map<String, dynamic> json) {
    return DegreeCategory(
      category: (json['category'] ?? '').toString(),
      degrees: ((json['degrees'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
