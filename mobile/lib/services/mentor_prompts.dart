import '../models/career.dart';
import '../models/user_profile.dart';

/// Generates dynamic, career-specific suggested questions for the AI Career Advisor.
class MentorPrompts {
  MentorPrompts._();

  static List<String> getSuggestedQuestions({
    Career? career,
    List<CareerMatch> topAssessedCareers = const [],
  }) {
    if (career != null && career.name.isNotEmpty) {
      final skills = career.skills.isNotEmpty
          ? career.skills.take(3).join(', ')
          : career.category;
      final primaryEmployer = career.topEmployers.isNotEmpty
          ? career.topEmployers.first
          : 'top hiring organizations';
      final degreeNote =
          career.degreePath.isNotEmpty ? ' (${career.degreePath})' : '';
      final salaryNote = career.averageSalaryInr.isNotEmpty
          ? '${career.averageSalaryInr}${career.averageSalaryUsd.isNotEmpty ? ' / ${career.averageSalaryUsd}' : ''}'
          : 'India vs Global packages';
      final firstPhase = career.roadmap.isNotEmpty
          ? career.roadmap.first.phase
          : 'Phase 1 Foundations';
      final firstTopic = (career.roadmap.isNotEmpty &&
              career.roadmap.first.topics.isNotEmpty)
          ? career.roadmap.first.topics.first
          : 'core practical projects';

      return [
        'What skills matter most for ${career.name} ($skills)?',
        'Which degree or entrance exam path works best for ${career.name}$degreeNote?',
        'What is the salary progression ($salaryNote) and hiring bar at $primaryEmployer?',
        'How should I start "$firstPhase" ($firstTopic) with beginner projects for ${career.name}?',
      ];
    }

    final topMatch =
        topAssessedCareers.isNotEmpty ? topAssessedCareers.first : null;

    return [
      topMatch != null
          ? 'How do I build a step-by-step roadmap for my #1 match: ${topMatch.name}?'
          : 'Which high-growth tech and AI careers suit analytical problem solvers?',
      'How can I prepare for UPSC, RBI, or GATE/PSU exams alongside my college degree?',
      'What is the difference in skills and salaries between Data Science and Software Engineering?',
      'Which portfolio projects and internships matter most before campus placements?',
    ];
  }
}
