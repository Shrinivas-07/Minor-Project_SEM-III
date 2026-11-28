/**
 * Intelligent Assessment Scoring & Career Matching Service (Server)
 * Uses Domain-Gated Contrastive Scoring across 36 Industry & Temperament Dimensions
 * Strictly returns the Top 10 matching careers aligned to the student's active interests.
 */

const defaultCareers = require('../data/defaultCareers');
const supabase = require('../config/supabase');
const { isValidUUID, normalizeCareer } = require('../utils/validators');

const CORE_TEMPERAMENT_KEYS = new Set(['logic', 'building', 'communication', 'leadership']);

function buildNormalizedLookup(scores) {
  const safeScores = {};
  Object.entries(scores || {}).forEach(([k, v]) => {
    const num = Number(v);
    if (!isNaN(num)) {
      safeScores[k.toLowerCase()] = Math.max(1, Math.min(10, num));
    }
  });

  // Neutral low baseline (3/10) ensures untouched traits never pollute unrelated industries
  const getVal = (key) => {
    const lower = key.toLowerCase();
    if (safeScores[lower] !== undefined) return safeScores[lower];
    if ((lower === 'law_judiciary' || lower === 'public_finance_govt') && safeScores['administration'] !== undefined) {
      return safeScores['administration'];
    }
    if (lower === 'neuro_psych' && safeScores['helping'] !== undefined) {
      return safeScores['helping'];
    }
    return 3;
  };

  // Detect student's peak industry rating so we can decisively penalize completely unrelated domains
  let peakIndustryInterest = 3;
  Object.entries(safeScores).forEach(([k, val]) => {
    if (!CORE_TEMPERAMENT_KEYS.has(k) && val > peakIndustryInterest) {
      peakIndustryInterest = val;
    }
  });

  return { safeScores, getVal, peakIndustryInterest };
}

