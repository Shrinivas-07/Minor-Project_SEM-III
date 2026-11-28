/**
 * Generates dynamic, career-specific suggested questions for both the
 * AiMentorDrawer and the full-page MentorPage Advisor.
 */
export function getCareerSuggestedQuestions(career = null, topAssessedCareers = []) {
  if (career && career.name) {
    const skills = Array.isArray(career.skills) && career.skills.length > 0
      ? career.skills.slice(0, 3).join(', ')
      : career.category;
    const primaryEmployer = Array.isArray(career.topEmployers) && career.topEmployers.length > 0
      ? career.topEmployers[0]
      : 'top hiring organizations';
    const degreeNote = career.degreePath ? ` (${career.degreePath})` : '';
    const salaryNote = career.averageSalaryInr
      ? `${career.averageSalaryInr}${career.averageSalaryUsd ? ` / ${career.averageSalaryUsd}` : ''}`
      : 'India vs Global packages';
    const firstPhase = career.roadmap?.[0]?.phase || 'Phase 1 Foundations';
    const firstTopic = career.roadmap?.[0]?.topics?.[0] || 'core practical projects';

    return [
      `What skills matter most for ${career.name} (${skills})?`,
      `Which degree or entrance exam path works best for ${career.name}${degreeNote}?`,
      `What is the salary progression (${salaryNote}) and hiring bar at ${primaryEmployer}?`,
      `How should I start "${firstPhase}" (${firstTopic}) with beginner projects for ${career.name}?`,
    ];
  }

  const topMatch = Array.isArray(topAssessedCareers) && topAssessedCareers.length > 0
    ? topAssessedCareers[0]
    : null;

  return [
    topMatch
      ? `How do I build a step-by-step roadmap for my #1 match: ${topMatch.name}?`
      : 'Which high-growth tech and AI careers suit analytical problem solvers?',
    'How can I prepare for UPSC, RBI, or GATE/PSU exams alongside my college degree?',
    'What is the difference in skills and salaries between Data Science and Software Engineering?',
    'Which portfolio projects and internships matter most before campus placements?',
  ];
}
