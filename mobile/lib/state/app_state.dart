import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/career.dart';
import '../models/resource_item.dart';
import '../models/trait.dart';
import '../models/user_profile.dart';
import '../services/api_service.dart';
import '../services/career_scoring_engine.dart';
import '../services/local_data_repository.dart';
import '../services/local_storage_service.dart';

/// Central reactive state coordinating auth session, psychometric results,
/// saved bookmarks, Kanban pipeline, checklists, scratchpad, and AI chat.
class AppState extends ChangeNotifier {
  AppState({
    required this.repository,
    required this.storage,
    ApiService? apiService,
  }) {
    _api = apiService ?? ApiService(tokenGetter: () => _token);
  }

  final LocalDataRepository repository;
  final LocalStorageService storage;
  late final ApiService _api;

  ApiService get api => _api;

  bool _initialized = false;
  bool get initialized => _initialized;

  bool _backendHealthy = true;
  bool get backendHealthy => _backendHealthy;

  String? _token;
  UserProfile? _user;
  AssessmentResult? _lastAssessment;
  List<SavedCareerItem> _savedCareers = const [];
  Map<String, String> _careerStages = const {};
  List<WorkspaceMilestone> _milestones = const [];
  String _scratchpad = '';
  List<ResourceItem> _allResources = const [];

  String? _advisorFocusCareerId;
  int _activeTabIndex = 0;
  int _advisorOpenNonce = 0;

  String? get token => _token;
  UserProfile? get user => _user;
  bool get isAuthenticated => _user != null;
  AssessmentResult? get lastAssessment => _lastAssessment;
  List<SavedCareerItem> get savedCareers => _savedCareers;
  Map<String, String> get careerStages => _careerStages;
  List<WorkspaceMilestone> get milestones => _milestones;
  String get scratchpad => _scratchpad;
  List<ResourceItem> get allResources => _allResources;
  String? get advisorFocusCareerId => _advisorFocusCareerId;
  int get activeTabIndex => _activeTabIndex;
  int get advisorOpenNonce => _advisorOpenNonce;

  List<Career> get careers => repository.careers;
  TraitsBundle? get traitsBundle => repository.traitsBundle;
  List<DegreeCategory> get degreeCategories => repository.degreeCategories;

  CareerMatch _hydrateMatch(CareerMatch match) {
    final c = repository.findCareerById(match.id);
    if (c == null) return match;
    return CareerMatch(
      id: c.id,
      name: c.name,
      category: c.category,
      matchScore: match.matchScore,
      tagline: c.tagline,
      description: c.description,
      averageSalaryInr: c.averageSalaryInr,
      averageSalaryUsd: c.averageSalaryUsd,
      growthRate: c.growthRate,
      skills: match.skills.length >= c.skills.length ? match.skills : c.skills,
      degreePath: c.degreePath,
      workStyle: c.workStyle,
      topEmployers: c.topEmployers,
    );
  }

  AssessmentResult _hydrateResult(AssessmentResult res) {
    return AssessmentResult(
      topCareers: res.topCareers.map(_hydrateMatch).take(10).toList(),
      dominantTrait: res.dominantTrait,
      averageScore: res.averageScore,
      completedAt: res.completedAt,
      scores: res.scores,
    );
  }

  Future<void> bootstrap({bool skipRemoteSync = false}) async {
    await repository.loadAll();
    _allResources = repository.buildAllResources();
    _token = storage.getToken();
    _user = storage.getUserProfile();
    final rawAssess = storage.getLastAssessment();
    _lastAssessment = rawAssess != null ? _hydrateResult(rawAssess) : null;
    _savedCareers = storage.getSavedCareers();
    _careerStages = storage.getCareerStages().map(
          (k, v) => MapEntry(k, AppConfig.normalizeStageKey(v)),
        );
    _milestones = storage.getMilestones();
    _scratchpad = storage.getScratchpad();
    _initialized = true;
    notifyListeners();

    if (!skipRemoteSync) {
      _refreshRemoteState();
    }
  }