class AssessmentService {
  /**
   * Calculates Top 10 strictly domain-matched career pathways from 1-10 trait scores
   */
  calculate(scores, userId = null) {
    if (!scores || typeof scores !== 'object') {
      throw new Error('Valid scores dictionary is required.');
    }

    const normalizedCareers = defaultCareers.map(normalizeCareer);
    const { safeScores, getVal, peakIndustryInterest } = buildNormalizedLookup(scores);

    const recommendations = normalizedCareers
      .map((career) => {
        const weights = career.weights || {};
        const entries = Object.entries(weights);

        if (entries.length === 0) {
          return { ...career, skills: career.skills || [], matchScore: 40 };
        }

        let earnedWeighted = 0;
        let maxWeighted = 0;
        const industryPairs = [];

        entries.forEach(([key, rawW]) => {
          const w = Number(rawW) || 1;
          const u = getVal(key);
          earnedWeighted += u * w;
          maxWeighted += 10 * w;
          if (!CORE_TEMPERAMENT_KEYS.has(key.toLowerCase())) {
            industryPairs.push({ key, w, u });
          }
        });

        const weightedBase = maxWeighted > 0 ? earnedWeighted / maxWeighted : 0.4;

        // Evaluate defining industry anchors (highest weighted domain traits for this career)
        const anchors = industryPairs.length > 0 ? industryPairs : entries.map(([key, rawW]) => ({ key, w: Number(rawW) || 1, u: getVal(key) }));
        const topW = Math.max(...anchors.map((a) => a.w));
        const definingAnchors = anchors.filter((a) => a.w >= Math.max(9, topW - 1));

        let anchorWeightedSum = 0;
        let anchorWeightTotal = 0;
        let anchorTopRating = 1;

        definingAnchors.forEach((a) => {
          anchorWeightedSum += a.u * a.w;
          anchorWeightTotal += a.w;
          if (a.u > anchorTopRating) anchorTopRating = a.u;
        });

        const anchorAvg = anchorWeightTotal > 0 ? anchorWeightedSum / anchorWeightTotal : 5;
        const anchorTopNorm = Math.max(0, (anchorTopRating - 1) / 9);
        const anchorAvgNorm = Math.max(0, (anchorAvg - 1) / 9);
        const effectiveAnchor = anchorTopNorm * 0.65 + anchorAvgNorm * 0.35;

        // Non-linear domain gate: sharply suppresses unrelated domains when student has clear interests elsewhere
        const isMismatchedDomain =
          peakIndustryInterest >= 6 && anchorTopRating < peakIndustryInterest - 2.5 && anchorTopRating <= 5.5;
        const gateMultiplier = Math.pow(effectiveAnchor, isMismatchedDomain ? 2.5 : 1.25);

        const combined = weightedBase * 0.42 + effectiveAnchor * 0.58;
        const gatedScore = combined * (0.12 + 0.88 * gateMultiplier);
        const matchPercentage = Math.max(6, Math.min(99, Math.round(gatedScore * 100)));

        return {
          ...career,
          skills: career.skills || [],
          matchScore: matchPercentage,
          _anchorAvg: anchorAvg,
        };
      })
      .sort((a, b) => {
        if (b.matchScore !== a.matchScore) return b.matchScore - a.matchScore;
        return (b._anchorAvg || 0) - (a._anchorAvg || 0);
      });

    const strongMatches = recommendations.filter((c) => c.matchScore >= 38);
    const finalTop10 = (strongMatches.length >= 3 ? strongMatches : recommendations)
      .slice(0, 10)
      .map(({ _anchorAvg, ...cleanCareer }) => cleanCareer);

    // Compute dominant trait (prefer highest rated industry trait if tied with temperament)
    const numericEntries = Object.entries(safeScores);
    const activeEntries = numericEntries.filter(([, v]) => v > 3);
    const poolForAvg = activeEntries.length > 0 ? activeEntries : numericEntries;

    const averageScore =
      poolForAvg.length > 0
        ? Number((poolForAvg.reduce((sum, [, val]) => sum + val, 0) / poolForAvg.length).toFixed(1))
        : 5;

    let dominantTrait = 'Balanced Explorer';
    if (numericEntries.length > 0) {
      const industryOnly = numericEntries.filter(([k]) => !CORE_TEMPERAMENT_KEYS.has(k));
      const searchPool = industryOnly.length > 0 ? industryOnly : numericEntries;
      dominantTrait = searchPool.reduce(
        (max, current) => (current[1] > max[1] ? current : max),
        searchPool[0]
      )[0];
    }

    return {
      topCareers: finalTop10,
      dominantTrait,
      averageScore,
      completedAt: new Date().toISOString(),
    };
  }

  /**
   * Persists assessment result to Supabase if valid UUID
   */
  async persistResult(result, scores, userId) {
    if (!supabase || !userId || !isValidUUID(userId)) {
      return { persisted: false, reason: 'Local/Demo mode or Supabase disconnected' };
    }

    try {
      const { data, error } = await supabase
        .from('quiz_assessments')
        .insert({
          user_id: userId,
          trait_scores: scores,
          top_careers: result.topCareers,
          dominant_trait: result.dominantTrait,
          average_score: result.averageScore,
        })
        .select()
        .single();

      if (error) throw error;
      return { persisted: true, id: data.id };
    } catch (err) {
      console.warn('⚠️ Assessment database insert notice:', err.message);
      return { persisted: false, error: err.message };
    }
  }

  /**
   * Retrieve historical assessments for a user
   */
  async getUserHistory(userId) {
    if (!supabase || !userId || !isValidUUID(userId)) {
      return [];
    }

    try {
      const { data, error } = await supabase
        .from('quiz_assessments')
        .select('*')
        .eq('user_id', userId)
        .order('completed_at', { ascending: false })
        .limit(10);

      if (error) throw error;
      return data || [];
    } catch (err) {
      console.warn('⚠️ Could not fetch user assessments:', err.message);
      return [];
    }
  }
}

module.exports = new AssessmentService();
