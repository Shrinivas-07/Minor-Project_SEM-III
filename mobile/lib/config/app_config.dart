/// Central runtime configuration for ClearPath Mobile.
class AppConfig {
  AppConfig._();

  static const String appName = 'ClearPath';
  static const String appSubtitle = 'Career Discovery & Aptitude Engine';
  static const String webAppUrl = 'https://sahichayan.vercel.app';
  static const String apiBaseUrl = 'https://sahichayan.onrender.com';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Storage keys matching the web app conventions
  static const String keyToken = 'clearpath_auth_token';
  static const String keyUser = 'clearpath_user_profile';
  static const String keyAssessment = 'clearpath_last_assessment';
  static const String keySavedCareers = 'clearpath_saved_careers';
  static const String keyCareerStages = 'clearpath_career_stages';
  static const String keyMilestones = 'clearpath_workspace_milestones';
  static const String keyScratchpad = 'clearpath_workspace_scratchpad';
  static const String keyRoadmapProgressPrefix = 'clearpath_roadmap_progress_';
  static const String keyTargetYear = 'clearpath_target_year';

  /// Kanban pipeline stages matching web DashboardPage.jsx 1:1.
  static const List<({String key, String label, String emoji})> kanbanStages = [
    (key: 'target', label: 'Target Tracks', emoji: '🎯'),
    (key: 'prep', label: 'In Preparation', emoji: '📚'),
    (key: 'ready', label: 'Ready to Apply', emoji: '💼'),
    (key: 'saved', label: 'Bookmarked', emoji: '⭐'),
  ];

  /// Maps legacy/mobile stage names to canonical web Kanban keys.
  static String normalizeStageKey(String? raw) {
    switch (raw) {
      case 'target':
      case 'Applied / Shortlisted':
        return 'target';
      case 'prep':
      case 'Preparing':
        return 'prep';
      case 'ready':
        return 'ready';
      case 'saved':
      case 'Exploring':
      default:
        return 'saved';
    }
  }

  static const List<Map<String, String>> defaultMilestones = [
    {
      'id': 'm1',
      'text': 'Complete 36-Trait Psychometric Assessment',
      'done': 'true',
    },
    {
      'id': 'm2',
      'text': 'Pin 2 Top Specialization Tracks to Target Board',
      'done': 'true',
    },
    {
      'id': 'm3',
      'text': 'Audit Phase 1 Foundational OpenCourseWare module',
      'done': 'false',
    },
    {
      'id': 'm4',
      'text': 'Build & Deploy first public GitHub repository portfolio',
      'done': 'false',
    },
    {
      'id': 'm5',
      'text':
          'Draft ATS-Optimized Resume using ClearPath compensation metrics',
      'done': 'false',
    },
    {
      'id': 'm6',
      'text': 'Schedule AI Mentorship mock technical evaluation',
      'done': 'false',
    },
  ];

  static const String defaultScratchpadNote =
      "• Target Goal: Clear Tier-1 Quant / AI residency by Fall 2027\n"
      "• Recommended Books: 'Designing Data-Intensive Applications'\n"
      "• Interview Checklist: Review dynamic programming and system design trade-offs.";

  static const List<({String label, String url})> avatarPresets = [
    (
      label: 'Scholar 1',
      url:
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=250&auto=format&fit=crop&q=80',
    ),
    (
      label: 'Scholar 2',
      url:
          'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=250&auto=format&fit=crop&q=80',
    ),
    (
      label: 'Scholar 3',
      url:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=250&auto=format&fit=crop&q=80',
    ),
    (
      label: 'Scholar 4',
      url:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=250&auto=format&fit=crop&q=80',
    ),
    (
      label: 'Scholar 5',
      url:
          'https://images.unsplash.com/photo-1501196354995-cbb51c65aaea?w=250&auto=format&fit=crop&q=80',
    ),
    (
      label: 'Scholar 6',
      url:
          'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=250&auto=format&fit=crop&q=80',
    ),
  ];
}