  Future<void> _refreshRemoteState() async {
    _backendHealthy = await _api.checkHealth();
    final uid = _user?.id ?? '';
    if (uid.isNotEmpty) {
      try {
        final remoteSaved = await _api.getSavedCareers(uid);
        if (remoteSaved.isNotEmpty) {
          final mergedMap = <String, SavedCareerItem>{};
          for (final item in remoteSaved) {
            if (item.careerId.isNotEmpty) mergedMap[item.careerId] = item;
          }
          for (final local in _savedCareers) {
            if (local.careerId.isNotEmpty &&
                !mergedMap.containsKey(local.careerId)) {
              mergedMap[local.careerId] = local;
            }
          }
          _savedCareers = mergedMap.values.toList();
          await storage.setSavedCareers(_savedCareers);
        } else if (_savedCareers.isNotEmpty) {
          for (final local in _savedCareers) {
            final c = repository.findCareerById(local.careerId);
            if (c != null) {
              _api
                  .toggleSaveCareerRemote(
                    userId: uid,
                    career: c,
                    matchScore: local.matchScore,
                  )
                  .catchError((_) {});
            }
          }
        }
      } catch (_) {}

      try {
        final remoteAssess = await _api.getLatestUserAssessment(uid);
        if (remoteAssess != null && remoteAssess.topCareers.isNotEmpty) {
          _lastAssessment = _hydrateResult(remoteAssess);
          await storage.setLastAssessment(_lastAssessment);
        }
      } catch (_) {}
    }
    notifyListeners();
  }

  void setTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  void openAdvisorWithCareer(String? careerId) {
    _advisorFocusCareerId = careerId;
    _advisorOpenNonce++;
    notifyListeners();
  }

  void setAdvisorFocusCareerId(String? careerId) {
    _advisorFocusCareerId = careerId;
    notifyListeners();
  }

  // ==================== AUTHENTICATION ====================

  Future<OtpSendResult> sendOtp({
    required String email,
    String fullName = '',
    String purpose = 'registration',
  }) {
    return _api.sendOtp(email: email, fullName: fullName, purpose: purpose);
  }

  Future<void> verifyOtp({
    required String email,
    required String otp,
    String purpose = 'registration',
  }) {
    return _api.verifyOtp(email: email, otp: otp, purpose: purpose);
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final res = await _api.login(email: email, password: password);
    _token = res.token;
    _user = res.profile;
    await storage.setToken(_token);
    await storage.setUserProfile(_user);
    notifyListeners();
    await _refreshRemoteState();
  }

