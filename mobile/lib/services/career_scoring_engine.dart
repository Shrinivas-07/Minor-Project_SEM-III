import 'dart:math' as math;
import '../models/career.dart';
import '../models/trait.dart';
import '../models/user_profile.dart';

class _AnchorPair {
  const _AnchorPair(this.weight, this.userVal);
  final double weight;
  final double userVal;
}

class _RankedEntry {
  const _RankedEntry(this.match, this.anchorAvg);
  final CareerMatch match;
  final double anchorAvg;
}

class LiveHeroPreviewItem {
  const LiveHeroPreviewItem({required this.career, required this.fitPercent});
  final Career career;
  final int fitPercent;
}

/// Exact 1:1 Dart implementation of ClearPath's 36-dimension contrastive,
/// industry-wise domain-gated aptitude scoring engine (matching client/src/services/api.js).
class CareerScoringEngine {
  CareerScoringEngine._();

  static const Set<String> coreTemperamentKeys = {
    'logic',
    'building',
    'communication',
    'leadership',
  };

  /// Exact 36 trait keys matching traits.json & careers.json.
  static const List<String> all36TraitKeys = [
    'logic',
    'building',
    'communication',
    'leadership',
    'technology',
    'Ai',
    'cyber_quantum',
    'spatial_gaming',
    'mechanical_auto',
    'electrical_vlsi',
    'civil_arch',
    'chemical_materials',
    'Avation',
    'space_astro',
    'marine_ocean',
    'drones_mobility',
    'government',
    'defence_security',
    'law_judiciary',
    'public_finance_govt',
    'medical',
    'biotech_genomics',
    'neuro_psych',
    'forensic_allied',
    'finance',
    'quant_actuarial',
    'accounting_audit',
    'product_strategy',
    'creativity',
    'film_audio',
    'content',
    'fashion_luxury',
    'agriculture_forest',
    'nature',
    'sports',
    'teaching',
  ];

  static double _getTraitScore(
    Map<String, double> lowerSafeScores,
    String key,
  ) {
    final lower = key.toLowerCase();
    final direct = lowerSafeScores[lower];
    if (direct != null) return direct;

    if ((lower == 'law_judiciary' || lower == 'public_finance_govt') &&
        lowerSafeScores['government'] != null) {
      return lowerSafeScores['government']!;
    }
    if ((lower == 'law_judiciary' || lower == 'public_finance_govt') &&
        lowerSafeScores['administration'] != null) {
      return lowerSafeScores['administration']!;
    }
    if (lower == 'neuro_psych' && lowerSafeScores['helping'] != null) {
      return lowerSafeScores['helping']!;
    }
    return 3.0;
  }

  /// Resolves human-readable trait label from key (handling lowercase/exact case).
  static String labelForTraitKey(String? rawKey, TraitsBundle? bundle) {
    if (rawKey == null || rawKey.trim().isEmpty) return 'Balanced Explorer';
    final lower = rawKey.trim().toLowerCase();
    if (bundle != null) {
      for (final cat in bundle.traitCategories) {
        for (final t in cat.traits) {
          if (t.key.toLowerCase() == lower) {
            return t.label;
          }
        }
      }
    }
    return rawKey;
  }

