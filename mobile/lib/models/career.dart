/// Immutable data model representing a ClearPath career dossier record.
class Career {
  Career({
    required this.id,
    required this.name,
    required this.category,
    required this.tagline,
    required this.description,
    required this.averageSalaryInr,
    required this.averageSalaryUsd,
    required this.growthRate,
    required this.topEmployers,
    required this.skills,
    required this.roadmap,
    required this.youtubeSearchQuery,
    required this.featuredVideos,
    required this.courses,
    required this.knowledge,
    required this.weights,
    required this.workStyle,
    required this.degreePath,
    this.icon = '',
    this.editorial,
  });

  final String id;
  final String name;
  final String category;
  final String icon;
  final String tagline;
  final String description;
  final String averageSalaryInr;
  final String averageSalaryUsd;
  final String growthRate;
  final List<String> topEmployers;
  final List<String> skills;
  final List<CareerRoadmapPhase> roadmap;
  final String youtubeSearchQuery;
  final List<CareerVideo> featuredVideos;
  final List<CareerCourse> courses;
  final List<CareerKnowledge> knowledge;
  final Map<String, double> weights;
  final List<String> workStyle;
  final String degreePath;
  final CareerEditorial? editorial;

  factory Career.fromJson(Map<String, dynamic> json) {
    final rawWeights = (json['weights'] as Map?) ?? {};
    final parsedWeights = <String, double>{};
    rawWeights.forEach((key, value) {
      if (value is num) {
        parsedWeights[key.toString()] = value.toDouble();
      }
    });

    return Career(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? 'General').toString(),
      icon: (json['icon'] ?? '').toString(),
      tagline: (json['tagline'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      averageSalaryInr: (json['averageSalaryInr'] ?? 'N/A').toString(),
      averageSalaryUsd: (json['averageSalaryUsd'] ?? 'N/A').toString(),
      growthRate: (json['growthRate'] ?? 'Stable Growth').toString(),
      topEmployers: _stringList(json['topEmployers']),
      skills: _stringList(json['skills']),
      roadmap: ((json['roadmap'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => CareerRoadmapPhase.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      youtubeSearchQuery: (json['youtubeSearchQuery'] ?? '').toString(),
      featuredVideos: ((json['featuredVideos'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => CareerVideo.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      courses: ((json['courses'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => CareerCourse.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      knowledge: ((json['knowledge'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => CareerKnowledge.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      weights: parsedWeights,
      workStyle: _stringList(json['workStyle']),
      degreePath: (json['degreePath'] ?? '').toString(),
      editorial: json['editorial'] is Map
          ? CareerEditorial.fromJson(
              Map<String, dynamic>.from(json['editorial'] as Map),
            )
          : null,
    );
  }

  String get shortGrowth => growthRate.split('(').first.trim();

  static List<String> _stringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    }
    if (value is String && value.trim().isNotEmpty) {
      return [value.trim()];
    }
    return const [];
  }
}

class CareerRoadmapPhase {
  CareerRoadmapPhase({
    required this.phase,
    required this.duration,
    required this.topics,
  });

  final String phase;
  final String duration;
  final List<String> topics;

  factory CareerRoadmapPhase.fromJson(Map<String, dynamic> json) {
    return CareerRoadmapPhase(
      phase: (json['phase'] ?? 'Phase').toString(),
      duration: (json['duration'] ?? '').toString(),
      topics: Career._stringList(json['topics']),
    );
  }
}

class CareerVideo {
  CareerVideo({
    required this.title,
    this.url,
    this.embedId,
    this.channel = 'YouTube',
    this.query,
  });

  final String title;
  final String? url;
  final String? embedId;
  final String channel;
  final String? query;

  factory CareerVideo.fromJson(Map<String, dynamic> json) {
    return CareerVideo(
      title: (json['title'] ?? 'Career Tutorial').toString(),
      url: json['url']?.toString(),
      embedId: json['embedId']?.toString(),
      channel: (json['channel'] ?? 'YouTube').toString(),
      query: json['query']?.toString(),
    );
  }
}

class CareerCourse {
  CareerCourse({
    required this.name,
    required this.platform,
    required this.url,
    required this.provider,
    this.freeOption = false,
  });

  final String name;
  final String platform;
  final String url;
  final String provider;
  final bool freeOption;

  factory CareerCourse.fromJson(Map<String, dynamic> json) {
    return CareerCourse(
      name: (json['name'] ?? 'Course').toString(),
      platform: (json['platform'] ?? 'Online').toString(),
      url: (json['url'] ?? '').toString(),
      provider: (json['provider'] ?? '').toString(),
      freeOption: json['freeOption'] == true,
    );
  }
}

class CareerKnowledge {
  CareerKnowledge({
    required this.title,
    required this.url,
    required this.type,
    required this.desc,
  });

  final String title;
  final String url;
  final String type;
  final String desc;

  factory CareerKnowledge.fromJson(Map<String, dynamic> json) {
    return CareerKnowledge(
      title: (json['title'] ?? 'Reference Guide').toString(),
      url: (json['url'] ?? '').toString(),
      type: (json['type'] ?? 'Guide').toString(),
      desc: (json['desc'] ?? '').toString(),
    );
  }
}

class CareerEditorial {
  CareerEditorial({
    this.dailyReality,
    this.cognitiveArchitecture = const [],
    this.cognitiveDemands,
    this.culturalImpact,
    this.mastersLibrary = const [],
  });

  final String? dailyReality;
  final List<String> cognitiveArchitecture;
  final String? cognitiveDemands;
  final String? culturalImpact;
  final List<MasterBook> mastersLibrary;

  /// Returns list of cognitive traits/mental models matching CareerDetailPage.jsx.
  List<String> get resolvedCognitiveModels {
    if (cognitiveArchitecture.isNotEmpty) return cognitiveArchitecture;
    if (cognitiveDemands != null && cognitiveDemands!.trim().isNotEmpty) {
      final split = cognitiveDemands!
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (split.isNotEmpty) return split;
    }
    return const [
      'First-principles reasoning under uncertainty',
      'Systems-level architectural decomposition',
      'Rigorous empirical verification discipline',
      'High tolerance for iterative ambiguity',
    ];
  }

  factory CareerEditorial.fromJson(Map<String, dynamic> json) {
    final rawCog = json['cognitiveArchitecture'];
    final cogList = <String>[];
    if (rawCog is List) {
      for (final item in rawCog) {
        if (item is Map) {
          cogList.add((item['trait'] ?? item['name'] ?? item.toString()).toString());
        } else if (item != null && item.toString().trim().isNotEmpty) {
          cogList.add(item.toString().trim());
        }
      }
    }

    return CareerEditorial(
      dailyReality:
          (json['dailyReality'] ?? json['theDailyReality'])?.toString(),
      cognitiveArchitecture: cogList,
      cognitiveDemands: json['cognitiveDemands']?.toString(),
      culturalImpact: json['culturalImpact']?.toString(),
      mastersLibrary: ((json['mastersLibrary'] as List?) ?? const [])
          .map((e) {
            if (e is Map) {
              return MasterBook.fromJson(Map<String, dynamic>.from(e));
            }
            return MasterBook(
              title: e.toString(),
              author: 'Recommended Author',
              desc: 'Recommended essential canon.',
            );
          })
          .toList(),
    );
  }
}

class MasterBook {
  MasterBook({required this.title, required this.author, required this.desc});

  final String title;
  final String author;
  final String desc;

  factory MasterBook.fromJson(Map<String, dynamic> json) {
    return MasterBook(
      title: (json['title'] ?? json['name'] ?? 'Seminal Work').toString(),
      author: (json['author'] ?? '').toString(),
      desc: (json['desc'] ?? '').toString(),
    );
  }
}