  Future<void> register({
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
    final res = await _api.register(
      email: email,
      password: password,
      fullName: fullName,
      otp: otp,
      stream: stream,
      educationLevel: educationLevel,
      college: college,
      targetYear: targetYear,
      bio: bio,
    );
    _token = res.token;
    _user = res.profile;
    await storage.setToken(_token);
    await storage.setUserProfile(_user);
    notifyListeners();
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) {
    return _api.resetPassword(
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    await storage.setToken(null);
    await storage.setUserProfile(null);
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile updated) async {
    _user = updated;
    await storage.setUserProfile(updated);
    notifyListeners();
    if (updated.id.isNotEmpty) {
      try {
        final synced = await _api.syncProfile(updated);
        _user = synced;
        await storage.setUserProfile(synced);
        notifyListeners();
      } catch (_) {}
    }
  }

  // ==================== ASSESSMENT ENGINE ====================

  Future<AssessmentResult> submitAssessment(Map<String, double> scores) async {
    final res = await _api.calculateAssessment(
      scores: scores,
      catalog: repository.careers,
      userId: _user?.id,
    );
    _lastAssessment = _hydrateResult(res);
    await storage.setLastAssessment(_lastAssessment);
    notifyListeners();
    return _lastAssessment!;
  }

  int? matchScoreForCareer(String careerId) {
    final top = _lastAssessment?.topCareers;
    if (top == null) return null;
    for (final m in top) {
      if (m.id == careerId) return m.matchScore;
    }
    return null;
  }

  // ==================== BOOKMARKS & PIPELINE ====================

  bool isCareerSaved(String careerId) {
    return _savedCareers.any((c) => c.careerId == careerId);
  }

  Future<bool> toggleSaveCareer(Career career, {int? overrideScore}) async {
    final currentlySaved = isCareerSaved(career.id);
    if (currentlySaved) {
      _savedCareers =
          _savedCareers.where((c) => c.careerId != career.id).toList();
    } else {
      final score = overrideScore ?? matchScoreForCareer(career.id) ?? 0;
      _savedCareers = [
        SavedCareerItem(
          careerId: career.id,
          careerName: career.name,
          category: career.category,
          matchScore: score,
          savedAt: DateTime.now().toIso8601String(),
        ),
        ..._savedCareers,
      ];
    }
    await storage.setSavedCareers(_savedCareers);
    notifyListeners();

    if (_user != null && _user!.id.isNotEmpty) {
      try {
        await _api.toggleSaveCareerRemote(
          userId: _user!.id,
          career: career,
          matchScore: overrideScore ?? matchScoreForCareer(career.id) ?? 0,
        );
      } catch (_) {}
    }
    return !currentlySaved;
  }

  Future<bool> toggleSaveById(String careerId, {int? overrideScore}) async {
    final career = repository.findCareerById(careerId);
    if (career != null) {
      return toggleSaveCareer(career, overrideScore: overrideScore);
    }
    _savedCareers =
        _savedCareers.where((c) => c.careerId != careerId).toList();
    await storage.setSavedCareers(_savedCareers);
    notifyListeners();
    return false;
  }

  String stageForCareer(String careerId) {
    return AppConfig.normalizeStageKey(_careerStages[careerId]);
  }

  Future<void> setCareerStage(String careerId, String stage) async {
    _careerStages = {
      ..._careerStages,
      careerId: AppConfig.normalizeStageKey(stage),
    };
    await storage.setCareerStages(_careerStages);
    notifyListeners();
  }

  // ==================== WORKSPACE CHECKLIST & SCRATCHPAD ====================

  Future<bool> toggleMilestone(String id) async {
    _milestones = _milestones
        .map((m) => m.id == id ? m.copyWith(done: !m.done) : m)
        .toList();
    await storage.setMilestones(_milestones);
    notifyListeners();
    return _milestones.isNotEmpty && _milestones.every((m) => m.done);
  }

  Future<void> addMilestone(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _milestones = [
      ..._milestones,
      WorkspaceMilestone(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        text: trimmed,
        done: false,
      ),
    ];
    await storage.setMilestones(_milestones);
    notifyListeners();
  }

  Future<void> removeMilestone(String id) async {
    _milestones = _milestones.where((m) => m.id != id).toList();
    await storage.setMilestones(_milestones);
    notifyListeners();
  }

  Future<void> updateScratchpad(String text) async {
    _scratchpad = text;
    await storage.setScratchpad(text);
    notifyListeners();
  }

  // ==================== ROADMAP CHECKLIST PER CAREER ====================

  List<String> completedTopicsForCareer(String careerId) {
    return storage.getCompletedRoadmapTopics(careerId);
  }

  Future<List<String>> toggleRoadmapTopic(String careerId, String topic) async {
    final current = List<String>.from(storage.getCompletedRoadmapTopics(careerId));
    if (current.contains(topic)) {
      current.remove(topic);
    } else {
      current.add(topic);
    }
    await storage.setCompletedRoadmapTopics(careerId, current);
    notifyListeners();
    return current;
  }

  // ==================== AI MENTOR ====================

  Future<String> askAdvisor({
    required String message,
    Career? careerContext,
    List<ChatMessage> history = const [],
  }) {
    return _api.chatWithMentor(
      message: message,
      careerContext: careerContext,
      userProfile: _user,
      history: history,
    );
  }

  List<LiveHeroPreviewItem> heroPreview({
    required int logic,
    required int ai,
    required int creativity,
  }) {
    return CareerScoringEngine.computeLiveHeroPreview(
      repository.careers,
      logic: logic,
      ai: ai,
      creativity: creativity,
    );
  }
}

/// InheritedNotifier binding [AppState] to the widget tree cleanly.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }
}