  /// Calculates strict Top-10 domain-gated career recommendations across the catalog.
  static AssessmentResult calculate({
    required Map<String, double> rawScores,
    required List<Career> catalog,
  }) {
    // Store case-insensitively during math, preserving canonical keys cleanly.
    final lowerScores = <String, double>{};
    final originalScores = <String, double>{};
    for (final key in all36TraitKeys) {
      lowerScores[key.toLowerCase()] = 3.0;
      originalScores[key] = 3.0;
    }

    rawScores.forEach((key, val) {
      final clamped = val.clamp(1.0, 10.0);
      lowerScores[key.toLowerCase()] = clamped;
      originalScores[key] = clamped;
    });

    double peakIndustryInterest = 3.0;
    lowerScores.forEach((lowerKey, val) {
      if (!coreTemperamentKeys.contains(lowerKey) && val > peakIndustryInterest) {
        peakIndustryInterest = val;
      }
    });

    final ranked = <_RankedEntry>[];

    for (final career in catalog) {
      if (career.weights.isEmpty) {
        ranked.add(
          _RankedEntry(
            CareerMatch(
              id: career.id,
              name: career.name,
              category: career.category,
              matchScore: 40,
              tagline: career.tagline,
              description: career.description,
              averageSalaryInr: career.averageSalaryInr,
              averageSalaryUsd: career.averageSalaryUsd,
              growthRate: career.growthRate,
              skills: career.skills,
              degreePath: career.degreePath,
              workStyle: career.workStyle,
              topEmployers: career.topEmployers,
            ),
            4.0,
          ),
        );
        continue;
      }

      double weightedSum = 0.0;
      double maxPossible = 0.0;
      final anchors = <_AnchorPair>[];

      career.weights.forEach((traitKey, weightVal) {
        final w = weightVal <= 0 ? 1.0 : weightVal;
        final userVal = _getTraitScore(lowerScores, traitKey);
        weightedSum += userVal * w;
        maxPossible += 10.0 * w;

        if (!coreTemperamentKeys.contains(traitKey.toLowerCase())) {
          anchors.add(_AnchorPair(w, userVal));
        }
      });

      final weightedBase = maxPossible > 0 ? weightedSum / maxPossible : 0.4;

      final anchorList = anchors.isNotEmpty
          ? anchors
          : career.weights.entries
              .map(
                (e) => _AnchorPair(
                  e.value <= 0 ? 1.0 : e.value,
                  _getTraitScore(lowerScores, e.key),
                ),
              )
              .toList();

      double topW = 0.0;
      for (final pair in anchorList) {
        if (pair.weight > topW) topW = pair.weight;
      }

      final anchorThreshold = math.max(9.0, topW - 1.0);
      var definingAnchors =
          anchorList.where((p) => p.weight >= anchorThreshold).toList();
      if (definingAnchors.isEmpty) {
        definingAnchors = anchorList;
      }

      double anchorWeightedSum = 0.0;
      double anchorWeightTotal = 0.0;
      double anchorTopRating = 1.0;

      for (final pair in definingAnchors) {
        anchorWeightedSum += pair.userVal * pair.weight;
        anchorWeightTotal += pair.weight;
        if (pair.userVal > anchorTopRating) {
          anchorTopRating = pair.userVal;
        }
      }

      final anchorAvg =
          anchorWeightTotal > 0 ? anchorWeightedSum / anchorWeightTotal : 5.0;

      final effectiveAnchor =
          ((math.max(0.0, anchorTopRating - 1.0) / 9.0) * 0.65) +
              ((math.max(0.0, anchorAvg - 1.0) / 9.0) * 0.35);

      final isMismatchedDomain = peakIndustryInterest >= 6.0 &&
          anchorTopRating < (peakIndustryInterest - 2.5) &&
          anchorTopRating <= 5.5;

      final gateExponent = isMismatchedDomain ? 2.5 : 1.25;
      final gateMultiplier = math.pow(effectiveAnchor, gateExponent).toDouble();

      final combined = (weightedBase * 0.42) + (effectiveAnchor * 0.58);
      final gatedScore = combined * (0.12 + (0.88 * gateMultiplier));
      final matchScore = (gatedScore * 100.0).round().clamp(6, 99);

      ranked.add(
        _RankedEntry(
          CareerMatch(
            id: career.id,
            name: career.name,
            category: career.category,
            matchScore: matchScore,
            tagline: career.tagline,
            description: career.description,
            averageSalaryInr: career.averageSalaryInr,
            averageSalaryUsd: career.averageSalaryUsd,
            growthRate: career.growthRate,
            skills: career.skills,
            degreePath: career.degreePath,
            workStyle: career.workStyle,
            topEmployers: career.topEmployers,
          ),
          anchorAvg,
        ),
      );
    }

    ranked.sort((a, b) {
      final scoreCmp = b.match.matchScore.compareTo(a.match.matchScore);
      if (scoreCmp != 0) return scoreCmp;
      return b.anchorAvg.compareTo(a.anchorAvg);
    });

    final meaningfulMatches =
        ranked.where((e) => e.match.matchScore >= 38).toList();
    final finalSlice =
        (meaningfulMatches.length >= 3 ? meaningfulMatches : ranked)
            .take(10)
            .map((e) => e.match)
            .toList();

    // Dominant trait excludes core temperament unless only core traits exist, matching api.js.
    final entries = lowerScores.entries.toList();
    final industryEntries =
        entries.where((e) => !coreTemperamentKeys.contains(e.key)).toList();
    final searchPool = industryEntries.isNotEmpty ? industryEntries : entries;
    searchPool.sort((a, b) => b.value.compareTo(a.value));
    final dominantTrait =
        searchPool.isNotEmpty ? searchPool.first.key : 'Balanced Explorer';

    // Average over active (>3) ratings matching web api.js & AssessmentPage.jsx.
    final activeEntries = entries.where((e) => e.value > 3.0).toList();
    final avgPool = activeEntries.isNotEmpty ? activeEntries : entries;
    final sumScores = avgPool.fold<double>(0.0, (a, e) => a + e.value);
    final averageScore =
        avgPool.isNotEmpty ? (sumScores / avgPool.length).toStringAsFixed(1) : '3.0';

    return AssessmentResult(
      topCareers: finalSlice,
      dominantTrait: dominantTrait,
      averageScore: averageScore,
      completedAt: DateTime.now().toIso8601String(),
      scores: originalScores,
    );
  }

  /// Live 3-slider hero preview matching web LandingPage simulator (handles 'Ai' cleanly).
  static List<LiveHeroPreviewItem> computeLiveHeroPreview(
    List<Career> catalog, {
    required int logic,
    required int ai,
    required int creativity,
  }) {
    final items = catalog.map((c) {
      double score = 0.0;
      double max = 0.0;

      final wLogic = c.weights['logic'] ?? 0.0;
      if (wLogic > 0) {
        score += (logic / 10.0) * wLogic;
        max += wLogic;
      }

      final wAi = (c.weights['Ai'] ?? c.weights['ai'] ?? 0.0) +
          (c.weights['technology'] ?? 0.0);
      if (wAi > 0) {
        score += (ai / 10.0) * wAi;
        max += wAi;
      }

      final wCreativity = c.weights['creativity'] ?? 0.0;
      if (wCreativity > 0) {
        score += (creativity / 10.0) * wCreativity;
        max += wCreativity;
      }

      final pct = max == 0 ? 75 : ((score / max) * 100).round().clamp(5, 99);
      return LiveHeroPreviewItem(career: c, fitPercent: pct);
    }).toList();

    items.sort((a, b) => b.fitPercent.compareTo(a.fitPercent));
    return items.take(3).toList();
  }
}
