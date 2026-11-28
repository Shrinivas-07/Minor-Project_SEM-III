import React, { useState, useMemo, useDeferredValue } from 'react';
import { Link } from 'react-router-dom';
import {
  Play, Search, ExternalLink, Clock, Layers, BookOpen,
  Globe, Youtube, Copy, Check, ArrowRight, Sparkles, LayoutGrid, ListFilter
} from 'lucide-react';
import { resourcesData } from '../data/resourcesData';
import { careersData } from '../data/careersData';
import { useAssessment } from '../context/AssessmentContext';
import { CATEGORY_META } from '../utils/categoryMeta';
import { trackChromaGlow } from '../utils/pointerGlow';
import {
  resolvePrimaryVideo,
  getYoutubeWatchUrl,
  getYoutubeSearchUrl,
} from '../utils/youtube';

const RESOURCE_TYPES = [
  { key: 'All', label: 'All Resources' },
  { key: 'video', label: 'Videos' },
  { key: 'roadmap', label: 'Roadmaps' },
  { key: 'course', label: 'Courses' },
  { key: 'guide', label: 'Guides' },
];

export default function ResourcesPage() {
  const { openInAppVideo, openInAppRoadmap } = useAssessment();
  const [search, setSearch] = useState('');
  const deferredSearch = useDeferredValue(search);
  const [selectedType, setSelectedType] = useState('All');
  const [selectedCategory, setSelectedCategory] = useState('All');
  const [viewLayout, setViewLayout] = useState('byCareer'); // 'byCareer' | 'cards'
  const [copiedId, setCopiedId] = useState(null);

  const categories = useMemo(() => {
    const orderedKeys = Object.keys(CATEGORY_META).filter((k) => k === 'All' || careersData.some((c) => c.category === k));
    const extras = careersData.map((c) => c.category).filter((cat) => !orderedKeys.includes(cat));
    return [...orderedKeys, ...Array.from(new Set(extras))];
  }, []);

  // Flatten ALL 82 careers + standalone featured resources into clean searchable records
  const allFlatResources = useMemo(() => {
    const items = [];

    careersData.forEach((career) => {
      const primaryVideo = resolvePrimaryVideo(career);
      const watchUrl = getYoutubeWatchUrl(primaryVideo.embedId, primaryVideo.url);

      // 1. Video Resource (every career)
      items.push({
        id: `career-video-${career.id}`,
        careerId: career.id,
        careerName: career.name,
        category: career.category,
        type: 'video',
        title: primaryVideo.title || `${career.name} Complete Video Guide`,
        description: career.tagline || career.description,
        url: watchUrl,
        embedId: primaryVideo.embedId,
        channel: primaryVideo.channel || 'YouTube',
        duration: 'In-App HD Video',
        career,
      });

      // 2. Roadmap Resource (every career)
      items.push({
        id: `career-roadmap-${career.id}`,
        careerId: career.id,
        careerName: career.name,
        category: career.category,
        type: 'roadmap',
        title: `${career.name} — 4-Phase Syllabus Roadmap`,
        description: (career.roadmap || []).map((p) => p.phase).join(' • ') || career.description,
        url: `/career/${career.id}`,
        duration: `${career.roadmap?.length || 4} Phases`,
        career,
      });

      // 3. Course Resources (all accredited courses per career)
      (career.courses || []).forEach((course, cIdx) => {
        items.push({
          id: `career-course-${career.id}-${cIdx}`,
          careerId: career.id,
          careerName: career.name,
          category: career.category,
          type: 'course',
          title: course.name,
          description: `${career.name} • Platform: ${course.platform} (${course.provider})`,
          url: course.url,
          platform: course.platform,
          provider: course.provider,
          freeOption: course.freeOption,
          duration: course.freeOption ? 'Free Audit Available' : 'Self-paced Course',
          career,
        });
      });

      // 4. Official Guide & Regulatory Documentation (every career)
      (career.knowledge || []).forEach((guide, gIdx) => {
        items.push({
          id: `career-guide-${career.id}-${gIdx}`,
          careerId: career.id,
          careerName: career.name,
          category: career.category,
          type: 'guide',
          title: guide.title,
          description: `${career.name} — ${guide.desc || 'Official reference & standards documentation.'}`,
          url: guide.url,
          guideType: guide.type,
          duration: guide.type || 'Official Guide',
          career,
        });
      });
    });

    // Include standalone non-duplicate roadmap/guide cards from resourcesData.js (e.g., roadmap.sh)
    resourcesData.forEach((resItem) => {
      if (resItem.type === 'roadmap' || resItem.type === 'guide') {
        items.push({
          id: `featured-${resItem.id}`,
          careerId: null,
          careerName: 'Featured Industry Guide',
          category: resItem.category,
          type: resItem.type,
          title: resItem.title,
          description: resItem.description,
          url: resItem.url,
          embedId: resItem.embedId || null,
          duration: resItem.duration || 'Interactive Guide',
          career: null,
        });
      }
    });

    return items;
  }, []);

  // Careers filtered by category & search for the "By Career (All 4 Types)" matrix view
  const filteredCareers = useMemo(() => {
    const q = deferredSearch.toLowerCase().trim();
    return careersData.filter((career) => {
      const matchesCat = selectedCategory === 'All' || career.category === selectedCategory;
      if (!matchesCat) return false;
      if (!q) return true;

      const primaryVideo = resolvePrimaryVideo(career);
      const inCareer =
        career.name.toLowerCase().includes(q) ||
        career.category.toLowerCase().includes(q) ||
        career.description.toLowerCase().includes(q) ||
        (career.skills || []).some((s) => s.toLowerCase().includes(q));
      const inVideo = (primaryVideo.title || '').toLowerCase().includes(q) || primaryVideo.url.toLowerCase().includes(q);
      const inCourses = (career.courses || []).some((c) => c.name.toLowerCase().includes(q) || c.platform.toLowerCase().includes(q));
      const inGuides = (career.knowledge || []).some((g) => g.title.toLowerCase().includes(q));
      const inRoadmap = (career.roadmap || []).some((p) => p.phase.toLowerCase().includes(q));
      return inCareer || inVideo || inCourses || inGuides || inRoadmap;
    });
  }, [selectedCategory, deferredSearch]);

  // Flat items filtered by category, type, and search
  const filteredItems = useMemo(() => {
    const q = deferredSearch.toLowerCase().trim();
    return allFlatResources.filter((item) => {
      const matchesType = selectedType === 'All' || item.type.toLowerCase() === selectedType.toLowerCase();
      const matchesCat = selectedCategory === 'All' || item.category === selectedCategory;
      if (!matchesType || !matchesCat) return false;
      if (!q) return true;
      return (
        item.title.toLowerCase().includes(q) ||
        item.description.toLowerCase().includes(q) ||
        item.category.toLowerCase().includes(q) ||
        (item.careerName || '').toLowerCase().includes(q) ||
        (item.url || '').toLowerCase().includes(q)
      );
    });
  }, [allFlatResources, selectedType, selectedCategory, deferredSearch]);

  // Dynamic top-right YouTube search query based on active context
  const topRightYoutubeQuery = useMemo(() => {
    const q = search.trim();
    if (q) return `${q} complete roadmap course tutorial`;
    if (selectedCategory !== 'All') return `${selectedCategory} career roadmap tutorial full course`;
    return 'high demand career roadmaps software engineering upsc finance courses';
  }, [search, selectedCategory]);

  const handleCopyUrl = (id, url) => {
    navigator.clipboard.writeText(url);
    setCopiedId(id);
    setTimeout(() => setCopiedId(null), 1600);
  };

  const handleWatchCareerVideo = (career, customTitle = null, customEmbedId = null, customUrl = null) => {
    const vid = resolvePrimaryVideo(career, customEmbedId, customUrl, customTitle || career?.name);
    openInAppVideo(
      vid.title || customTitle || career?.name,
      vid.embedId,
      vid.url,
      'YouTube',
      career?.youtubeSearchQuery || vid.query,
      career,
      'youtube'
    );
  };

  // Switch automatically to individual cards when a specific resource type pill is clicked,
  // or keep grouped matrix when on 'All' + 'byCareer'
  const showGroupedMatrix = selectedType === 'All' && viewLayout === 'byCareer';

  return (
    <div className="min-h-screen bg-slate-50 py-10">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">

        {/* ===================================================================== */}
        {/* HEADER WITH TOP-RIGHT "SEARCH ON YOUTUBE" SECTION                     */}
        {/* ===================================================================== */}
        <div className="flex flex-col lg:flex-row lg:items-end justify-between gap-6 mb-8">
          <div className="max-w-3xl">
            <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-white border border-slate-200 text-slate-700 text-xs font-semibold mb-3">
              <span className="w-1.5 h-1.5 rounded-full bg-brand-600 animate-pulse" />
              <span>Learning Directory • All {careersData.length} Industry Pathways Covered</span>
            </div>
            <h1 className="text-3xl sm:text-4xl font-extrabold text-slate-900 tracking-tight mt-1">
              Guides, roadmaps, courses &amp; verified video library
            </h1>
            <p className="text-slate-600 text-sm mt-2 leading-relaxed">
              Browse every industry field and access each career&apos;s verified in-app YouTube video link, 4-phase roadmap, university courses, and official guides.
            </p>
          </div>

          {/* Top-Right Search on YouTube Section (matching Career Page resource section) */}
          <div className="bg-white rounded-2xl p-4 border border-slate-200 shadow-card flex flex-col sm:flex-row lg:flex-col items-stretch sm:items-center lg:items-end justify-between gap-2.5 shrink-0 lg:max-w-xs w-full lg:w-auto">
            <div className="lg:text-right">
              <span className="text-[10px] font-bold uppercase tracking-wider text-rose-600 flex items-center lg:justify-end gap-1">
                <Youtube className="w-3.5 h-3.5" /> Live YouTube Exploration
              </span>
              <p className="text-[11px] text-slate-500 mt-0.5 truncate max-w-[260px]">
                Topic: <strong className="text-slate-700">{search.trim() || (selectedCategory !== 'All' ? selectedCategory : 'All Career Fields')}</strong>
              </p>
            </div>
            <a
              href={getYoutubeSearchUrl(topRightYoutubeQuery)}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center justify-center gap-1.5 px-4 py-2 rounded-xl bg-rose-50 hover:bg-rose-100 text-rose-700 border border-rose-200 text-xs font-bold transition-colors shrink-0"
            >
              <Search className="w-3.5 h-3.5" />
              <span>Search on YouTube</span>
              <ExternalLink className="w-3.5 h-3.5" />
            </a>
          </div>
        </div>

        {/* ===================================================================== */}
        {/* INDUSTRY-WISE CATEGORY CAROUSEL ON TOP WITH CHROMATIC BORDER GLOW     */}
        {/* ===================================================================== */}
        <div className="flex overflow-x-auto gap-3 pt-1.5 pb-3.5 mb-7 border-b border-slate-200 no-scrollbar">
          {categories.map((cat) => {
            const meta = CATEGORY_META[cat] || { icon: Sparkles, label: cat };
            const Icon = meta.icon;
            const isSelected = selectedCategory === cat;
            const count = cat === 'All'
              ? careersData.length
              : careersData.filter((c) => c.category === cat).length;

            return (
              <button
                key={cat}
                type="button"
                onClick={() => setSelectedCategory(cat)}
                onMouseMove={trackChromaGlow}
                className={`chroma-tab flex flex-col items-center justify-center gap-1.5 px-4 py-3 rounded-2xl whitespace-nowrap cursor-pointer min-w-[105px] ${
                  isSelected
                    ? 'chroma-tab-active bg-white border border-transparent text-slate-950 font-bold'
                    : 'bg-white/80 hover:bg-white border border-slate-200/80 text-slate-600 hover:text-slate-900'
                }`}
              >
                <Icon className={`w-5 h-5 transition-colors duration-150 ${isSelected ? 'text-brand-600' : 'text-slate-400'}`} />
                <span className="text-[11px] leading-tight text-center">{meta.label}</span>
                <span className={`text-[10px] px-1.5 py-0.5 rounded-full font-mono transition-colors duration-150 ${
                  isSelected ? 'bg-slate-900 text-white' : 'bg-slate-100 text-slate-500'
                }`}>
                  {count}
                </span>
              </button>
            );
          })}
        </div>

        {/* ===================================================================== */}
        {/* FILTER & TYPE CONTROLS                                                */}
        {/* ===================================================================== */}
        <div className="bg-white rounded-2xl p-4 border border-slate-200 shadow-card mb-6 flex flex-col lg:flex-row gap-4 items-center justify-between">
          <div className="relative w-full lg:w-80">
            <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search career, YouTube link, course, guide..."
              className="w-full pl-10 pr-4 py-2 rounded-xl bg-slate-50 border border-slate-200 text-xs sm:text-sm text-slate-800 placeholder-slate-400 focus:outline-none focus:border-brand-600 focus:bg-white transition-colors duration-150"
            />
          </div>

          <div className="flex flex-wrap items-center justify-between lg:justify-end gap-2 w-full lg:w-auto">
            <div className="flex flex-wrap items-center gap-2">
              {RESOURCE_TYPES.map((t) => {
                const countForType = allFlatResources.filter((r) => {
                  const catOk = selectedCategory === 'All' || r.category === selectedCategory;
                  return catOk && (t.key === 'All' || r.type === t.key);
                }).length;
                return (
                  <button
                    key={t.key}
                    type="button"
                    onClick={() => setSelectedType(t.key)}
                    onMouseMove={trackChromaGlow}
                    className={`chroma-tab px-3 py-1.5 rounded-xl text-xs font-semibold cursor-pointer flex items-center gap-1.5 border ${
                      selectedType === t.key
                        ? 'chroma-tab-active bg-slate-900 border-transparent text-white'
                        : 'bg-slate-100 hover:bg-white text-slate-600 hover:text-slate-900 border-transparent'
                    }`}
                  >
                    <span>{t.label}</span>
                    <span className={`text-[10px] px-1.5 py-0.2 rounded-full font-mono ${
                      selectedType === t.key ? 'bg-white/20 text-white' : 'bg-white text-slate-500'
                    }`}>
                      {countForType}
                    </span>
                  </button>
                );
              })}
            </div>

            {selectedType === 'All' && (
              <div className="bg-slate-100 p-1 rounded-xl flex items-center ml-auto lg:ml-2">
                <button
                  type="button"
                  onClick={() => setViewLayout('byCareer')}
                  className={`px-2.5 py-1 rounded-lg text-[11px] font-semibold flex items-center gap-1 cursor-pointer transition-colors ${
                    viewLayout === 'byCareer' ? 'bg-white text-slate-900 shadow-2xs' : 'text-slate-500 hover:text-slate-800'
                  }`}
                  title="Show Video, Roadmap, Course & Guide together per career"
                >
                  <Layers className="w-3.5 h-3.5" />
                  <span>Per Career</span>
                </button>
                <button
                  type="button"
                  onClick={() => setViewLayout('cards')}
                  className={`px-2.5 py-1 rounded-lg text-[11px] font-semibold flex items-center gap-1 cursor-pointer transition-colors ${
                    viewLayout === 'cards' ? 'bg-white text-slate-900 shadow-2xs' : 'text-slate-500 hover:text-slate-800'
                  }`}
                  title="Show flat resource cards grid"
                >
                  <LayoutGrid className="w-3.5 h-3.5" />
                  <span>All Cards</span>
                </button>
              </div>
            )}
          </div>
        </div>

        {/* Status Bar */}
        <div className="flex items-center justify-between mb-6 text-xs text-slate-600 font-medium">
          <span>
            {showGroupedMatrix ? (
              <>
                Showing complete resources (Video, Roadmap, Courses &amp; Guides) for <strong className="text-slate-900">{filteredCareers.length}</strong> careers
                {selectedCategory !== 'All' && <> in <strong className="text-brand-600">{selectedCategory}</strong></>}
              </>
            ) : (
              <>
                Showing <strong className="text-slate-900">{filteredItems.length}</strong> {selectedType === 'All' ? 'resources' : `${selectedType} resources`}
                {selectedCategory !== 'All' && <> in <strong className="text-brand-600">{selectedCategory}</strong></>}
              </>
            )}
          </span>
        </div>

        {/* ===================================================================== */}
        {/* VIEW 1: ALL-CAREER RESOURCE MATRIX (VIDEO + ROADMAP + COURSE + GUIDE) */}
        {/* ===================================================================== */}
        {showGroupedMatrix ? (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            {filteredCareers.map((career) => {
              const primaryVid = resolvePrimaryVideo(career);
              const watchUrl = getYoutubeWatchUrl(primaryVid.embedId, primaryVid.url);
              const firstCourse = career.courses?.[0];
              const firstGuide = career.knowledge?.[0];
              const copyKey = `card-url-${career.id}`;

              return (
                <div
                  key={career.id}
                  className="bg-white perf-card apple-hover rounded-3xl p-6 border border-slate-200/90 hover:border-brand-300 shadow-xs flex flex-col justify-between gap-5"
                >
                  {/* Career Header */}
                  <div>
                    <div className="flex items-center justify-between gap-2 mb-2">
                      <span className="text-[11px] font-bold text-brand-700 bg-brand-50 border border-brand-100 px-2.5 py-0.5 rounded-md">
                        {career.category}
                      </span>
                      <Link
                        to={`/career/${career.id}`}
                        className="text-[11px] font-semibold text-slate-500 hover:text-brand-600 flex items-center gap-1"
                      >
                        <span>Full Dossier</span>
                        <ArrowRight className="w-3 h-3" />
                      </Link>
                    </div>
                    <h2 className="text-lg font-extrabold text-slate-900">
                      <Link to={`/career/${career.id}`} className="hover:text-brand-600 transition-colors">
                        {career.name}
                      </Link>
                    </h2>
                    <p className="text-xs text-slate-500 mt-1 line-clamp-2">{career.tagline}</p>
                  </div>

                  {/* 1. Video Block with Exact Direct YouTube Link Shown on Frontend */}
                  <div className="rounded-2xl bg-rose-50/60 border border-rose-200/80 p-4 space-y-2.5">
                    <div className="flex items-start justify-between gap-3">
                      <div className="min-w-0">
                        <span className="inline-flex items-center gap-1 text-[10px] font-bold uppercase tracking-wider text-rose-700">
                          <Youtube className="w-3.5 h-3.5" /> Video Lecture
                        </span>
                        <h3 className="text-xs sm:text-sm font-bold text-slate-900 mt-0.5 line-clamp-1">
                          {primaryVid.title}
                        </h3>
                      </div>
                      <button
                        type="button"
                        onClick={() => handleWatchCareerVideo(career, primaryVid.title, primaryVid.embedId, watchUrl)}
                        className="px-3.5 py-1.5 bg-rose-600 hover:bg-rose-500 text-white rounded-xl text-xs font-bold flex items-center gap-1.5 shadow-xs transition-colors cursor-pointer shrink-0"
                      >
                        <Play className="w-3.5 h-3.5 fill-white" />
                        <span>Watch in App</span>
                      </button>
                    </div>

                    {/* Exact pasted YouTube URL visible right on frontend card */}
                    <div className="flex items-center justify-between gap-2 bg-white rounded-xl px-3 py-1.5 border border-rose-200/70">
                      <a
                        href={watchUrl}
                        target="_blank"
                        rel="noreferrer"
                        className="text-[11px] font-mono text-brand-700 hover:text-brand-800 underline truncate"
                        title={watchUrl}
                      >
                        {watchUrl}
                      </a>
                      <div className="flex items-center gap-1 shrink-0">
                        <button
                          type="button"
                          onClick={() => handleCopyUrl(copyKey, watchUrl)}
                          className="p-1 rounded-md hover:bg-slate-100 text-slate-500 hover:text-slate-800 cursor-pointer"
                          title="Copy direct YouTube link"
                        >
                          {copiedId === copyKey ? <Check className="w-3.5 h-3.5 text-emerald-600" /> : <Copy className="w-3.5 h-3.5" />}
                        </button>
                        <a
                          href={watchUrl}
                          target="_blank"
                          rel="noreferrer"
                          className="p-1 rounded-md hover:bg-rose-50 text-rose-600"
                          title="Open this video on YouTube"
                        >
                          <ExternalLink className="w-3.5 h-3.5" />
                        </a>
                      </div>
                    </div>
                  </div>

                  {/* 2, 3, 4: Roadmap, Course & Guide Quick Links Grid */}
                  <div className="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
                    {/* Roadmap */}
                    <button
                      type="button"
                      onClick={() => openInAppRoadmap(career)}
                      className="text-left p-3 rounded-2xl bg-slate-50 hover:bg-slate-100 border border-slate-200/80 transition-colors cursor-pointer flex flex-col justify-between gap-2"
                    >
                      <div className="flex items-center gap-1.5 text-[10px] font-bold uppercase tracking-wider text-slate-600">
                        <Layers className="w-3.5 h-3.5 text-brand-600" />
                        <span>Roadmap</span>
                      </div>
                      <p className="text-xs font-semibold text-slate-800 line-clamp-2">
                        {career.roadmap?.length || 4}-Phase Syllabus Track
                      </p>
                      <span className="text-[11px] font-bold text-brand-600 inline-flex items-center gap-1">
                        Open Roadmap <ArrowRight className="w-3 h-3" />
                      </span>
                    </button>

                    {/* Course */}
                    {firstCourse ? (
                      <a
                        href={firstCourse.url}
                        target="_blank"
                        rel="noreferrer"
                        className="p-3 rounded-2xl bg-brand-50/50 hover:bg-brand-50 border border-brand-200/70 transition-colors flex flex-col justify-between gap-2"
                      >
                        <div className="flex items-center gap-1.5 text-[10px] font-bold uppercase tracking-wider text-brand-700">
                          <BookOpen className="w-3.5 h-3.5" />
                          <span>Course ({career.courses?.length || 1})</span>
                        </div>
                        <p className="text-xs font-semibold text-slate-800 line-clamp-2">
                          {firstCourse.name}
                        </p>
                        <span className="text-[11px] font-bold text-brand-700 inline-flex items-center gap-1">
                          {firstCourse.platform} <ExternalLink className="w-3 h-3" />
                        </span>
                      </a>
                    ) : (
                      <button
                        type="button"
                        onClick={() => handleWatchCareerVideo(career)}
                        className="text-left p-3 rounded-2xl bg-slate-50 border border-slate-200 flex flex-col justify-between gap-2 cursor-pointer"
                      >
                        <span className="text-[10px] font-bold uppercase text-slate-500">Course</span>
                        <span className="text-xs font-semibold text-slate-800">Open All Courses</span>
                      </button>
                    )}

                    {/* Official Guide */}
                    {firstGuide ? (
                      <a
                        href={firstGuide.url}
                        target="_blank"
                        rel="noreferrer"
                        className="p-3 rounded-2xl bg-emerald-50/50 hover:bg-emerald-50 border border-emerald-200/70 transition-colors flex flex-col justify-between gap-2"
                      >
                        <div className="flex items-center gap-1.5 text-[10px] font-bold uppercase tracking-wider text-emerald-700">
                          <Globe className="w-3.5 h-3.5" />
                          <span>Guide ({career.knowledge?.length || 1})</span>
                        </div>
                        <p className="text-xs font-semibold text-slate-800 line-clamp-2">
                          {firstGuide.title}
                        </p>
                        <span className="text-[11px] font-bold text-emerald-700 inline-flex items-center gap-1">
                          Open Guide <ExternalLink className="w-3 h-3" />
                        </span>
                      </a>
                    ) : (
                      <Link
                        to={`/career/${career.id}`}
                        className="p-3 rounded-2xl bg-emerald-50/50 hover:bg-emerald-50 border border-emerald-200/70 transition-colors flex flex-col justify-between gap-2"
                      >
                        <span className="text-[10px] font-bold uppercase text-emerald-700">Guide</span>
                        <span className="text-xs font-semibold text-slate-800">Read Career Guide</span>
                      </Link>
                    )}
                  </div>

                  {/* Quick button if career has >1 course or >1 guide */}
                  <div className="pt-3 border-t border-slate-100 flex items-center justify-between text-[11px]">
                    <span className="text-slate-400">
                      {career.courses?.length || 0} courses • {career.knowledge?.length || 0} guides • {career.roadmap?.length || 4} phases
                    </span>
                    <button
                      type="button"
                      onClick={() => openInAppVideo(
                        career.name,
                        primaryVid.embedId,
                        watchUrl,
                        'YouTube',
                        career.youtubeSearchQuery,
                        career,
                        'courses'
                      )}
                      className="text-brand-600 hover:text-brand-700 font-semibold cursor-pointer"
                    >
                      View All Courses &amp; Guides
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        ) : (
          /* ===================================================================== */
          /* VIEW 2: FILTERED RESOURCE CARDS GRID (VIDEO / ROADMAP / COURSE / GUIDE) */
          /* ===================================================================== */
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {filteredItems.map((item) => {
              const copyKey = `flat-${item.id}`;
              return (
                <div
                  key={item.id}
                  className="bg-white perf-card apple-hover rounded-3xl p-6 border border-slate-200/80 hover:border-brand-300 shadow-xs flex flex-col justify-between group"
                >
                  <div>
                    <div className="flex items-center justify-between gap-2 mb-3">
                      <span className="text-[11px] font-bold text-brand-600 bg-brand-50 px-2.5 py-1 rounded-md truncate">
                        {item.category}
                      </span>
                      <span className="text-xs font-semibold uppercase text-slate-400 tracking-wider shrink-0">
                        {item.type}
                      </span>
                    </div>

                    {item.careerName && (
                      <span className="text-[11px] font-semibold text-slate-500 block mb-1">
                        {item.careerName}
                      </span>
                    )}

                    <h3 className="text-base font-bold text-slate-900 group-hover:text-brand-600 transition-colors">
                      {item.title}
                    </h3>
                    <p className="text-xs text-slate-500 mt-2 line-clamp-3 leading-relaxed">
                      {item.description}
                    </p>

                    {/* Visible direct YouTube video link on every Video Card */}
                    {item.type === 'video' && item.url && (
                      <div className="mt-3 p-2.5 rounded-xl bg-rose-50/70 border border-rose-200/80 flex items-center justify-between gap-2">
                        <a
                          href={item.url}
                          target="_blank"
                          rel="noreferrer"
                          className="text-[11px] font-mono text-brand-700 hover:text-brand-800 underline truncate"
                          title={item.url}
                        >
                          {item.url}
                        </a>
                        <div className="flex items-center gap-1 shrink-0">
                          <button
                            type="button"
                            onClick={() => handleCopyUrl(copyKey, item.url)}
                            className="p-1 rounded hover:bg-white text-slate-500 hover:text-slate-800 cursor-pointer"
                            title="Copy direct YouTube URL"
                          >
                            {copiedId === copyKey ? <Check className="w-3.5 h-3.5 text-emerald-600" /> : <Copy className="w-3.5 h-3.5" />}
                          </button>
                          <a
                            href={item.url}
                            target="_blank"
                            rel="noreferrer"
                            className="p-1 rounded hover:bg-white text-rose-600"
                            title="Open video on YouTube"
                          >
                            <ExternalLink className="w-3.5 h-3.5" />
                          </a>
                        </div>
                      </div>
                    )}
                  </div>

                  <div className="mt-6 pt-4 border-t border-slate-100 flex items-center justify-between gap-2">
                    <span className="text-xs text-slate-400 font-medium flex items-center gap-1 truncate">
                      <Clock className="w-3.5 h-3.5 text-slate-400 shrink-0" />
                      <span className="truncate">{item.duration || 'Self-paced'}</span>
                    </span>

                    {item.type === 'video' ? (
                      <button
                        type="button"
                        onClick={() => openInAppVideo(
                          item.title,
                          item.embedId,
                          item.url,
                          'YouTube',
                          item.career?.youtubeSearchQuery || `${item.title} complete tutorial course`,
                          item.career,
                          'youtube'
                        )}
                        className="px-4 py-2 bg-rose-600 hover:bg-rose-500 text-white rounded-xl text-xs font-semibold flex items-center gap-1.5 shadow-xs transition-colors cursor-pointer shrink-0"
                      >
                        <Play className="w-3.5 h-3.5 fill-white" />
                        <span>Watch in App</span>
                      </button>
                    ) : item.type === 'roadmap' && item.career ? (
                      <button
                        type="button"
                        onClick={() => openInAppRoadmap(item.career)}
                        className="px-4 py-2 bg-slate-900 hover:bg-slate-800 text-white rounded-xl text-xs font-semibold flex items-center gap-1.5 transition-colors cursor-pointer shrink-0"
                      >
                        <Layers className="w-3.5 h-3.5" />
                        <span>Open Roadmap</span>
                      </button>
                    ) : (
                      <a
                        href={item.url}
                        target="_blank"
                        rel="noreferrer"
                        className="px-4 py-2 bg-slate-100 hover:bg-brand-50 text-slate-700 hover:text-brand-600 rounded-xl text-xs font-semibold flex items-center gap-1.5 transition-colors cursor-pointer shrink-0"
                      >
                        <span>{item.type === 'course' ? 'Start Course' : 'Open Guide'}</span>
                        <ExternalLink className="w-3.5 h-3.5" />
                      </a>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        )}

        {/* Empty State */}
        {((showGroupedMatrix && filteredCareers.length === 0) || (!showGroupedMatrix && filteredItems.length === 0)) && (
          <div className="bg-white rounded-3xl p-12 text-center border border-slate-200 mt-6">
            <ListFilter className="w-8 h-8 text-slate-300 mx-auto mb-3" />
            <h3 className="text-base font-bold text-slate-900">No matching resources found</h3>
            <p className="text-xs text-slate-500 mt-1">Try resetting your search query or switching back to All Industries.</p>
            <button
              type="button"
              onClick={() => {
                setSearch('');
                setSelectedCategory('All');
                setSelectedType('All');
              }}
              className="mt-4 px-4 py-2 rounded-xl bg-slate-900 text-white text-xs font-semibold cursor-pointer hover:bg-slate-800"
            >
              Reset All Filters
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
