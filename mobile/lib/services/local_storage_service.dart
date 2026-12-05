import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/user_profile.dart';

/// Persistent device storage wrapper built atop SharedPreferences.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  String? getToken() => _prefs.getString(AppConfig.keyToken);

  Future<void> setToken(String? token) async {
    if (token == null || token.isEmpty) {
      await _prefs.remove(AppConfig.keyToken);
    } else {
      await _prefs.setString(AppConfig.keyToken, token);
    }
  }

  UserProfile? getUserProfile() {
    final raw = _prefs.getString(AppConfig.keyUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map) {
        return UserProfile.fromJson(Map<String, dynamic>.from(map));
      }
    } catch (_) {}
    return null;
  }

  Future<void> setUserProfile(UserProfile? profile) async {
    if (profile == null) {
      await _prefs.remove(AppConfig.keyUser);
    } else {
      await _prefs.setString(AppConfig.keyUser, jsonEncode(profile.toJson()));
    }
  }

  AssessmentResult? getLastAssessment() {
    final raw = _prefs.getString(AppConfig.keyAssessment);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map) {
        return AssessmentResult.fromJson(Map<String, dynamic>.from(map));
      }
    } catch (_) {}
    return null;
  }

  Future<void> setLastAssessment(AssessmentResult? result) async {
    if (result == null) {
      await _prefs.remove(AppConfig.keyAssessment);
    } else {
      await _prefs.setString(
        AppConfig.keyAssessment,
        jsonEncode(result.toJson()),
      );
    }
  }

  List<SavedCareerItem> getSavedCareers() {
    final raw = _prefs.getString(AppConfig.keySavedCareers);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is List) {
        return list
            .whereType<Map>()
            .map((e) => SavedCareerItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<void> setSavedCareers(List<SavedCareerItem> items) async {
    await _prefs.setString(
      AppConfig.keySavedCareers,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Map<String, String> getCareerStages() {
    final raw = _prefs.getString(AppConfig.keyCareerStages);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final map = jsonDecode(raw);
      if (map is Map) {
        return map.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return const {};
  }

  Future<void> setCareerStages(Map<String, String> stages) async {
    await _prefs.setString(AppConfig.keyCareerStages, jsonEncode(stages));
  }

  List<WorkspaceMilestone> getMilestones() {
    final raw = _prefs.getString(AppConfig.keyMilestones);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw);
        if (list is List) {
          return list
              .whereType<Map>()
              .map(
                (e) => WorkspaceMilestone.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList();
        }
      } catch (_) {}
    }
    return AppConfig.defaultMilestones
        .map((m) => WorkspaceMilestone.fromJson(m))
        .toList();
  }

  Future<void> setMilestones(List<WorkspaceMilestone> list) async {
    await _prefs.setString(
      AppConfig.keyMilestones,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  String getScratchpad() {
    if (_prefs.containsKey(AppConfig.keyScratchpad)) {
      return _prefs.getString(AppConfig.keyScratchpad) ?? '';
    }
    return AppConfig.defaultScratchpadNote;
  }

  Future<void> setScratchpad(String text) async {
    await _prefs.setString(AppConfig.keyScratchpad, text);
  }

  List<String> getCompletedRoadmapTopics(String careerId) {
    return _prefs.getStringList(
          '${AppConfig.keyRoadmapProgressPrefix}$careerId',
        ) ??
        const [];
  }

  Future<void> setCompletedRoadmapTopics(
    String careerId,
    List<String> topics,
  ) async {
    await _prefs.setStringList(
      '${AppConfig.keyRoadmapProgressPrefix}$careerId',
      topics,
    );
  }
}
