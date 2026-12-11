import React, { useState, useRef } from 'react';
import { Link } from 'react-router-dom';
import { motion, AnimatePresence, useScroll, useTransform } from 'framer-motion';
import {
  ArrowRight, Play, TrendingUp, BookOpen,
  MessageSquare, Sliders, CheckCircle2, Layers, Sparkles
} from 'lucide-react';
import { careersData } from '../data/careersData';
import { useAssessment } from '../context/AssessmentContext';
import { resolvePrimaryVideo } from '../utils/youtube';
import { soundEngine } from '../utils/soundEngine';
import { getFieldTheme } from '../components/landingPreview/fieldColorScience';
import HeroCompass3D from '../components/landingPreview/HeroCompass3D';
import Tilt3DCard from '../components/landingPreview/Tilt3DCard';
import PathyMascot from '../components/landingPreview/PathyMascot';

export default function LandingPage() {
  const { openInAppVideo, openAiMentor } = useAssessment();
  const featuredCareers = careersData.slice(0, 6);

  // Scroll-driven depth choreography on Hero & Showcase
  const heroRef = useRef(null);
  const { scrollYProgress: heroScroll } = useScroll({
    target: heroRef,
    offset: ['start start', 'end start'],
  });
  const heroStageY = useTransform(heroScroll, [0, 1], [0, 26]);
  const heroStageScale = useTransform(heroScroll, [0, 1], [1, 0.97]);

  // Live Interactive Hero Aptitude Simulator (Original Blueprint Preserved)
  const [heroSliders, setHeroSliders] = useState({
    logic: 9,
    ai: 9,
    creativity: 7,
  });

  // Calculate live matching preview with crisp differentiation
  const liveMatches = React.useMemo(() => {
    return careersData
      .map((c) => {
        const w = c.weights || {};
        const logicW = w.logic || 0;
        const aiW = (w.Ai || 0) + (w.technology || 0);
        const creativeW = (w.creativity || 0) + (w.building || 0);
        const max = logicW + aiW + creativeW;
        if (max === 0) return { ...c, livePct: 70 };
        const dot =
          heroSliders.logic * logicW +
          heroSliders.ai * aiW +
          heroSliders.creativity * creativeW;
        const normU = Math.sqrt(heroSliders.logic ** 2 + heroSliders.ai ** 2 + heroSliders.creativity ** 2);
        const normC = Math.sqrt(logicW ** 2 + aiW ** 2 + creativeW ** 2);
        const cos = normU > 0 && normC > 0 ? dot / (normU * normC) : 0.7;
        const intensity = (heroSliders.logic + heroSliders.ai + heroSliders.creativity) / 30;
        const pct = Math.round(58 + cos * 31 + intensity * 9);
        return { ...c, livePct: Math.min(98, Math.max(66, pct)) };
      })
      .sort((a, b) => b.livePct - a.livePct)
      .slice(0, 3);
  }, [heroSliders]);

  const activeAccentHex =
    heroSliders.creativity > heroSliders.ai && heroSliders.creativity >= heroSliders.logic
      ? '#F43F5E'
      : heroSliders.ai >= heroSliders.logic
      ? '#3B82F6'
      : '#06B6D4';

  // Interactive Walkthrough Tabs
  const [activeTab, setActiveTab] = useState('assessment');

  const handleHeroSlider = (key, value) => {
    soundEngine.playSliderTick(value);
    setHeroSliders((s) => ({ ...s, [key]: value }));
  };

  return (
    <div className="flex flex-col min-h-screen bg-[#070918] text-slate-100 overflow-x-hidden">
      {/* ========================================================================= */}
      {/* 1. ASYMMETRIC HERO SECTION WITH 3D ORBITAL COMPASS & LIVE APTITUDE ENGINE */}
      {/* ========================================================================= */}
      <section ref={heroRef} className="relative pt-12 pb-20 lg:pt-16 lg:pb-24 bg-subtle-grid border-b border-white/10">
        <div
          className="pointer-events-none absolute -top-24 right-10 w-96 h-96 rounded-full blur-3xl opacity-20 transition-colors duration-700"
          style={{ backgroundColor: activeAccentHex }}
        />

        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          {/* Top Kicker Label */}
          <motion.div
            initial={{ opacity: 0, y: 12 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.35 }}
            className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-[#13183A] border border-white/15 text-slate-200 text-xs font-semibold mb-6 tracking-wide shadow-sm"
          >
            <Sparkles className="w-3.5 h-3.5 text-sky-400" />
            <span className="uppercase tracking-widest text-[10.5px] text-slate-100">Intelligent Career Architecture</span>
            <span className="w-1 h-1 rounded-full bg-slate-500" />
            <span className="text-sky-300 font-medium">ClearPath 2.0</span>
          </motion.div>

          <div className="grid grid-cols-1 lg:grid-cols-12 gap-12 items-center">
            {/* Left Column: Bold Typography & Action Controls */}
            <motion.div
              initial={{ opacity: 0, y: 18 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.45, ease: [0.22, 1, 0.36, 1] }}
              className="lg:col-span-7"
            >
              <h1 className="text-4xl sm:text-5xl lg:text-[3.75rem] font-extrabold text-white tracking-tight leading-[1.06]">
                Architecture for your ambition. <br className="hidden sm:inline" />
                <span className="text-transparent bg-clip-text bg-gradient-to-r from-sky-300 via-blue-400 to-violet-400">
                  Plan with certainty, not guesswork.
                </span>
              </h1>

              <p className="mt-6 text-base sm:text-lg text-slate-300 leading-relaxed max-w-xl">
                Evaluate your interests across 36 industry-wise &amp; psychometric dimensions, benchmark verified compensation in India and globally, and explore top 10 precision-matched pathways across Government, Core Engineering, and Private sectors.
              </p>

              {/* Action Buttons */}
              <div className="mt-8 flex flex-wrap items-center gap-3.5">
                <Link
                  to="/assessment"
                  data-cursor="Assess"
                  data-cursor-color="#3B82F6"
                  onClick={() => soundEngine.playPop(1.1)}
                  className="px-6 py-3.5 rounded-xl bg-brand-600 hover:bg-brand-500 text-white font-bold text-sm border-b-4 border-brand-800 shadow-lg shadow-brand-600/25 tactile-btn flex items-center gap-2 group"
                >
                  <span>Launch 36-Trait Industry Matrix</span>
                  <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-0.5" />
                </Link>

                <Link
                  to="/careers"
                  data-cursor="Explore"
                  data-cursor-color="#8B5CF6"
                  onClick={() => soundEngine.playPop()}
                  className="px-6 py-3.5 rounded-xl bg-[#13183A] hover:bg-[#19204B] text-white font-semibold text-sm border border-white/15 border-b-4 border-b-slate-950 tactile-btn"
                >
                  Explore 82+ Master Careers
                </Link>

                <button
                  type="button"
                  data-cursor="Play"
                  data-cursor-color="#F43F5E"
                  onClick={() => {
                    soundEngine.playPop();
                    const heroCareer = careersData[0];
                    const heroVid = resolvePrimaryVideo(heroCareer);
                    openInAppVideo(
                      heroVid.title || 'AI & Machine Learning Roadmap',
                      heroVid.embedId,
                      heroVid.url,
                      'YouTube',
                      heroCareer?.youtubeSearchQuery || 'artificial intelligence machine learning roadmap',
                      heroCareer,
                      'youtube'
                    );
                  }}
                  className="px-4 py-3.5 text-sm font-semibold text-slate-200 hover:text-sky-300 flex items-center gap-2 transition-colors cursor-pointer"
                >
                  <span className="w-7 h-7 rounded-full bg-rose-500/20 border border-rose-400/35 flex items-center justify-center">
                    <Play className="w-3.5 h-3.5 text-rose-400 fill-rose-400 ml-0.5" />
                  </span>
                  <span>Watch Roadmap Guides</span>
                </button>
              </div>

              {/* Metric Counter Strip */}
              <div className="mt-12 pt-8 border-t border-white/10 grid grid-cols-2 sm:grid-cols-4 gap-6">
                <div>
                  <p className="text-2xl font-extrabold text-white tracking-tight font-playful">82+</p>
                  <p className="text-xs font-medium text-slate-400 mt-0.5">Curated Pathways</p>
                </div>
                <div>
                  <p className="text-2xl font-extrabold text-white tracking-tight font-playful">36</p>
                  <p className="text-xs font-medium text-slate-400 mt-0.5">Industry Dimensions</p>
                </div>
                <div>
                  <p className="text-2xl font-extrabold text-white tracking-tight font-playful">4-Phase</p>
                  <p className="text-xs font-medium text-slate-400 mt-0.5">Semester Syllabi</p>
                </div>
                <div>
                  <p className="text-2xl font-extrabold text-sky-400 tracking-tight font-playful">100%</p>
                  <p className="text-xs font-medium text-slate-400 mt-0.5">Open Access</p>
                </div>
              </div>
            </motion.div>

            {/* Right Column: Interactive 3D Compass + Live Aptitude Match Sandbox */}
            <motion.div
              style={{ y: heroStageY, scale: heroStageScale }}
              className="lg:col-span-5"
            >
              <Tilt3DCard
                maxTilt={4}
                glowColor={`${activeAccentHex}28`}
                className="bg-gradient-to-b from-[#13193E]/95 to-[#0B0F26]/98 rounded-3xl border border-white/15 shadow-[0_24px_64px_-16px_rgba(37,99,235,0.35)] p-5 sm:p-6 relative overflow-hidden"
              >
                {/* Real-Time 3D WebGL Orbital Compass Stage */}
                <div className="relative rounded-2xl bg-[#070A1C] border border-white/10 overflow-hidden mb-4">
                  <div className="absolute top-2.5 left-3 z-10 flex items-center gap-2 pointer-events-none">
                    <span className="text-[10px] font-bold uppercase tracking-widest text-sky-300">
                      3D Career Orbit • Drag to Rotate
                    </span>
                  </div>
                  <div className="absolute bottom-1.5 right-2 z-10">
                    <PathyMascot mood="happy" showSpeech={false} size={50} accentHex={activeAccentHex} />
                  </div>
                  <HeroCompass3D accentHex={activeAccentHex} height={175} />
                </div>

                {/* Header with live status dot */}
                <div className="flex items-center justify-between pb-3.5 border-b border-white/10">
                  <div>
                    <span className="text-[10px] font-bold tracking-widest uppercase text-slate-400">Interactive Sandbox</span>
                    <h2 className="text-sm font-bold text-white mt-0.5">Live Aptitude Match Engine</h2>
                  </div>
                  <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-emerald-500/15 border border-emerald-400/30 text-[11px] font-semibold text-emerald-300">
                    <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse" />
                    <span>Real-time Computing</span>
                  </span>
                </div>

                {/* 3 Live Sliders */}
                <div className="py-4 space-y-3.5 border-b border-white/10">
                  <div>
                    <div className="flex justify-between text-xs font-medium text-slate-200 mb-1">
                      <span>Mathematical &amp; Algorithmic Logic</span>
                      <span className="font-bold text-sky-300 font-mono">{heroSliders.logic}/10</span>
                    </div>
                    <input
                      type="range"
                      min="1"
                      max="10"
                      value={heroSliders.logic}
                      onChange={(e) => handleHeroSlider('logic', Number(e.target.value))}
                      className="w-full h-1.5 bg-slate-800 rounded-lg cursor-pointer"
                    />
                  </div>

                  <div>
                    <div className="flex justify-between text-xs font-medium text-slate-200 mb-1">
                      <span>Technology, AI &amp; Code Curiosity</span>
                      <span className="font-bold text-violet-300 font-mono">{heroSliders.ai}/10</span>
                    </div>
                    <input
                      type="range"
                      min="1"
                      max="10"
                      value={heroSliders.ai}
                      onChange={(e) => handleHeroSlider('ai', Number(e.target.value))}
                      className="w-full h-1.5 bg-slate-800 rounded-lg cursor-pointer"
                    />
                  </div>

                  <div>
                    <div className="flex justify-between text-xs font-medium text-slate-200 mb-1">
                      <span>Creative &amp; Visual Design Eye</span>
                      <span className="font-bold text-rose-300 font-mono">{heroSliders.creativity}/10</span>
                    </div>
                    <input
                      type="range"
                      min="1"
                      max="10"
                      value={heroSliders.creativity}
                      onChange={(e) => handleHeroSlider('creativity', Number(e.target.value))}
                      className="w-full h-1.5 bg-slate-800 rounded-lg cursor-pointer"
                    />
                  </div>
                </div>

                {/* Live Matched Outputs */}
                <div className="pt-4 space-y-2.5">
                  <div className="flex items-center justify-between">
                    <p className="text-[11px] font-bold text-slate-300 uppercase tracking-wider">Top Computed Matches</p>
                    <span className="text-[10px] text-slate-400">Drag sliders to recalculate</span>
                  </div>

                  {liveMatches.map((career) => (
                    <motion.div
                      layout
                      key={career.id}
                      transition={{ type: 'spring', stiffness: 360, damping: 28 }}
                    >
                      <Link
                        to={`/career/${career.id}`}
                        onClick={() => soundEngine.playPop()}
                        className="p-3 rounded-xl bg-white/5 hover:bg-white/10 border border-white/10 hover:border-sky-400/40 flex items-center justify-between gap-3 transition-colors group"
                      >
                        <div className="min-w-0">
                          <p className="text-xs font-bold text-white group-hover:text-sky-300 truncate transition-colors">
                            {career.name}
                          </p>
                          <p className="text-[11px] text-slate-400 mt-0.5 truncate">
                            {career.averageSalaryInr} • {career.growthRate.split('(')[0].trim()}
                          </p>
                        </div>
                        <span className="text-xs font-extrabold text-emerald-300 bg-emerald-500/15 px-2.5 py-1 rounded-md border border-emerald-400/30 shrink-0 font-mono">
                          {career.livePct}% Fit
                        </span>
                      </Link>
                    </motion.div>
                  ))}
                </div>

                <Link
                  to="/assessment"
                  onClick={() => soundEngine.playPop(1.1)}
                  className="mt-5 w-full py-2.5 px-4 rounded-xl bg-brand-600 hover:bg-brand-500 text-white text-xs font-bold flex items-center justify-center gap-1.5 transition-colors border-b-2 border-brand-800 tactile-btn"
                >
                  <span>Complete Comprehensive 36-Trait Matrix</span>
                  <ArrowRight className="w-3.5 h-3.5" />
                </Link>
              </Tilt3DCard>
            </motion.div>
          </div>
        </div>
      </section>

      {/* ========================================================================= */}
      {/* 2. INTERACTIVE PLATFORM WALKTHROUGH TABS (PRESERVED BLUEPRINT)            */}
      {/* ========================================================================= */}
      <section className="py-20 lg:py-24 bg-[#0B0E24] border-b border-white/10">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="max-w-2xl mb-12">
            <p className="text-xs font-bold uppercase tracking-widest text-sky-400">
              System Architecture
            </p>
            <h2 className="text-3xl sm:text-4xl font-extrabold text-white mt-2 tracking-tight">
              Four unified pillars of career engineering
            </h2>
            <p className="text-slate-300 text-sm sm:text-base mt-3 leading-relaxed">
              Every feature inside ClearPath connects personal aptitude with verified industry benchmarks and concrete semester action items.
            </p>
          </div>

          {/* Tab Selection Bar */}
          <div className="flex items-center gap-2 overflow-x-auto pb-2 border-b border-white/10 mb-8 no-scrollbar">
            {[
              { id: 'assessment', label: '01 / 36-Trait Industry Matrix', icon: Sliders },
              { id: 'roadmaps', label: '02 / 4-Phase Roadmaps', icon: BookOpen },
              { id: 'salaries', label: '03 / Compensation Transparency', icon: TrendingUp },
              { id: 'advisor', label: '04 / ClearPath AI Advisor', icon: MessageSquare },
            ].map((tab) => {
              const Icon = tab.icon;
              const isActive = activeTab === tab.id;
              return (
                <button
                  key={tab.id}
                  onClick={() => {
                    soundEngine.playTab();
                    setActiveTab(tab.id);
                  }}
                  className={`relative px-4 py-2.5 rounded-xl text-xs font-bold flex items-center gap-2 whitespace-nowrap transition-colors cursor-pointer ${
                    isActive
                      ? 'text-white'
                      : 'bg-[#121738] text-slate-300 hover:text-white border border-white/10'
                  }`}
                >
                  {isActive && (
                    <motion.span
                      layoutId="landing-pillar-tab"
                      transition={{ type: 'spring', stiffness: 400, damping: 28 }}
                      className="absolute inset-0 rounded-xl bg-brand-600 shadow-lg shadow-brand-600/25"
                    />
                  )}
                  <Icon className="w-3.5 h-3.5 relative z-10" />
                  <span className="relative z-10">{tab.label}</span>
                </button>
              );
            })}
          </div>

          {/* Active Tab Preview Showcase */}
          <div className="pro-card rounded-2xl p-8 sm:p-10">
            <AnimatePresence mode="wait">
              <motion.div
                key={activeTab}
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -8 }}
                transition={{ duration: 0.2 }}
              >
                {activeTab === 'assessment' && (
                  <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
                    <div className="lg:col-span-6 space-y-4">
                      <span className="text-xs font-bold text-sky-400 uppercase tracking-widest">Cognitive Intelligence</span>
                      <h3 className="text-2xl font-extrabold text-white tracking-tight">
                        Beyond simplistic questionnaires: a multi-variable aptitude matrix
                      </h3>
                      <p className="text-sm text-slate-300 leading-relaxed">
                        Most career quizzes rely on generic yes/no questions. ClearPath assesses 36 distinct industry &amp; cognitive vectors across Core Engineering, Govt/Defence/Law, Software &amp; AI, Aviation, Medical, Finance, and Arts.
                      </p>
                      <ul className="space-y-2 text-xs text-slate-200 font-medium">
                        <li className="flex items-center gap-2">
                          <CheckCircle2 className="w-4 h-4 text-emerald-400" />
                          <span>Instant psychometric vector computation with radar visualizer</span>
                        </li>
                        <li className="flex items-center gap-2">
                          <CheckCircle2 className="w-4 h-4 text-emerald-400" />
                          <span>Duolingo-style milestone checkpoints &amp; interactive feedback</span>
                        </li>
                        <li className="flex items-center gap-2">
                          <CheckCircle2 className="w-4 h-4 text-emerald-400" />
                          <span>1-Click Archetype presets (AI Innovator, Corporate Strategist, Creative Lead)</span>
                        </li>
                      </ul>
                      <Link to="/assessment" className="inline-flex items-center gap-2 text-xs font-bold text-sky-400 hover:text-sky-300 pt-2">
                        <span>Try the live assessment</span>
                        <ArrowRight className="w-4 h-4" />
                      </Link>
                    </div>
                    <div className="lg:col-span-6 bg-[#080B1E] p-6 rounded-xl border border-white/10">
                      <div className="space-y-3">
                        <div className="p-3.5 bg-[#121738] rounded-lg border border-white/10 flex justify-between items-center text-xs">
                          <span className="font-semibold text-slate-100">Analytical &amp; Algorithmic Logic</span>
                          <span className="font-bold text-sky-400 font-mono">9.4 / 10</span>
                        </div>
                        <div className="p-3.5 bg-[#121738] rounded-lg border border-white/10 flex justify-between items-center text-xs">
                          <span className="font-semibold text-slate-100">Autonomous Hardware &amp; Robotics</span>
                          <span className="font-bold text-violet-400 font-mono">8.8 / 10</span>
                        </div>
                        <div className="p-3.5 bg-[#121738] rounded-lg border border-white/10 flex justify-between items-center text-xs">
                          <span className="font-semibold text-slate-100">Policy, Governance &amp; Law</span>
                          <span className="font-bold text-slate-300 font-mono">5.2 / 10</span>
                        </div>
                      </div>
                    </div>
                  </div>
                )}

                {activeTab === 'roadmaps' && (
                  <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
                    <div className="lg:col-span-6 space-y-4">
                      <span className="text-xs font-bold text-sky-400 uppercase tracking-widest">Execution Blueprints</span>
                      <h3 className="text-2xl font-extrabold text-white tracking-tight">
                        Structured 4-phase semester plans with zero ambiguity
                      </h3>
                      <p className="text-sm text-slate-300 leading-relaxed">
                        Stop wondering what to learn next. Every career pathway breaks down your multi-year journey into sequential phases: Foundations, Applied Case Studies, Capstone Deployments, and Industry Placement.
                      </p>
                      <ul className="space-y-2 text-xs text-slate-200 font-medium">
                        <li className="flex items-center gap-2">
                          <CheckCircle2 className="w-4 h-4 text-emerald-400" />
                          <span>Embedded YouTube crash courses without disruptive redirects</span>
                        </li>
                        <li className="flex items-center gap-2">
                          <CheckCircle2 className="w-4 h-4 text-emerald-400" />
                          <span>Direct links to Coursera, MIT OCW, Harvard CS50, and NPTEL</span>
                        </li>
                        <li className="flex items-center gap-2">
                          <CheckCircle2 className="w-4 h-4 text-emerald-400" />
                          <span>Notion-style interactive checklists to track semester progress</span>
                        </li>
                      </ul>
                      <Link to="/careers" className="inline-flex items-center gap-2 text-xs font-bold text-sky-400 hover:text-sky-300 pt-2">
                        <span>Explore career roadmaps</span>
                        <ArrowRight className="w-4 h-4" />
                      </Link>
                    </div>
                    <div className="lg:col-span-6 space-y-3">
                      <div className="p-4 rounded-xl bg-[#080B1E] border border-white/10">
                        <span className="text-[10px] font-bold uppercase text-sky-400">Phase 1 • 3 Months</span>
                        <h4 className="text-xs font-bold text-white mt-0.5">Foundations, Math &amp; Core Syntax</h4>
                        <p className="text-[11px] text-slate-300 mt-1">Python, Linear Algebra, Git, and Computational Thinking</p>
                      </div>
                      <div className="p-4 rounded-xl bg-[#080B1E] border border-white/10">
                        <span className="text-[10px] font-bold uppercase text-violet-400">Phase 2 • 4 Months</span>
                        <h4 className="text-xs font-bold text-white mt-0.5">Applied Architecture &amp; Databases</h4>
                        <p className="text-[11px] text-slate-300 mt-1">Relational SQL, API Engineering, System Design Basics</p>
                      </div>
                    </div>
                  </div>
                )}

                {activeTab === 'salaries' && (
                  <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
                    <div className="lg:col-span-6 space-y-4">
                      <span className="text-xs font-bold text-amber-400 uppercase tracking-widest">Market Reality</span>
                      <h3 className="text-2xl font-extrabold text-white tracking-tight">
                        Radical salary transparency: India LPA &amp; Global USD benchmarks
                      </h3>
                      <p className="text-sm text-slate-300 leading-relaxed">
                        Make educational investments with clear visibility on financial returns. Compare entry-level (0–2 yrs), mid-senior (3–6 yrs), and global remote pay scales across all 82 specializations.
                      </p>
                      <Link to="/careers" className="inline-flex items-center gap-2 text-xs font-bold text-sky-400 hover:text-sky-300 pt-2">
                        <span>Browse salary database</span>
                        <ArrowRight className="w-4 h-4" />
                      </Link>
                    </div>
                    <div className="lg:col-span-6 bg-[#080B1E] border border-white/10 text-white p-6 rounded-xl space-y-4">
                      <div className="flex justify-between items-center pb-3 border-b border-white/10 text-xs">
                        <span className="text-slate-300">AI &amp; ML Engineer (India)</span>
                        <span className="font-bold text-amber-300 font-mono">₹14 – ₹42 LPA</span>
                      </div>
                      <div className="flex justify-between items-center pb-3 border-b border-white/10 text-xs">
                        <span className="text-slate-300">Quantitative Trader (India)</span>
                        <span className="font-bold text-white font-mono">₹35 – ₹1.2 Cr PA</span>
                      </div>
                      <div className="flex justify-between items-center text-xs">
                        <span className="text-slate-300">Cloud &amp; DevOps Architect (Global)</span>
                        <span className="font-bold text-emerald-400 font-mono">$110K – $200K USD</span>
                      </div>
                    </div>
                  </div>
                )}

                {activeTab === 'advisor' && (
                  <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
                    <div className="lg:col-span-6 space-y-4">
                      <span className="text-xs font-bold text-violet-400 uppercase tracking-widest">AI Intelligence</span>
                      <h3 className="text-2xl font-extrabold text-white tracking-tight">
                        ClearPath AI Mentor: Real answers, zero generic boilerplate
                      </h3>
                      <p className="text-sm text-slate-300 leading-relaxed">
                        Trained with domain knowledge on Indian entrance examinations (JEE, NEET, UPSC, GATE, CAT), degree pathways (B.Tech, BCA, MBBS, MBA), and transition tactics for non-CS candidates.
                      </p>
                      <button
                        type="button"
                        onClick={() => {
                          soundEngine.playPop();
                          openAiMentor();
                        }}
                        className="inline-flex items-center gap-2 text-xs font-bold text-sky-400 hover:text-sky-300 pt-2 cursor-pointer"
                      >
                        <span>Open AI Advisor Drawer</span>
                        <ArrowRight className="w-4 h-4" />
                      </button>
                    </div>
                    <div className="lg:col-span-6 bg-[#080B1E] p-6 rounded-xl border border-white/10 text-xs text-slate-200 leading-relaxed font-mono">
                      <p className="font-bold text-white mb-2">Student: "Can a mechanical engineer get a software job at Microsoft?"</p>
                      <p className="text-slate-300">"Yes, absolutely. Big tech firms focus on verified DSA, system architecture, and production project proof rather than degree titles. Focus on Python/C++, LeetCode, and 2 full-scale cloud applications..."</p>
                    </div>
                  </div>
                )}
              </motion.div>
            </AnimatePresence>
          </div>
        </div>
      </section>

      {/* ========================================================================= */}
      {/* 3. EDITORIAL PHILOSOPHY ON PURPOSE & MASTERY                              */}
      {/* ========================================================================= */}
      <section className="py-20 bg-[#070918] border-b border-white/10">
        <motion.div
          initial={{ opacity: 0, y: 16 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.1 }}
          transition={{ duration: 0.45 }}
          className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 text-center"
        >
          <span className="text-[10px] font-bold uppercase tracking-[0.2em] text-sky-400 mb-3 block">
            The Philosophy of ClearPath
          </span>
          <blockquote className="text-xl sm:text-2xl font-medium text-slate-100 leading-relaxed italic max-w-2xl mx-auto">
            "A career is not merely a sequence of compensation brackets; it is the deliberate application of your cognitive temperament to problems that matter."
          </blockquote>
          <p className="text-xs font-semibold text-slate-400 mt-4 tracking-wide uppercase">
            ClearPath Academic Directorate • Open Guidance Standard
          </p>
        </motion.div>
      </section>

      {/* ========================================================================= */}
      {/* 4. FEATURED CAREER SHOWCASE WITH 3D PERSPECTIVE TILT & FIELD COLORS       */}
      {/* ========================================================================= */}
      <section className="py-20 lg:py-24 bg-[#0B0E24] border-b border-white/10">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex flex-col sm:flex-row sm:items-end justify-between mb-12 gap-4">
            <div>
              <p className="text-xs font-bold uppercase tracking-widest text-sky-400">
                Master Catalog
              </p>
              <h2 className="text-3xl sm:text-4xl font-extrabold text-white mt-2 tracking-tight">
                Featured high-impact career pathways
              </h2>
              <p className="text-slate-300 text-sm sm:text-base mt-2">
                82 verified specializations spanning Software/AI, Core Engineering, Govt &amp; Defence, Aviation, Medicine, Law, and Finance.
              </p>
            </div>
            <Link
              to="/careers"
              onClick={() => soundEngine.playPop()}
              className="text-sm font-semibold text-sky-400 hover:text-sky-300 flex items-center gap-1.5 shrink-0"
            >
              <span>View all 82+ careers</span>
              <ArrowRight className="w-4 h-4" />
            </Link>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {featuredCareers.map((career, idx) => {
              const theme = getFieldTheme(career.category);
              return (
                <motion.div
                  key={career.id}
                  initial={{ opacity: 0, y: 18 }}
                  whileInView={{ opacity: 1, y: 0 }}
                  viewport={{ once: true, amount: 0.05 }}
                  transition={{ duration: 0.35, delay: idx * 0.04 }}
                >
                  <Tilt3DCard
                    maxTilt={6}
                    cursorLabel="Explore"
                    cursorColor={theme.accentHex}
                    glowColor={theme.glow}
                    className="pro-card rounded-2xl overflow-hidden flex flex-col justify-between group"
                  >
                    <div>
                      <div className={`h-1.5 w-full bg-gradient-to-r ${theme.gradient}`} />
                      <div className="p-6">
                        <div className="flex items-center justify-between gap-2 mb-3">
                          <span className="text-xs font-semibold text-sky-300 bg-sky-500/15 px-2.5 py-1 rounded-md border border-sky-400/25">
                            {career.category}
                          </span>
                          <span className="text-xs font-medium text-emerald-300 bg-emerald-500/15 px-2.5 py-0.5 rounded-full border border-emerald-400/25">
                            {career.growthRate.split('(')[0].trim()}
                          </span>
                        </div>

                        <Link to={`/career/${career.id}`} onClick={() => soundEngine.playPop()}>
                          <h3 className="text-lg font-bold text-white group-hover:text-sky-300 transition-colors">
                            {career.name}
                          </h3>
                        </Link>
                        <p className="text-xs text-slate-300 mt-2 line-clamp-2 leading-relaxed">
                          {career.description}
                        </p>

                        <div className="flex flex-wrap gap-1.5 mt-4">
                          {career.skills.slice(0, 3).map((skill, sIdx) => (
                            <span key={sIdx} className="text-[11px] font-medium bg-white/10 text-slate-200 px-2 py-0.5 rounded border border-white/10">
                              {skill}
                            </span>
                          ))}
                        </div>
                      </div>
                    </div>

                    <div className="px-6 py-4 bg-[#080B1D]/80 border-t border-white/10 flex items-center justify-between gap-3">
                      <div>
                        <span className="text-[11px] text-slate-400 block">Avg. India Package</span>
                        <span className="text-xs font-bold text-white font-mono">{career.averageSalaryInr}</span>
                      </div>

                      <div className="flex items-center gap-2">
                        <button
                          type="button"
                          onClick={() => {
                            soundEngine.playPop();
                            const vid = resolvePrimaryVideo(career);
                            openInAppVideo(
                              vid.title || career.name,
                              vid.embedId,
                              vid.url,
                              'YouTube',
                              career.youtubeSearchQuery,
                              career,
                              'youtube'
                            );
                          }}
                          className="p-2 rounded-lg bg-rose-500/15 text-rose-300 hover:bg-rose-500/25 border border-rose-400/30 transition-colors cursor-pointer"
                          title="Watch Video Tutorials"
                        >
                          <Play className="w-3.5 h-3.5 fill-current" />
                        </button>
                        <Link
                          to={`/career/${career.id}`}
                          onClick={() => soundEngine.playPop(1.05)}
                          className="px-3.5 py-1.5 rounded-lg bg-brand-600 hover:bg-brand-500 text-white text-xs font-semibold flex items-center gap-1 transition-colors"
                          title="View Career Roadmap"
                        >
                          <span>Roadmap</span>
                          <ArrowRight className="w-3 h-3" />
                        </Link>
                      </div>
                    </div>
                  </Tilt3DCard>
                </motion.div>
              );
            })}
          </div>
        </div>
      </section>

      {/* ========================================================================= */}
      {/* 5. COSMIC CTA SECTION                                                     */}
      {/* ========================================================================= */}
      <section className="py-20 bg-gradient-to-br from-[#0F1435] via-[#151D4A] to-[#1D4ED8]/35 text-white relative overflow-hidden">
        <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 text-center relative z-10">
          <div className="w-12 h-12 rounded-2xl bg-white/10 border border-white/15 text-sky-300 flex items-center justify-center mx-auto mb-5 shadow-inner">
            <Layers className="w-6 h-6" />
          </div>
          <h2 className="text-3xl sm:text-4xl font-extrabold tracking-tight text-white">
            Map your academic career with absolute clarity.
          </h2>
          <p className="mt-3 text-sm sm:text-base text-slate-200 max-w-xl mx-auto leading-relaxed">
            Take the 36-Trait Industry Assessment in under 3 minutes. Unlock your Top 10 domain-matched careers, compensation benchmarks, and 4-phase roadmaps.
          </p>
          <div className="mt-8 flex flex-wrap items-center justify-center gap-3">
            <Link
              to="/assessment"
              onClick={() => soundEngine.playSparkle()}
              className="px-7 py-3.5 rounded-xl bg-amber-400 hover:bg-amber-300 text-slate-950 font-bold text-sm border-b-4 border-amber-600 tactile-btn flex items-center gap-2"
            >
              <span>Start Free 36-Trait Matrix</span>
              <ArrowRight className="w-4 h-4" />
            </Link>
            <Link
              to="/register"
              onClick={() => soundEngine.playPop()}
              className="px-7 py-3.5 rounded-xl bg-white/10 hover:bg-white/15 text-white font-semibold text-sm border border-white/20 transition-colors"
            >
              Create Free Student Account
            </Link>
          </div>
        </div>
      </section>
    </div>
  );
}
