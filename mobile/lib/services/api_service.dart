import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/career.dart';
import '../models/user_profile.dart';
import 'career_scoring_engine.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class OtpSendResult {
  OtpSendResult({
    required this.email,
    required this.expiresInMinutes,
    required this.mode,
    this.previewOtp,
    this.message = '',
  });

  final String email;
  final int expiresInMinutes;
  final String mode;
  final String? previewOtp;
  final String message;
}

class AuthResponseResult {
  AuthResponseResult({
    required this.profile,
    this.token,
    this.message = '',
  });

  final UserProfile profile;
  final String? token;
  final String message;
}

/// REST API client targeting https://sahichayan.onrender.com with
/// offline-resilient scoring and advisory fallbacks.
class ApiService {
  ApiService({
    http.Client? client,
    required this.tokenGetter,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String? Function() tokenGetter;

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = tokenGetter();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _uri(String path) => Uri.parse('${AppConfig.apiBaseUrl}$path');

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = _uri(path);
    late http.Response res;

    if (method == 'POST') {
      res = await _client
          .post(
            uri,
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(AppConfig.apiTimeout);
    } else {
      res = await _client
          .get(uri, headers: _headers())
          .timeout(AppConfig.apiTimeout);
    }

    Map<String, dynamic> decoded = {};
    if (res.body.isNotEmpty) {
      try {
        final raw = jsonDecode(res.body);
        if (raw is Map) {
          decoded = Map<String, dynamic>.from(raw);
        }
      } catch (_) {}
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      final errMsg =
          (decoded['error'] ?? decoded['message'] ?? 'Request failed (${res.statusCode})')
              .toString();
      throw ApiException(errMsg, statusCode: res.statusCode);
    }
    return decoded;
  }

  Future<bool> checkHealth() async {
    try {
      final res = await _request('GET', '/api/health');
      return res['status'] == 'healthy';
    } catch (_) {
      return false;
    }
  }

  // ==================== AUTH & BREVO OTP ====================

  Future<OtpSendResult> sendOtp({
    required String email,
    String fullName = '',
    String purpose = 'registration',
  }) async {
    final json = await _request(
      'POST',
      '/api/auth/send-otp',
      body: {
        'email': email.trim(),
        'fullName': fullName.trim(),
        'purpose': purpose,
      },
    );
    final data = Map<String, dynamic>.from((json['data'] as Map?) ?? {});
    return OtpSendResult(
      email: (data['email'] ?? email).toString(),
      expiresInMinutes: (data['expiresInMinutes'] as num?)?.toInt() ?? 10,
      mode: (data['mode'] ?? 'live').toString(),
      previewOtp: (data['previewOtp'] ?? json['devOtp'] ?? data['devOtp'])?.toString(),
      message: (json['message'] ?? data['message'] ?? 'Verification code sent').toString(),
    );
  }

  Future<void> verifyOtp({
    required String email,
    required String otp,
    String purpose = 'registration',
  }) async {
    await _request(
      'POST',
      '/api/auth/verify-otp',
      body: {
        'email': email.trim(),
        'otp': otp.trim(),
        'purpose': purpose,
      },
    );
  }

  Future<AuthResponseResult> register({
    required String email,
    required String password,
    required String fullName,
    required String otp,
    String stream = '',
    String educationLevel = '',
    String college = '',
    String targetYear = '',
    String bio = '',
  }) async {
    final json = await _request(
      'POST',
      '/api/auth/register',
      body: {
        'email': email.trim(),
        'password': password,
        'fullName': fullName.trim(),
        'stream': stream,
        'educationLevel': educationLevel,
        'college': college,
        'targetYear': targetYear,
        'bio': bio,
        'otp': otp.trim(),
      },
    );
    return _parseAuthResponse(json, fallbackEmail: email, fallbackName: fullName);
  }

  Future<AuthResponseResult> login({
    required String email,
    required String password,
  }) async {
    final json = await _request(
      'POST',
      '/api/auth/login',
      body: {'email': email.trim(), 'password': password},
    );
    return _parseAuthResponse(json, fallbackEmail: email);
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    await _request(
      'POST',
      '/api/auth/reset-password',
      body: {
        'email': email.trim(),
        'otp': otp.trim(),
        'newPassword': newPassword,
      },
    );
  }

  AuthResponseResult _parseAuthResponse(
    Map<String, dynamic> json, {
    required String fallbackEmail,
    String fallbackName = 'ClearPath Scholar',
  }) {
    final data = Map<String, dynamic>.from((json['data'] as Map?) ?? {});
    final userMap = Map<String, dynamic>.from((data['user'] as Map?) ?? {});
    final profileMap = Map<String, dynamic>.from((data['profile'] as Map?) ?? {});
    final sessionMap = Map<String, dynamic>.from((data['session'] as Map?) ?? {});
    final token = sessionMap['access_token']?.toString();

    final merged = <String, dynamic>{
      'id': userMap['id'] ?? profileMap['id'] ?? '',
      'email': profileMap['email'] ?? userMap['email'] ?? fallbackEmail,
      'full_name': profileMap['full_name'] ??
          (userMap['user_metadata'] is Map
              ? userMap['user_metadata']['full_name']
              : null) ??
          fallbackName,
      'stream': profileMap['stream'] ?? '',
      'education_level': profileMap['education_level'] ?? '',
      'college': profileMap['college'] ?? '',
      'target_year': profileMap['target_year'] ?? '',
      'bio': profileMap['bio'] ?? '',
      'avatar_url': profileMap['avatar_url'] ?? '',
      'location': profileMap['location'] ?? 'India',
    };

    return AuthResponseResult(
      profile: UserProfile.fromJson(merged),
      token: token,
      message: (data['message'] ?? json['message'] ?? '').toString(),
    );
  }

  // ==================== ASSESSMENT ENGINE ====================

  Future<AssessmentResult> calculateAssessment({
    required Map<String, double> scores,
    required List<Career> catalog,
    String? userId,
  }) async {
    try {
      final json = await _request(
        'POST',
        '/api/assessment/calculate',
        body: {'scores': scores, 'userId': userId},
      );
      final data = Map<String, dynamic>.from((json['data'] as Map?) ?? {});
      if ((data['topCareers'] as List?)?.isNotEmpty == true) {
        return AssessmentResult.fromJson({...data, 'scores': scores});
      }
    } catch (_) {
      // Fall back cleanly to exact offline scoring engine
    }
    return CareerScoringEngine.calculate(rawScores: scores, catalog: catalog);
  }

  Future<AssessmentResult?> getLatestUserAssessment(String userId) async {
    try {
      final json = await _request('GET', '/api/assessment/history/$userId');
      final rawList = (json['data'] as List?) ?? const [];
      if (rawList.isEmpty || rawList.first is! Map) return null;
      final latest = Map<String, dynamic>.from(rawList.first as Map);
      var rawTop = latest['top_careers'] ?? latest['topCareers'];
      if (rawTop is String && rawTop.isNotEmpty) {
        try {
          rawTop = jsonDecode(rawTop);
        } catch (_) {
          rawTop = [];
        }
      }
      var rawTraitScores = latest['trait_scores'] ?? latest['scores'];
      if (rawTraitScores is String && rawTraitScores.isNotEmpty) {
        try {
          rawTraitScores = jsonDecode(rawTraitScores);
        } catch (_) {
          rawTraitScores = {};
        }
      }
      return AssessmentResult.fromJson({
        ...latest,
        'topCareers': rawTop is List ? rawTop : [],
        'scores': rawTraitScores is Map ? rawTraitScores : {},
      });
    } catch (_) {
      return null;
    }
  }

  // ==================== USER PROFILE & BOOKMARKS ====================

  Future<List<SavedCareerItem>> getSavedCareers(String userId) async {
    final json = await _request('GET', '/api/users/saved-careers/$userId');
    final rawList = (json['data'] as List?) ?? const [];
    return rawList
        .whereType<Map>()
        .map((e) => SavedCareerItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> toggleSaveCareerRemote({
    required String userId,
    required Career career,
    int matchScore = 0,
  }) async {
    await _request(
      'POST',
      '/api/users/save-career',
      body: {
        'userId': userId,
        'careerId': career.id,
        'careerName': career.name,
        'category': career.category,
        'matchScore': matchScore,
      },
    );
  }

  Future<UserProfile> syncProfile(UserProfile profile) async {
    final json = await _request(
      'POST',
      '/api/users/sync-profile',
      body: {
        'userId': profile.id,
        'email': profile.email,
        'fullName': profile.fullName,
        'stream': profile.stream,
        'educationLevel': profile.educationLevel,
        'bio': profile.bio,
        'targetYear': profile.targetYear,
        'avatarUrl': profile.avatarUrl,
        'college': profile.college,
        'location': profile.location,
      },
    );
    final data = (json['data'] as Map?) ?? {};
    if (data.isNotEmpty) {
      return UserProfile.fromJson(Map<String, dynamic>.from(data));
    }
    return profile;
  }

  // ==================== GEMINI AI ADVISORY ====================

  Future<String> chatWithMentor({
    required String message,
    Career? careerContext,
    UserProfile? userProfile,
    List<ChatMessage> history = const [],
  }) async {
    try {
      final json = await _request(
        'POST',
        '/api/ai/chat',
        body: {
          'message': message,
          'careerId': careerContext?.id,
          'userProfile': userProfile?.toJson(),
          'history': history.map((m) => m.toApiJson()).toList(),
          'userId': userProfile?.id,
        },
      );
      final data = Map<String, dynamic>.from((json['data'] as Map?) ?? {});
      final reply = data['reply']?.toString();
      if (reply != null && reply.trim().isNotEmpty) {
        return reply.trim();
      }
    } catch (_) {
      // Offline resilient fallback advisor
    }
    return _buildOfflineMentorReply(message, careerContext, userProfile);
  }

  String _buildOfflineMentorReply(
    String message,
    Career? career,
    UserProfile? profile,
  ) {
    final target = career?.name ?? 'your target career pathway';
    final skills = (career != null && career.skills.isNotEmpty)
        ? career.skills.take(4).join(', ')
        : 'Core analytical fundamentals, structured projects, and applied domain tools';
    final degree = (career != null && career.degreePath.isNotEmpty)
        ? career.degreePath
        : 'Recognized UG/PG track aligned with your academic stream';
    final salary = (career != null && career.averageSalaryInr.isNotEmpty)
        ? '${career.averageSalaryInr} (${career.averageSalaryUsd})'
        : 'Competitive entry-to-senior progression';
    final phaseOne = (career != null && career.roadmap.isNotEmpty)
        ? '${career.roadmap.first.phase}: ${career.roadmap.first.topics.take(3).join(", ")}'
        : 'Phase 1 Foundations: Core theory and 2 proof-of-work projects';

    return '''
Topic: Strategic Guidance for $target

Regarding: "$message"

Sub-Topic: Core Foundations & Entry Track
• Target Skills: $skills
• Degree & Exam Alignment: $degree
• Compensation Benchmark: $salary

Sub-Topic: Recommended First Milestone
1. Start immediately with $phaseOne
2. Spend 80% of study blocks building portfolio deliverables or solving exam mocks, and 20% watching passive lectures.
${profile != null && profile.stream.isNotEmpty ? '• Stream Context: Leverage your ${profile.stream} coursework directly inside applied projects.' : ''}
''';
  }
}
