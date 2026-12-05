/// Models for user identity, saved careers, diagnostic outputs, and AI chat.
class UserProfile {
  UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    this.stream = '',
    this.educationLevel = '',
    this.college = '',
    this.targetYear = '',
    this.bio = '',
    this.avatarUrl = '',
    this.location = 'India',
  });

  final String id;
  final String email;
  final String fullName;
  final String stream;
  final String educationLevel;
  final String college;
  final String targetYear;
  final String bio;
  final String avatarUrl;
  final String location;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] ?? json['userId'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['fullName'] ?? '').toString(),
      stream: (json['stream'] ?? '').toString(),
      educationLevel:
          (json['education_level'] ?? json['educationLevel'] ?? '').toString(),
      college: (json['college'] ?? '').toString(),
      targetYear: (json['target_year'] ?? json['targetYear'] ?? '').toString(),
      bio: (json['bio'] ?? '').toString(),
      avatarUrl: (json['avatar_url'] ?? json['avatarUrl'] ?? '').toString(),
      location: (json['location'] ?? 'India').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'fullName': fullName,
        'stream': stream,
        'education_level': educationLevel,
        'educationLevel': educationLevel,
        'college': college,
        'target_year': targetYear,
        'targetYear': targetYear,
        'bio': bio,
        'avatar_url': avatarUrl,
        'avatarUrl': avatarUrl,
        'location': location,
      };

  UserProfile copyWith({
    String? fullName,
    String? stream,
    String? educationLevel,
    String? college,
    String? targetYear,
    String? bio,
    String? avatarUrl,
    String? location,
  }) {
    return UserProfile(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      stream: stream ?? this.stream,
      educationLevel: educationLevel ?? this.educationLevel,
      college: college ?? this.college,
      targetYear: targetYear ?? this.targetYear,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      location: location ?? this.location,
    );
  }
}

class CareerMatch {
  CareerMatch({
    required this.id,
    required this.name,
    required this.category,
    required this.matchScore,
    this.tagline = '',
    this.description = '',
    this.averageSalaryInr = '',
    this.averageSalaryUsd = '',
    this.growthRate = '',
    this.skills = const [],
    this.degreePath = '',
    this.workStyle = const [],
    this.topEmployers = const [],
  });

  final String id;
  final String name;
  final String category;
  final int matchScore;
  final String tagline;
  final String description;
  final String averageSalaryInr;
  final String averageSalaryUsd;
  final String growthRate;
  final List<String> skills;
  final String degreePath;
  final List<String> workStyle;
  final List<String> topEmployers;

  factory CareerMatch.fromJson(Map<String, dynamic> json) {
    final scoreRaw = json['matchScore'] ?? json['match_score'] ?? 0;
    return CareerMatch(
      id: (json['id'] ?? json['careerId'] ?? json['career_id'] ?? '').toString(),
      name: (json['name'] ?? json['careerName'] ?? json['career_name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      matchScore: scoreRaw is num ? scoreRaw.round() : int.tryParse(scoreRaw.toString()) ?? 0,
      tagline: (json['tagline'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      averageSalaryInr:
          (json['averageSalaryInr'] ?? json['average_salary_inr'] ?? '').toString(),
      averageSalaryUsd:
          (json['averageSalaryUsd'] ?? json['average_salary_usd'] ?? '').toString(),
      growthRate: (json['growthRate'] ?? json['growth_rate'] ?? '').toString(),
      skills: ((json['skills'] as List?) ?? const []).map((e) => e.toString()).toList(),
      degreePath: (json['degreePath'] ?? '').toString(),
      workStyle:
          ((json['workStyle'] as List?) ?? const []).map((e) => e.toString()).toList(),
      topEmployers:
          ((json['topEmployers'] as List?) ?? const []).map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'matchScore': matchScore,
        'tagline': tagline,
        'description': description,
        'averageSalaryInr': averageSalaryInr,
        'averageSalaryUsd': averageSalaryUsd,
        'growthRate': growthRate,
        'skills': skills,
        'degreePath': degreePath,
        'workStyle': workStyle,
        'topEmployers': topEmployers,
      };
}

class AssessmentResult {
  AssessmentResult({
    required this.topCareers,
    required this.dominantTrait,
    required this.averageScore,
    required this.completedAt,
    required this.scores,
  });

  final List<CareerMatch> topCareers;
  final String dominantTrait;
  final String averageScore;
  final String completedAt;
  final Map<String, double> scores;

  factory AssessmentResult.fromJson(Map<String, dynamic> json) {
    final rawScores = (json['scores'] ?? json['trait_scores'] ?? {}) as Map;
    final parsedScores = <String, double>{};
    rawScores.forEach((k, v) {
      if (v is num) parsedScores[k.toString()] = v.toDouble();
    });

    final rawTop = (json['topCareers'] ?? json['top_careers'] ?? const []) as List;

    return AssessmentResult(
      topCareers: rawTop
          .whereType<Map>()
          .map((e) => CareerMatch.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      dominantTrait:
          (json['dominantTrait'] ?? json['dominant_trait'] ?? '').toString(),
      averageScore:
          (json['averageScore'] ?? json['average_score'] ?? '0').toString(),
      completedAt: (json['completedAt'] ??
              json['completed_at'] ??
              DateTime.now().toIso8601String())
          .toString(),
      scores: parsedScores,
    );
  }

  Map<String, dynamic> toJson() => {
        'topCareers': topCareers.map((e) => e.toJson()).toList(),
        'dominantTrait': dominantTrait,
        'averageScore': averageScore,
        'completedAt': completedAt,
        'scores': scores,
      };
}

class SavedCareerItem {
  SavedCareerItem({
    required this.careerId,
    required this.careerName,
    required this.category,
    required this.matchScore,
    this.savedAt,
  });

  final String careerId;
  final String careerName;
  final String category;
  final int matchScore;
  final String? savedAt;

  factory SavedCareerItem.fromJson(Map<String, dynamic> json) {
    final rawScore = json['match_score'] ?? json['matchScore'] ?? 0;
    return SavedCareerItem(
      careerId: (json['career_id'] ?? json['careerId'] ?? json['id'] ?? '').toString(),
      careerName:
          (json['career_name'] ?? json['careerName'] ?? json['name'] ?? '').toString(),
      category: (json['category'] ?? 'General').toString(),
      matchScore: rawScore is num ? rawScore.round() : int.tryParse(rawScore.toString()) ?? 0,
      savedAt: (json['saved_at'] ?? json['savedAt'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'career_id': careerId,
        'career_name': careerName,
        'category': category,
        'match_score': matchScore,
        'saved_at': savedAt ?? DateTime.now().toIso8601String(),
      };
}

class WorkspaceMilestone {
  WorkspaceMilestone({required this.id, required this.text, required this.done});

  final String id;
  final String text;
  final bool done;

  factory WorkspaceMilestone.fromJson(Map<String, dynamic> json) {
    return WorkspaceMilestone(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      done: json['done'] == true || json['done'] == 'true',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'done': done};

  WorkspaceMilestone copyWith({bool? done}) =>
      WorkspaceMilestone(id: id, text: text, done: done ?? this.done);
}

class ChatMessage {
  ChatMessage({
    required this.role,
    required this.content,
    this.timestamp,
  });

  final String role; // 'user' | 'assistant'
  final String content;
  final DateTime? timestamp;

  Map<String, String> toApiJson() => {'role': role, 'content': content};
}
