import 'package:flutter_test/flutter_test.dart';
import 'package:clearpath_mobile/config/app_config.dart';
import 'package:clearpath_mobile/services/career_scoring_engine.dart';
import 'package:clearpath_mobile/services/local_data_repository.dart';
import 'package:clearpath_mobile/services/mentor_prompts.dart';
import 'package:clearpath_mobile/services/youtube_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalDataRepository repo;

  setUpAll(() async {
    repo = LocalDataRepository();
    await repo.loadAll();
  });

  group('Catalog & Data Integrity', () {
    test('loads all 82 careers and 36 traits matching keys 1:1', () {
      expect(repo.careers.length, 82);
      expect(repo.traitsBundle, isNotNull);
      expect(repo.traitsBundle!.traitCategories.length, 9);
      final traits =
          repo.traitsBundle!.traitCategories.expand((c) => c.traits).toList();
      expect(traits.length, 36);
      expect(repo.traitsBundle!.archetypePresets.length, 10);

      for (final t in traits) {
        expect(CareerScoringEngine.all36TraitKeys.contains(t.key), isTrue);
      }
      for (final c in repo.careers) {
        expect(c.editorial, isNotNull);
        expect(c.editorial!.resolvedCognitiveModels, isNotEmpty);
      }
    });

    test('every career resolves a valid direct YouTube watch URL', () {
      for (final career in repo.careers) {
        final resolved = YoutubeHelper.resolvePrimaryVideo(career: career);
        expect(
          resolved.watchUrl,
          startsWith('https://www.youtube.com/watch?v='),
        );
        expect(resolved.embedId.length, 11);
      }
    });
  });

  group('CareerScoringEngine Contrastive Domain Gating & Exact Key Parity', () {
    test('neutral 3/10 baseline caps output at <= 10 careers', () {
      final baseline = repo.traitsBundle!.neutralBaselineScores;
      final res = CareerScoringEngine.calculate(
        rawScores: baseline,
        catalog: repo.careers,
      );
      expect(res.topCareers.length, lessThanOrEqualTo(10));
      for (final match in res.topCareers) {
        expect(match.matchScore, inInclusiveRange(6, 99));
      }
    });

    test('exact Ai (capital A) & technology keys rank Tech & AI #1 and keep active average', () {
      final scores = Map<String, double>.from(
        repo.traitsBundle!.neutralBaselineScores,
      );
      scores['Ai'] = 10;
      scores['technology'] = 9;
      scores['logic'] = 9;

      final res = CareerScoringEngine.calculate(
        rawScores: scores,
        catalog: repo.careers,
      );
      expect(res.topCareers, isNotEmpty);
      expect(res.topCareers.first.category, 'Technology & AI');
      // Average over active (>3) traits only = (10+9+9)/3 = 9.3, not ~3.5
      expect(double.parse(res.averageScore), greaterThan(8.5));
      expect(res.dominantTrait.toLowerCase(), 'ai');
      expect(
        CareerScoringEngine.labelForTraitKey(
          res.dominantTrait,
          repo.traitsBundle,
        ),
        'Artificial Intelligence, LLMs & Data Science',
      );
    });

    test('exact medical & biotech_genomics keys rank Healthcare #1', () {
      final scores = Map<String, double>.from(
        repo.traitsBundle!.neutralBaselineScores,
      );
      scores['medical'] = 10;
      scores['biotech_genomics'] = 9;

      final res = CareerScoringEngine.calculate(
        rawScores: scores,
        catalog: repo.careers,
      );
      expect(res.topCareers, isNotEmpty);
      expect(res.topCareers.first.category, 'Healthcare & Life Sciences');
    });

    test('exact Avation & space_astro keys rank Aviation & Aerospace #1', () {
      final scores = Map<String, double>.from(
        repo.traitsBundle!.neutralBaselineScores,
      );
      scores['Avation'] = 10;
      scores['space_astro'] = 9;

      final res = CareerScoringEngine.calculate(
        rawScores: scores,
        catalog: repo.careers,
      );
      expect(res.topCareers, isNotEmpty);
      expect(res.topCareers.first.category, 'Aviation & Aerospace');
    });

    test('live hero preview uses Ai weight cleanly', () {
      final aiFocused = CareerScoringEngine.computeLiveHeroPreview(
        repo.careers,
        logic: 9,
        ai: 10,
        creativity: 3,
      );
      expect(aiFocused.length, 3);
      expect(aiFocused.first.career.category, 'Technology & AI');
    });
  });

  group('Kanban Stages & MentorPrompts & YouTube IDs', () {
    test('normalizes legacy and web Kanban stage keys cleanly', () {
      expect(AppConfig.normalizeStageKey('target'), 'target');
      expect(AppConfig.normalizeStageKey('prep'), 'prep');
      expect(AppConfig.normalizeStageKey('Preparing'), 'prep');
      expect(AppConfig.normalizeStageKey('Exploring'), 'saved');
    });

    test('updates suggested questions dynamically on career switch', () {
      final firstCareer = repo.careers.first;
      final medicalCareer = repo.careers.firstWhere(
        (c) => c.category == 'Healthcare & Life Sciences',
      );

      final q1 = MentorPrompts.getSuggestedQuestions(career: firstCareer);
      final q2 = MentorPrompts.getSuggestedQuestions(career: medicalCareer);
      final qGeneral = MentorPrompts.getSuggestedQuestions();

      expect(q1.length, 4);
      expect(q2.length, 4);
      expect(q1.first, contains(firstCareer.name));
      expect(q2.first, contains(medicalCareer.name));
      expect(q1.first, isNot(equals(q2.first)));
      expect(qGeneral.length, 4);
    });

    test('extracts 11-char YouTube ID across standard URL formats', () {
      expect(YoutubeHelper.extractYoutubeId('i_LwzRVP7bg'), 'i_LwzRVP7bg');
      expect(
        YoutubeHelper.extractYoutubeId(
          'https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=12s',
        ),
        'dQw4w9WgXcQ',
      );
      expect(
        YoutubeHelper.extractYoutubeId('https://youtu.be/dQw4w9WgXcQ'),
        'dQw4w9WgXcQ',
      );
      expect(
        YoutubeHelper.extractYoutubeId(
          'https://www.youtube.com/embed/dQw4w9WgXcQ',
        ),
        'dQw4w9WgXcQ',
      );
    });
  });
}
