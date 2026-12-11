import React, { useState, useEffect } from 'react';
import {
  X, Play, BookOpen, Globe, ExternalLink, Film,
  MessageSquare, Copy, Check, Youtube, Search
} from 'lucide-react';
import { useAssessment } from '../../context/AssessmentContext';
import {
  extractYoutubeId,
  getYoutubeEmbedUrl,
  getYoutubeWatchUrl,
  getYoutubeSearchUrl,
  resolvePrimaryVideo,
} from '../../utils/youtube';

export default function FieldResourcesHub() {
  const { activeVideoModal, closeInAppVideo, openAiMentor } = useAssessment();

  const videoPayload = activeVideoModal.video;
  const title = videoPayload?.title || '';
  const query = videoPayload?.query || '';
  const careerData = videoPayload?.careerData || null;
  const defaultTab = videoPayload?.defaultTab || 'youtube';

  const [activeTab, setActiveTab] = useState(defaultTab);
  const [copiedUrl, setCopiedUrl] = useState(false);

  const verifiedVideos = React.useMemo(() => {
    const rawList = Array.isArray(careerData?.featuredVideos) ? careerData.featuredVideos : [];
    const seen = new Set();
    const list = [];

    const primary = resolvePrimaryVideo(
      careerData,
      videoPayload?.embedId,
      videoPayload?.url,
      title
    );
    if (primary?.embedId) {
      seen.add(primary.embedId);
      list.push(primary);
    }

    for (const item of rawList) {
      const id = extractYoutubeId(item?.embedId) || extractYoutubeId(item?.url);
      if (id && !seen.has(id)) {
        seen.add(id);
        list.push({
          embedId: id,
          url: getYoutubeWatchUrl(id, item.url),
          title: item.title || title,
          channel: item.channel || 'YouTube',
          query: item.query || careerData?.youtubeSearchQuery,
        });
      }
    }
    return list;
  }, [careerData, videoPayload?.embedId, videoPayload?.url, title]);

  const [activeVideo, setActiveVideo] = useState(() => verifiedVideos[0] || null);

  useEffect(() => {
    setActiveTab(defaultTab);
    setActiveVideo(verifiedVideos[0] || null);
    setCopiedUrl(false);
  }, [activeVideoModal.isOpen, title, videoPayload?.embedId, videoPayload?.url, defaultTab, verifiedVideos]);

  if (!activeVideoModal.isOpen || !videoPayload) return null;

  const activeEmbedId = activeVideo?.embedId || verifiedVideos[0]?.embedId;
  const directYoutubeWatchUrl = getYoutubeWatchUrl(activeEmbedId, activeVideo?.url || videoPayload.url);
  const searchQueryText = query || activeVideo?.query || careerData?.youtubeSearchQuery || `${title} complete course tutorial roadmap`;
  const directYoutubeSearchUrl = getYoutubeSearchUrl(searchQueryText);

  const quickVideoSearches = [
    { label: 'Complete Roadmap', q: `${careerData?.name || title} roadmap 2026 complete guide` },
    { label: 'Beginner Crash Course', q: `${careerData?.name || title} full tutorial for beginners` },
    { label: 'Projects & Portfolio', q: `${careerData?.name || title} real world portfolio projects` },
    { label: 'Salary & Day in Life', q: `${careerData?.name || title} day in the life salary review` },
  ];

  const coursesList = careerData?.courses || [
    { name: `${title} Professional Certificate`, platform: 'Coursera', url: `https://www.coursera.org/search?query=${encodeURIComponent(title)}`, provider: 'Top Universities', freeOption: true },
    { name: 'Practical Hands-on Projects & Micro-Courses', platform: 'freeCodeCamp / Kaggle', url: 'https://www.freecodecamp.org/', provider: 'Community Learning', freeOption: true },
    { name: 'Comprehensive Subject Guides & Practice', platform: 'GeeksforGeeks', url: 'https://www.geeksforgeeks.org/', provider: 'GeeksforGeeks', freeOption: true },
    { name: 'Academic Video Lectures', platform: 'NPTEL / Swayam (Govt of India)', url: 'https://swayam.gov.in/', provider: 'IITs & IISc', freeOption: true },
  ];

  const knowledgeList = careerData?.knowledge || [
    { title: `Wikipedia: ${title}`, url: `https://en.wikipedia.org/wiki/Special:Search?search=${encodeURIComponent(title)}`, type: 'Encyclopedia', desc: 'Detailed encyclopedic overview of history, theories, and industry standards.' },
    { title: 'Interactive Developer & Career Roadmap', url: 'https://roadmap.sh', type: 'Visual Guide', desc: 'Step-by-step role guides, prerequisites, and modern competency benchmarks.' },
    { title: 'Investopedia / Regulatory Insights', url: 'https://www.investopedia.com', type: 'Industry Standards', desc: 'Industry terminology, market compensation benchmarks, and career progression rules.' },
  ];

  const handleCopyYoutubeUrl = () => {
    navigator.clipboard.writeText(directYoutubeWatchUrl);
    setCopiedUrl(true);
    setTimeout(() => setCopiedUrl(false), 1800);
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-3 sm:p-5 bg-slate-950/85 backdrop-blur-md animate-in fade-in duration-200"
      onClick={closeInAppVideo}
    >
      <div
        className="w-full max-w-5xl bg-[#0B0F26] text-slate-100 rounded-3xl shadow-2xl border border-white/15 overflow-hidden flex flex-col max-h-[92vh] animate-in zoom-in-95 duration-200"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Top Header */}
        <div className="px-6 py-4 border-b border-white/10 bg-[#0F1432] flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-3 min-w-0">
            <div className="w-10 h-10 rounded-xl bg-brand-600 text-white flex items-center justify-center shrink-0">
              <Film className="w-5 h-5 text-white" />
            </div>
            <div className="min-w-0">
              <div className="flex items-center gap-2">
                <span className="text-[10px] font-semibold uppercase tracking-wider text-sky-300 bg-sky-500/15 border border-sky-400/25 px-2 py-0.5 rounded">
                  Learning Resource Center
                </span>
                {careerData?.category && (
                  <span className="text-[11px] text-slate-300 font-medium truncate">
                    {careerData.category}
                  </span>
                )}
              </div>
              <h2 className="text-base sm:text-lg font-bold text-white truncate max-w-md sm:max-w-xl">
                {activeVideo?.title || careerData?.name || title}
              </h2>
            </div>
          </div>

          <div className="flex items-center gap-2 ml-auto">
            <a
              href={directYoutubeSearchUrl}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-rose-500/20 hover:bg-rose-500/30 text-rose-200 border border-rose-400/35 text-xs font-semibold transition-colors"
            >
              <Search className="w-3.5 h-3.5" />
              <span>Search on YouTube</span>
              <ExternalLink className="w-3 h-3" />
            </a>

            <button
              onClick={() => {
                closeInAppVideo();
                openAiMentor(careerData || { name: title });
              }}
              className="hidden sm:flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-white/10 text-slate-100 hover:bg-white/15 border border-white/15 text-xs font-semibold transition-colors cursor-pointer"
            >
              <MessageSquare className="w-3.5 h-3.5 text-sky-400" />
              <span>Ask Career Advisor</span>
            </button>

            <button
              onClick={closeInAppVideo}
              className="p-2 rounded-xl text-slate-400 hover:text-white hover:bg-white/10 transition-colors cursor-pointer"
              aria-label="Close Resource Hub"
            >
              <X className="w-5 h-5" />
            </button>
          </div>
        </div>

        {/* Resource Type Tabs */}
        <div className="flex items-center gap-2 px-6 pt-3 pb-2 bg-[#0A0E24] border-b border-white/10 overflow-x-auto">
          <button
            onClick={() => setActiveTab('youtube')}
            className={`px-4 py-2 rounded-xl text-xs sm:text-sm font-bold flex items-center gap-2 transition-all cursor-pointer whitespace-nowrap ${
              activeTab === 'youtube'
                ? 'bg-rose-600 text-white shadow-xs'
                : 'bg-[#121738] text-slate-300 hover:text-white border border-white/10'
            }`}
          >
            <Play className="w-4 h-4 fill-current" />
            <span>1. In-App Video Player</span>
          </button>

          <button
            onClick={() => setActiveTab('courses')}
            className={`px-4 py-2 rounded-xl text-xs sm:text-sm font-bold flex items-center gap-2 transition-all cursor-pointer whitespace-nowrap ${
              activeTab === 'courses'
                ? 'bg-brand-600 text-white shadow-xs'
                : 'bg-[#121738] text-slate-300 hover:text-white border border-white/10'
            }`}
          >
            <BookOpen className="w-4 h-4" />
            <span>2. Top Course Platforms ({coursesList.length})</span>
          </button>

          <button
            onClick={() => setActiveTab('knowledge')}
            className={`px-4 py-2 rounded-xl text-xs sm:text-sm font-bold flex items-center gap-2 transition-all cursor-pointer whitespace-nowrap ${
              activeTab === 'knowledge'
                ? 'bg-emerald-600 text-white shadow-xs'
                : 'bg-[#121738] text-slate-300 hover:text-white border border-white/10'
            }`}
          >
            <Globe className="w-4 h-4" />
            <span>3. Guides &amp; General Knowledge</span>
          </button>
        </div>

        {/* Tab Content Body */}
        <div className="flex-1 overflow-y-auto p-4 sm:p-6 bg-[#070918]">
          {activeTab === 'youtube' && (
            <div className="space-y-4">
              <div className="relative aspect-video w-full bg-black rounded-2xl overflow-hidden shadow-lg border border-white/15">
                <iframe
                  key={activeEmbedId}
                  className="w-full h-full"
                  src={getYoutubeEmbedUrl(activeEmbedId, { autoplay: true })}
                  title={activeVideo?.title || title}
                  referrerPolicy="strict-origin-when-cross-origin"
                  allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
                  allowFullScreen
                />
              </div>

              <div className="pro-card rounded-2xl p-4 space-y-4">
                <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center gap-2 mb-1">
                      <span className="inline-flex items-center gap-1 text-[10px] font-bold uppercase tracking-wider text-rose-300 bg-rose-500/20 px-2 py-0.5 rounded">
                        <Youtube className="w-3 h-3" /> Direct YouTube Link Playing
                      </span>
                      {activeVideo?.channel && (
                        <span className="text-[11px] font-medium text-slate-300">
                          Channel: {activeVideo.channel}
                        </span>
                      )}
                    </div>
                    <a
                      href={directYoutubeWatchUrl}
                      target="_blank"
                      rel="noreferrer"
                      className="text-xs font-mono text-sky-300 hover:text-sky-200 underline break-all"
                    >
                      {directYoutubeWatchUrl}
                    </a>
                  </div>

                  <div className="flex items-center gap-2 shrink-0">
                    <button
                      type="button"
                      onClick={handleCopyYoutubeUrl}
                      className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-white/10 hover:bg-white/15 text-slate-100 text-xs font-semibold transition-colors cursor-pointer"
                    >
                      {copiedUrl ? <Check className="w-3.5 h-3.5 text-emerald-400" /> : <Copy className="w-3.5 h-3.5" />}
                      <span>{copiedUrl ? 'Copied' : 'Copy Link'}</span>
                    </button>
                    <a
                      href={directYoutubeWatchUrl}
                      target="_blank"
                      rel="noreferrer"
                      className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl bg-rose-600 hover:bg-rose-500 text-white text-xs font-semibold transition-colors"
                    >
                      <span>Open on YouTube</span>
                      <ExternalLink className="w-3.5 h-3.5" />
                    </a>
                  </div>
                </div>

                {verifiedVideos.length > 1 && (
                  <div className="pt-3 border-t border-white/10">
                    <p className="text-[11px] font-bold uppercase tracking-wider text-slate-300 mb-2">
                      Switch Verified Video Tutorial
                    </p>
                    <div className="flex flex-wrap gap-2">
                      {verifiedVideos.map((vid) => (
                        <button
                          key={vid.embedId}
                          type="button"
                          onClick={() => setActiveVideo(vid)}
                          className={`px-3 py-1.5 rounded-xl text-xs font-medium border transition-all cursor-pointer text-left ${
                            activeEmbedId === vid.embedId
                              ? 'bg-rose-500/20 text-rose-200 border-rose-400/40 font-bold'
                              : 'bg-white/5 text-slate-300 hover:bg-white/10 border-white/10'
                          }`}
                        >
                          {vid.title}
                        </button>
                      ))}
                    </div>
                  </div>
                )}

                <div className="pt-3 border-t border-white/10 flex flex-col sm:flex-row sm:items-center justify-between gap-2">
                  <span className="text-[11px] font-semibold text-slate-300">
                    Explore more on YouTube:
                  </span>
                  <div className="flex flex-wrap gap-2">
                    {quickVideoSearches.map((item, idx) => (
                      <a
                        key={idx}
                        href={getYoutubeSearchUrl(item.q)}
                        target="_blank"
                        rel="noreferrer"
                        className="inline-flex items-center gap-1 px-3 py-1 rounded-xl text-xs font-medium bg-white/5 hover:bg-rose-500/20 text-slate-200 hover:text-rose-200 border border-white/10 hover:border-rose-400/35 transition-colors"
                      >
                        <span>{item.label}</span>
                        <ExternalLink className="w-3 h-3" />
                      </a>
                    ))}
                  </div>
                </div>
              </div>
            </div>
          )}

          {activeTab === 'courses' && (
            <div className="space-y-4">
              <div className="bg-blue-500/15 border border-blue-400/30 rounded-2xl p-4 text-xs text-slate-100 flex items-center justify-between">
                <div>
                  <strong>Curated Multi-Platform Course Catalog:</strong> Learn through verified courses from top universities and global tech platforms.
                </div>
                <span className="text-[11px] font-bold bg-sky-500/25 text-sky-200 px-2 py-0.5 rounded-md">
                  Audit Free Available
                </span>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                {coursesList.map((course, idx) => (
                  <div
                    key={idx}
                    onClick={() => {
                      if (course.url) window.open(course.url, '_blank', 'noopener,noreferrer');
                    }}
                    className="pro-card rounded-2xl p-5 hover:border-sky-400/45 transition-all flex flex-col justify-between cursor-pointer group"
                  >
                    <div>
                      <div className="flex items-center justify-between mb-2">
                        <span className="text-xs font-extrabold text-sky-300 bg-sky-500/15 px-2.5 py-1 rounded-lg border border-sky-400/25">
                          {course.platform}
                        </span>
                        {course.freeOption && (
                          <span className="text-[10px] font-bold text-emerald-300 bg-emerald-500/15 px-2 py-0.5 rounded border border-emerald-400/30">
                            Free Option
                          </span>
                        )}
                      </div>
                      <h4 className="text-sm font-bold text-white group-hover:text-sky-300 transition-colors mt-1">{course.name}</h4>
                      <p className="text-xs text-slate-300 mt-1">Provider: {course.provider}</p>
                    </div>

                    <div className="mt-5 pt-3 border-t border-white/10 flex items-center justify-between">
                      <span className="text-[11px] text-slate-400">Self-Paced / Guided</span>
                      <a
                        href={course.url}
                        target="_blank"
                        rel="noreferrer"
                        onClick={(e) => e.stopPropagation()}
                        className="px-4 py-1.5 rounded-xl bg-brand-600 hover:bg-brand-500 text-white text-xs font-semibold flex items-center gap-1.5 transition-colors shadow-xs"
                      >
                        <span>Start Course</span>
                        <ExternalLink className="w-3.5 h-3.5" />
                      </a>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}

          {activeTab === 'knowledge' && (
            <div className="space-y-4">
              <div className="bg-emerald-500/15 border border-emerald-400/30 rounded-2xl p-4 text-xs text-emerald-100">
                <strong>Encyclopedic &amp; Regulatory Reference:</strong> Read official overviews, governing body licensing standards, and global encyclopedic archives for this field.
              </div>

              <div className="grid grid-cols-1 gap-4">
                {knowledgeList.map((item, idx) => (
                  <div
                    key={idx}
                    className="pro-card rounded-2xl p-5 hover:border-emerald-400/45 flex flex-col sm:flex-row sm:items-center justify-between gap-4 transition-all"
                  >
                    <div>
                      <div className="flex items-center gap-2 mb-1">
                        <span className="text-[10px] font-bold uppercase tracking-wider text-emerald-300 bg-emerald-500/15 px-2 py-0.5 rounded border border-emerald-400/25">
                          {item.type}
                        </span>
                      </div>
                      <h4 className="text-sm font-bold text-white">{item.title}</h4>
                      <p className="text-xs text-slate-300 mt-1 max-w-xl">{item.desc}</p>
                    </div>

                    <a
                      href={item.url}
                      target="_blank"
                      rel="noreferrer"
                      className="px-4 py-2 rounded-xl bg-white/10 hover:bg-emerald-500/20 text-slate-100 hover:text-emerald-200 text-xs font-semibold flex items-center gap-1.5 transition-colors shrink-0 border border-white/15"
                    >
                      <span>Read Documentation</span>
                      <ExternalLink className="w-3.5 h-3.5" />
                    </a>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>

        {/* Bottom Bar */}
        <div className="px-6 py-3.5 bg-[#0F1432] border-t border-white/10 flex items-center justify-between text-xs text-slate-300">
          <span>ClearPath Resource Directory</span>
          <button
            onClick={() => {
              closeInAppVideo();
              openAiMentor(careerData || { name: title });
            }}
            className="text-sky-400 font-semibold hover:text-sky-300 flex items-center gap-1.5 cursor-pointer"
          >
            <MessageSquare className="w-3.5 h-3.5" />
            <span>Need guidance? Ask Career Advisor</span>
          </button>
        </div>
      </div>
    </div>
  );
}
