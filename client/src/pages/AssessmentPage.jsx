import React, { useState, useRef } from 'react';
import { Link } from 'react-router-dom';
import { 
  Sliders, CheckCircle2, Bookmark, BookmarkCheck, 
  ArrowRight, RefreshCw, Layers,
  MessageSquare, Sparkles, Flame, Zap, RotateCcw, Star, ChevronRight
} from 'lucide-react';
import confetti from 'canvas-confetti';
import { traitCategories, archetypePresets, allTraits } from '../data/traitsData';
import { careersData } from '../data/careersData';
import { useAssessment } from '../context/AssessmentContext';
import { trackChromaGlow } from '../utils/pointerGlow';

export default function AssessmentPage() {
  const { 
    scores, 
    updateScore, 
    applyArchetype, 
    resetScores,
    runAssessment, 
    assessmentResult,
    toggleSaveCareer,
    isCareerSaved,
    openInAppRoadmap,
    openAiMentor
  } = useAssessment();

  const [activeTab, setActiveTab] = useState(0);
  const [calculating, setCalculating] = useState(false);
  const [lastRatedTrait, setLastRatedTrait] = useState(null);
  const resultsRef = useRef(null);

  const safeScores = scores && typeof scores === 'object' ? scores : {};

  // Active traits customized above neutral baseline (3) or actively boosted
  const exploredTraits = allTraits.filter(t => safeScores[t.key] !== undefined && safeScores[t.key] !== 3);
  const highInterestTraits = allTraits.filter(t => (safeScores[t.key] || 3) >= 7);
  const progressPercent = allTraits.length > 0 
    ? Math.max(8, Math.round((exploredTraits.length / allTraits.length) * 100))
    : 8;

  const activeValues = exploredTraits.map(t => Number(safeScores[t.key]) || 3);
  const averageScore = activeValues.length > 0
    ? (activeValues.reduce((a, b) => a + b, 0) / activeValues.length).toFixed(1)
    : '3.0';

  const currentLevel = activeTab + 1;
  const totalLevels = traitCategories.length;

  const handleScoreChange = (traitKey, val) => {
    updateScore(traitKey, Number(val));
    setLastRatedTrait(traitKey);
  };

  const handleCalculate = async () => {
    setCalculating(true);
    await runAssessment();
    setCalculating(false);

    try {
      confetti({
        particleCount: 100,
        spread: 70,
        origin: { y: 0.6 }
      });
    } catch (e) {}

    setTimeout(() => {
      resultsRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }, 200);
  };

  // Resolve human-readable dominant trait label
  const dominantTraitLabel = (() => {
    if (!assessmentResult?.dominantTrait) return '';
    const match = allTraits.find(t => t.key.toLowerCase() === assessmentResult.dominantTrait.toLowerCase());
    return match ? match.label : assessmentResult.dominantTrait;
  })();

  // Strictly Top 10 recommendations
  const top10Results = (assessmentResult?.topCareers || []).slice(0, 10);

  return (
    <div className="min-h-screen bg-slate-50 py-10">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        
        {/* ===================================================================== */}
        {/* HEADER & PROGRESS BAR                                                 */}
        {/* ===================================================================== */}
        <div className="max-w-4xl mb-8">
          <div className="flex flex-wrap items-center gap-2 mb-3">
            <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-amber-50 border border-amber-200 text-amber-800 text-xs font-bold">
              <Flame className="w-3.5 h-3.5 text-amber-600 fill-amber-500 animate-pulse" />
              <span>{highInterestTraits.length} Peak Interests Selected</span>
            </span>

            <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-blue-50 border border-blue-200 text-blue-800 text-xs font-bold">
              <Zap className="w-3.5 h-3.5 text-blue-600" />
              <span>Avg Signal: {averageScore}/10</span>
            </span>

            <span className="inline-flex items-center gap-1 px-3 py-1 rounded-full bg-slate-100 border border-slate-200 text-slate-700 text-xs font-semibold">
              <span>Industry {currentLevel} of {totalLevels} • {allTraits.length} Dimensions</span>
            </span>
          </div>

          <h1 className="text-3xl sm:text-4xl font-extrabold text-slate-900 tracking-tight">
            Industry-Wise Aptitude &amp; Interest Matrix
          </h1>
          <p className="text-slate-600 text-sm mt-2 leading-relaxed">
            Explore current, future, and specialized profiles across all {traitCategories.length} industry sectors. Rate interests genuinely interested in from <strong>1–10</strong> (untouched traits stay neutral at 3 so unrelated jobs never pollute your Top 10).
          </p>

          {/* Animated Progress Track */}
          <div className="mt-5">
            <div className="flex justify-between items-center text-xs font-semibold text-slate-600 mb-1.5">
              <span>Section {activeTab + 1}: {traitCategories[activeTab]?.fullTitle || traitCategories[activeTab]?.name}</span>
              <span className="text-brand-600 font-bold font-mono">{exploredTraits.length}/{allTraits.length} Rated</span>
            </div>
            <div className="w-full h-3 bg-slate-200/80 rounded-full overflow-hidden p-0.5 border border-slate-200">
              <div 
                className="h-full bg-gradient-to-r from-brand-600 to-indigo-600 rounded-full transition-all duration-500 ease-out"
                style={{ width: `${progressPercent}%` }}
              />
            </div>
          </div>
        </div>

        {/* ===================================================================== */}
        {/* 1-CLICK INDUSTRY ARCHETYPE PRESETS + RESET CONTROLS                   */}
        {/* ===================================================================== */}
        <div className="bg-white rounded-2xl p-5 border border-slate-200 shadow-card mb-8 apple-hover">
          <div className="flex flex-wrap items-center justify-between gap-3 mb-3">
            <span className="text-xs font-bold text-slate-800 flex items-center gap-2 uppercase tracking-wider">
              <Sparkles className="w-4 h-4 text-brand-600" />
              1-Click Industry Exploration Presets ({archetypePresets.length} Sectors)
            </span>
            <button
              type="button"
              onClick={() => {
                resetScores();
                setLastRatedTrait(null);
              }}
              className="inline-flex items-center gap-1.5 px-3 py-1 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-700 text-xs font-semibold transition-colors cursor-pointer"
              title="Reset all 36 dimensions back to neutral 3/10"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              <span>Clear All to Neutral (3/10)</span>
            </button>
          </div>
          <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-2.5">
            {archetypePresets.map((preset) => (
              <button
                key={preset.name}
                type="button"
                onClick={() => {
                  applyArchetype(preset.scores);
                  try {
                    confetti({ particleCount: 30, spread: 45, origin: { y: 0.7 } });
                  } catch (e) {}
                }}
                className="p-3 rounded-xl text-left bg-slate-50 hover:bg-brand-50/70 border border-slate-200 hover:border-brand-300 transition-all cursor-pointer group flex flex-col justify-between"
              >
                <div>
                  <span className="text-[9.5px] font-bold uppercase tracking-wider text-brand-700 bg-white border border-slate-200 px-1.5 py-0.5 rounded inline-block mb-1">
                    {preset.sector}
                  </span>
                  <p className="text-xs font-bold text-slate-900 group-hover:text-brand-700 leading-snug">{preset.name}</p>
                </div>
                <p className="text-[10.5px] text-slate-500 mt-1 line-clamp-2 leading-tight">{preset.tagline}</p>
              </button>
            ))}
          </div>
        </div>

        {/* ===================================================================== */}
        {/* 9 INDUSTRY SECTION SWITCHER TABS WITH LIGHT CHROMATIC BORDER GLOW     */}
        {/* ===================================================================== */}
        <div className="flex overflow-x-auto gap-2.5 pt-1.5 pb-3 mb-6 border-b border-slate-200 no-scrollbar">
          {traitCategories.map((cat, idx) => {
            const isActive = activeTab === idx;
            const highCount = cat.traits.filter(t => (safeScores[t.key] || 3) >= 7).length;

            return (
              <button
                key={cat.name}
                type="button"
                onClick={() => setActiveTab(idx)}
                onMouseMove={trackChromaGlow}
                className={`chroma-tab px-3.5 py-2.5 rounded-xl text-xs font-bold whitespace-nowrap cursor-pointer flex items-center gap-2 ${
                  isActive
                    ? 'chroma-tab-active bg-slate-900 text-white border border-transparent'
                    : 'bg-white text-slate-600 hover:text-slate-950 border border-slate-200'
                }`}
              >
                <span className={`w-5 h-5 rounded-full text-[11px] flex items-center justify-center font-bold ${
                  isActive ? 'bg-white/20 text-white' : 'bg-slate-100 text-slate-700'
                }`}>
                  {idx + 1}
                </span>
                <span>{cat.name}</span>
                {highCount > 0 ? (
                  <span className={`inline-flex items-center gap-0.5 text-[10px] px-1.5 py-0.5 rounded font-bold ${
                    isActive ? 'bg-emerald-500 text-white' : 'bg-emerald-100 text-emerald-800'
                  }`}>
                    <Star className="w-2.5 h-2.5 fill-current" />
                    {highCount}
                  </span>
                ) : (
                  <span className={`text-[10px] px-1.5 py-0.5 rounded ${
                    isActive ? 'bg-white/10 text-white/80' : 'bg-slate-100 text-slate-500'
                  }`}>
                    {cat.traits.length}
                  </span>
                )}
              </button>
            );
          })}
        </div>

        {/* Section Subtitle Banner */}
        <div className="mb-5 flex flex-col sm:flex-row sm:items-center justify-between gap-2 bg-white px-5 py-3.5 rounded-2xl border border-slate-200/80">
          <div>
            <h2 className="text-sm font-bold text-slate-900">
              {traitCategories[activeTab]?.fullTitle}
            </h2>
            <p className="text-xs text-slate-500">{traitCategories[activeTab]?.description}</p>
          </div>
          {activeTab < traitCategories.length - 1 && (
            <button
              type="button"
              onClick={() => setActiveTab((prev) => prev + 1)}
              className="text-xs font-semibold text-brand-600 hover:text-brand-700 flex items-center gap-1 shrink-0 cursor-pointer"
            >
              <span>Next Sector: {traitCategories[activeTab + 1]?.name}</span>
              <ChevronRight className="w-4 h-4" />
            </button>
          )}
        </div>

        {/* ===================================================================== */}
        {/* INTERACTIVE 1-10 TRAIT RATING CARDS                                   */}
        {/* ===================================================================== */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-5 mb-10">
          {(traitCategories[activeTab]?.traits || []).map((trait) => {
            const currentVal = safeScores[trait.key] !== undefined ? safeScores[trait.key] : 3;
            const isHigh = currentVal >= 7;
            const isNeutral = currentVal === 3;

            return (
              <div
                key={trait.key}
                className={`bg-white rounded-2xl p-5 border transition-all duration-200 apple-card-press ${
                  isHigh 
                    ? 'border-brand-300 shadow-soft bg-gradient-to-b from-white to-blue-50/20' 
                    : 'border-slate-200/90 shadow-2xs hover:border-slate-300'
                }`}
              >
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2.5">
                    <span className={`w-7 h-7 rounded-lg font-bold flex items-center justify-center text-xs font-mono transition-colors ${
                      isHigh ? 'bg-brand-600 text-white' : isNeutral ? 'bg-slate-100 text-slate-500' : 'bg-slate-800 text-white'
                    }`}>
                      {currentVal}
                    </span>
                    <h3 className="text-sm font-bold text-slate-900">{trait.label}</h3>
                  </div>

                  <span className={`text-[11px] font-semibold px-2 py-0.5 rounded-md border ${
                    currentVal >= 8
                      ? 'bg-brand-50 border-brand-200 text-brand-700'
                      : currentVal >= 6
                      ? 'bg-emerald-50 border-emerald-200 text-emerald-700'
                      : currentVal === 3
                      ? 'bg-slate-50 border-slate-200 text-slate-400'
                      : currentVal <= 2
                      ? 'bg-slate-100 border-slate-200 text-slate-500'
                      : 'bg-amber-50 border-amber-200 text-amber-700'
                  }`}>
                    {currentVal <= 2 ? 'Low Interest' : currentVal === 3 ? 'Neutral Baseline' : currentVal <= 5 ? 'Curious' : currentVal <= 7 ? 'Strong Interest' : 'Core Passion'}
                  </span>
                </div>

                <p className="text-xs text-slate-500 mb-4 leading-relaxed">{trait.description}</p>

                {/* 1-to-10 Tap Buttons */}
                <div className="mb-3">
                  <div className="flex items-center justify-between gap-1">
                    {[1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map((num) => {
                      const isSelected = currentVal === num;
                      return (
                        <button
                          key={num}
                          type="button"
                          onClick={() => handleScoreChange(trait.key, num)}
                          className={`flex-1 py-1 rounded text-[11px] font-bold font-mono transition-all cursor-pointer ${
                            isSelected
                              ? 'bg-slate-900 text-white scale-105 shadow-xs'
                              : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                          }`}
                        >
                          {num}
                        </button>
                      );
                    })}
                  </div>
                </div>

                {/* Range Slider */}
                <input
                  type="range"
                  min="1"
                  max="10"
                  step="1"
                  value={currentVal}
                  onChange={(e) => handleScoreChange(trait.key, e.target.value)}
                  className="w-full h-1.5 bg-slate-200 rounded-lg appearance-none cursor-pointer accent-brand-600"
                />
              </div>
            );
          })}
        </div>

        {/* ===================================================================== */}
        {/* COMPUTE ACTION BANNER                                                 */}
        {/* ===================================================================== */}
        <div className="bg-white rounded-3xl p-6 sm:p-7 border border-slate-200 shadow-md flex flex-col sm:flex-row items-center justify-between gap-4 mb-16">
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h3 className="text-base font-bold text-slate-900">Ready to Compute Precision Career Matches</h3>
              <span className="text-xs font-semibold text-brand-600 bg-brand-50 px-2.5 py-0.5 rounded-full border border-brand-100">
                {highInterestTraits.length} Peak Interests • {careersData.length} Careers Scanned
              </span>
            </div>
            <p className="text-xs text-slate-500 mt-1">
              Applies domain-gated contrastive scoring so only careers genuinely aligned with your chosen industries appear in your Top 10.
            </p>
          </div>

          <button
            onClick={handleCalculate}
            disabled={calculating}
            className="w-full sm:w-auto px-8 py-3.5 rounded-xl bg-slate-900 hover:bg-slate-800 text-white font-semibold text-sm shadow-sm transition-all duration-300 apple-card-press flex items-center justify-center gap-2 cursor-pointer shrink-0"
          >
            {calculating ? (
              <>
                <RefreshCw className="w-4 h-4 animate-spin" />
                <span>Computing Top 10...</span>
              </>
            ) : (
              <>
                <span>Show Top 10 Career Matches</span>
                <ArrowRight className="w-4 h-4" />
              </>
            )}
          </button>
        </div>

        {/* ===================================================================== */}
        {/* COMPUTED RESULTS SECTION (STRICTLY TOP 10 INTEREST-ALIGNED CAREERS)   */}
        {/* ===================================================================== */}
        {assessmentResult && (
          <section ref={resultsRef} className="pt-8 border-t border-slate-200">
            <div className="flex flex-col sm:flex-row sm:items-end justify-between mb-8 gap-4">
              <div>
                <div className="flex items-center gap-2 flex-wrap">
                  <span className="text-xs font-bold uppercase tracking-wider text-emerald-700 bg-emerald-50 px-3 py-1 rounded-full border border-emerald-200">
                    Top 10 Matched Pathways
                  </span>
                  {dominantTraitLabel && (
                    <span className="text-xs font-semibold text-slate-700 bg-white px-3 py-1 rounded-full border border-slate-200">
                      Primary Focus: <strong>{dominantTraitLabel}</strong>
                    </span>
                  )}
                </div>
                <h2 className="text-2xl sm:text-3xl font-extrabold text-slate-900 mt-2">
                  Your Top {top10Results.length} Career Recommendations
                </h2>
                <p className="text-slate-600 text-xs sm:text-sm mt-1">
                  Ranked strictly by domain affinity and multi-variable compatibility against all {careersData.length} government, engineering, and private roles.
                </p>
              </div>
            </div>

            {/* Strictly Top 10 Results Cards List */}
            <div className="space-y-4">
              {top10Results.map((career, idx) => {
                const isSaved = isCareerSaved(career.id);
                const matchTier =
                  career.matchScore >= 75
                    ? { label: 'Exact Interest Match', cls: 'bg-emerald-50 text-emerald-800 border-emerald-200' }
                    : career.matchScore >= 50
                    ? { label: 'Strong Adjacent Fit', cls: 'bg-blue-50 text-blue-800 border-blue-200' }
                    : { label: 'Broader Option', cls: 'bg-slate-100 text-slate-600 border-slate-200' };

                const primarySector = Array.isArray(career.workStyle) && career.workStyle.length > 0 ? career.workStyle[0] : null;

                return (
                  <div
                    key={career.id || idx}
                    className="bg-white rounded-3xl p-6 border border-slate-200 hover:border-brand-300 shadow-xs hover:shadow-soft transition-all flex flex-col lg:flex-row lg:items-center justify-between gap-6 apple-hover"
                  >
                    {/* Left: Rank & Metadata */}
                    <div className="flex items-start gap-4 flex-1">
                      <div className="w-10 h-10 rounded-2xl bg-slate-900 text-white font-extrabold text-sm flex items-center justify-center shrink-0">
                        #{idx + 1}
                      </div>
                      <div>
                        <div className="flex items-center gap-2 mb-1.5 flex-wrap">
                          <span className="text-[11px] font-bold text-brand-700 bg-brand-50 px-2.5 py-0.5 rounded-md border border-brand-100">
                            {career.category}
                          </span>
                          {primarySector && (
                            <span className="text-[10px] font-bold uppercase tracking-wider text-slate-600 bg-slate-100 px-2 py-0.5 rounded border border-slate-200">
                              {primarySector.replace('-', ' ')}
                            </span>
                          )}
                          <span className={`text-[10px] font-bold px-2 py-0.5 rounded border ${matchTier.cls}`}>
                            {matchTier.label}
                          </span>
                          <span className="text-xs font-semibold text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded border border-emerald-200">
                            {career.averageSalaryInr}
                          </span>
                        </div>
                        <Link to={`/career/${career.id}`}>
                          <h3 className="text-lg font-bold text-slate-900 hover:text-brand-600 transition-colors">{career.name}</h3>
                        </Link>
                        <p className="text-xs text-slate-600 mt-1 max-w-xl leading-relaxed">{career.description}</p>
                        
                        {/* Skills */}
                        <div className="flex flex-wrap gap-1 mt-3">
                          {(career.skills || []).slice(0, 5).map((s, sIdx) => (
                            <span key={sIdx} className="text-[10px] font-medium bg-slate-100 text-slate-700 px-2 py-0.5 rounded">
                              {s}
                            </span>
                          ))}
                        </div>
                      </div>
                    </div>

                    {/* Right: Match Gauge & Action Controls */}
                    <div className="flex items-center justify-between lg:justify-end gap-5 pt-4 lg:pt-0 border-t lg:border-t-0 border-slate-100">
                      <div className="text-right">
                        <span className="text-[10px] text-slate-400 font-semibold uppercase tracking-wider block">Fit Score</span>
                        <span className="text-3xl font-extrabold text-brand-600 font-mono">
                          {career.matchScore}%
                        </span>
                      </div>

                      <div className="flex items-center gap-2 flex-wrap sm:flex-nowrap">
                        <button
                          onClick={() => toggleSaveCareer(career)}
                          className={`p-2.5 rounded-xl border transition-all cursor-pointer ${
                            isSaved
                              ? 'bg-amber-50 text-amber-600 border-amber-200'
                              : 'bg-white text-slate-400 hover:text-slate-700 border-slate-200'
                          }`}
                          title={isSaved ? 'Saved to bookmarks' : 'Save career'}
                        >
                          {isSaved ? <BookmarkCheck className="w-4 h-4" /> : <Bookmark className="w-4 h-4" />}
                        </button>

                        <button
                          onClick={() => openInAppRoadmap(career)}
                          className="px-3 py-2 bg-slate-100 hover:bg-slate-200 text-slate-800 rounded-xl text-xs font-semibold transition-colors flex items-center gap-1 cursor-pointer"
                          title="Open Roadmaps & Course Syllabus"
                        >
                          <Layers className="w-3.5 h-3.5" />
                          <span>Roadmap &amp; Courses</span>
                        </button>

                        <Link
                          to={`/career/${career.id}`}
                          className="px-3.5 py-2 bg-stone-900 hover:bg-stone-800 text-white rounded-xl text-xs font-semibold flex items-center gap-1.5 transition-colors cursor-pointer"
                        >
                          <span>Full Guide</span>
                          <ArrowRight className="w-3.5 h-3.5" />
                        </Link>

                        <button
                          onClick={() => openAiMentor(career)}
                          className="p-2.5 bg-slate-100 hover:bg-slate-200 text-slate-700 rounded-xl transition-colors cursor-pointer"
                          title="Ask Advisor"
                        >
                          <MessageSquare className="w-4 h-4" />
                        </button>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          </section>
        )}
      </div>
    </div>
  );
}
