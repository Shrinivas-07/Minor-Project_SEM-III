import React from 'react';
import { Link } from 'react-router-dom';
import { 
  X, Clock, CheckCircle, MessageSquare, BookOpen, Globe, 
  ExternalLink, Play, TrendingUp, Building2, ArrowRight
} from 'lucide-react';
import { useAssessment } from '../../context/AssessmentContext';
import { resolvePrimaryVideo } from '../../utils/youtube';

export default function RoadmapModal() {
  const { 
    activeRoadmapModal, 
    closeInAppRoadmap, 
    openInAppVideo, 
    openAiMentor 
  } = useAssessment();

  if (!activeRoadmapModal.isOpen || !activeRoadmapModal.career) return null;

  const { career } = activeRoadmapModal;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-3 sm:p-5 bg-slate-950/75 backdrop-blur-sm"
      onClick={closeInAppRoadmap}
    >
      <div
        className="w-full max-w-4xl bg-[#0B0F26] text-slate-100 rounded-2xl shadow-2xl border border-white/15 overflow-hidden flex flex-col max-h-[90vh]"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Header */}
        <div className="px-6 py-5 border-b border-white/10 bg-[#0F1432] flex items-start justify-between gap-4">
          <div>
            <div className="flex items-center gap-2 flex-wrap mb-1.5">
              <span className="text-[11px] font-semibold text-sky-300 bg-sky-500/15 border border-sky-400/25 px-2.5 py-0.5 rounded-md">
                {career.category}
              </span>
              {career.matchScore !== undefined && (
                <span className="text-[11px] font-semibold text-emerald-300 bg-emerald-500/15 border border-emerald-400/30 px-2.5 py-0.5 rounded-md">
                  {career.matchScore}% Match Fit
                </span>
              )}
              {career.growthRate && (
                <span className="text-[11px] font-medium text-slate-200 bg-white/10 px-2.5 py-0.5 rounded-md flex items-center gap-1">
                  <TrendingUp className="w-3 h-3 text-emerald-400" />
                  {career.growthRate}
                </span>
              )}
            </div>
            <h2 className="text-xl sm:text-2xl font-extrabold text-white tracking-tight">
              {career.name}
            </h2>
            {career.tagline && (
              <p className="text-xs sm:text-sm text-slate-300 mt-1">{career.tagline}</p>
            )}
          </div>
          <button
            onClick={closeInAppRoadmap}
            className="p-2 rounded-lg text-slate-400 hover:text-white hover:bg-white/10 transition-colors cursor-pointer shrink-0"
            aria-label="Close Roadmap Modal"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Scrollable Details Body */}
        <div className="p-6 overflow-y-auto space-y-8 bg-[#070918]">
          {/* 1. Role Overview & Market Compensation */}
          <div className="pro-card rounded-xl p-5 space-y-5">
            {career.description && (
              <div>
                <h3 className="text-xs font-semibold uppercase tracking-wider text-sky-400 mb-1.5">
                  Role Overview
                </h3>
                <p className="text-sm text-slate-200 leading-relaxed">{career.description}</p>
              </div>
            )}

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 pt-4 border-t border-white/10">
              <div>
                <span className="text-[11px] font-medium text-slate-400 block">Avg. Compensation (India)</span>
                <span className="text-sm font-bold text-amber-300 font-mono mt-0.5 block">
                  {career.averageSalaryInr || 'Competitive'}
                </span>
              </div>
              <div>
                <span className="text-[11px] font-medium text-slate-400 block">Global Benchmark</span>
                <span className="text-sm font-bold text-emerald-300 font-mono mt-0.5 block">
                  {career.averageSalaryUsd || 'Varies by region'}
                </span>
              </div>
              {career.topEmployers && career.topEmployers.length > 0 && (
                <div>
                  <span className="text-[11px] font-medium text-slate-400 flex items-center gap-1">
                    <Building2 className="w-3 h-3 text-slate-400" />
                    Key Employers
                  </span>
                  <span className="text-xs font-semibold text-slate-200 mt-0.5 block">
                    {career.topEmployers.slice(0, 4).join(', ')}
                  </span>
                </div>
              )}
            </div>

            {career.skills && career.skills.length > 0 && (
              <div className="pt-4 border-t border-white/10">
                <span className="text-[11px] font-semibold uppercase tracking-wider text-slate-400 block mb-2">
                  Core Skills &amp; Competencies
                </span>
                <div className="flex flex-wrap gap-1.5">
                  {career.skills.map((skill, sIdx) => (
                    <span
                      key={sIdx}
                      className="text-xs font-medium bg-white/10 text-slate-100 px-2.5 py-1 rounded-md border border-white/10"
                    >
                      {skill}
                    </span>
                  ))}
                </div>
              </div>
            )}

            {(career.editorial?.dailyReality || career.editorial?.theDailyReality) && (
              <div className="pt-4 border-t border-white/10">
                <span className="text-[11px] font-bold uppercase tracking-[0.2em] text-sky-400 block mb-1">
                  Aesop Editorial • The Daily Reality
                </span>
                <p className="text-xs text-slate-200 leading-relaxed italic bg-[#080B1D] p-3.5 rounded-xl border border-white/10">
                  "{career.editorial.dailyReality || career.editorial.theDailyReality}"
                </p>
              </div>
            )}
          </div>

          {/* 2. 4-Phase Educational & Career Roadmap */}
          <div>
            <h3 className="text-sm font-bold text-white mb-4 flex items-center gap-2">
              <Clock className="w-4 h-4 text-sky-400" />
              <span>Structured Educational &amp; Preparation Roadmap</span>
            </h3>

            {career.roadmap && career.roadmap.length > 0 ? (
              <div className="relative border-l-2 border-white/15 ml-3.5 pl-6 space-y-5">
                {career.roadmap.map((phase, idx) => (
                  <div key={idx} className="relative">
                    <div className="absolute -left-[31px] top-1 w-6 h-6 rounded-full bg-brand-600 text-white flex items-center justify-center text-xs font-bold ring-4 ring-[#070918]">
                      {idx + 1}
                    </div>

                    <div className="pro-card rounded-xl p-5">
                      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 mb-3">
                        <h4 className="text-sm sm:text-base font-bold text-white">{phase.phase}</h4>
                        <span className="inline-flex items-center gap-1 text-xs font-semibold text-sky-300 bg-sky-500/15 border border-sky-400/25 px-2.5 py-0.5 rounded-md w-fit">
                          <Clock className="w-3 h-3" />
                          {phase.duration}
                        </span>
                      </div>

                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                        {phase.topics?.map((topic, tIdx) => (
                          <div
                            key={tIdx}
                            className="flex items-center gap-2 text-xs text-slate-200 bg-[#080B1D] px-3 py-2 rounded-lg border border-white/10"
                          >
                            <CheckCircle className="w-3.5 h-3.5 text-emerald-400 shrink-0" />
                            <span>{topic}</span>
                          </div>
                        ))}
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <div className="pro-card rounded-xl p-6 text-xs text-slate-300">
                Detailed phase milestones for this career path are available on the full guide page.
              </div>
            )}
          </div>

          {/* 3. Recommended Courses & Certifications */}
          {career.courses && career.courses.length > 0 && (
            <div>
              <h3 className="text-sm font-bold text-white mb-3 flex items-center gap-2">
                <BookOpen className="w-4 h-4 text-sky-400" />
                <span>Recommended Courses &amp; Certifications</span>
              </h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-3.5">
                {career.courses.map((course, idx) => (
                  <div
                    key={idx}
                    onClick={() => {
                      if (course.url) window.open(course.url, '_blank', 'noopener,noreferrer');
                    }}
                    className="pro-card rounded-xl p-4 hover:border-sky-400/45 flex flex-col justify-between gap-3 cursor-pointer group transition-all"
                  >
                    <div>
                      <div className="flex items-center justify-between gap-2 mb-1.5">
                        <span className="text-[11px] font-bold text-sky-300 bg-sky-500/15 px-2 py-0.5 rounded border border-sky-400/25">
                          {course.platform}
                        </span>
                        {course.freeOption && (
                          <span className="text-[10px] font-semibold text-emerald-300 bg-emerald-500/15 px-2 py-0.5 rounded border border-emerald-400/30">
                            Free Option
                          </span>
                        )}
                      </div>
                      <h4 className="text-sm font-bold text-white group-hover:text-sky-300 transition-colors">{course.name}</h4>
                      <p className="text-xs text-slate-300 mt-0.5">Provider: {course.provider}</p>
                    </div>
                    <a
                      href={course.url}
                      target="_blank"
                      rel="noreferrer"
                      onClick={(e) => e.stopPropagation()}
                      className="inline-flex items-center gap-1.5 text-xs font-semibold text-sky-400 hover:text-sky-300 w-fit"
                    >
                      <span>Open Course</span>
                      <ExternalLink className="w-3.5 h-3.5" />
                    </a>
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* 4. Official Guides & Reference Portals */}
          {career.knowledge && career.knowledge.length > 0 && (
            <div>
              <h3 className="text-sm font-bold text-white mb-3 flex items-center gap-2">
                <Globe className="w-4 h-4 text-emerald-400" />
                <span>Official References &amp; Regulatory Portals</span>
              </h3>
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-3.5">
                {career.knowledge.map((item, idx) => (
                  <div
                    key={idx}
                    onClick={() => {
                      if (item.url) window.open(item.url, '_blank', 'noopener,noreferrer');
                    }}
                    className="pro-card rounded-xl p-4 hover:border-emerald-400/45 flex flex-col justify-between gap-2 transition-colors cursor-pointer group"
                  >
                    <div>
                      <span className="text-[10px] font-semibold uppercase tracking-wider text-slate-200 bg-white/10 px-2 py-0.5 rounded">
                        {item.type}
                      </span>
                      <h4 className="text-xs font-bold text-white group-hover:text-emerald-300 transition-colors mt-2">{item.title}</h4>
                      <p className="text-[11px] text-slate-300 mt-1 line-clamp-2">{item.desc}</p>
                    </div>
                    <a
                      href={item.url}
                      target="_blank"
                      rel="noreferrer"
                      onClick={(e) => e.stopPropagation()}
                      className="text-[11px] font-semibold text-sky-400 inline-flex items-center gap-1 mt-1"
                    >
                      <span>Read Resource</span>
                      <ExternalLink className="w-3 h-3" />
                    </a>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>

        {/* Footer Actions */}
        <div className="px-6 py-4 bg-[#0F1432] border-t border-white/10 flex flex-wrap items-center justify-between gap-3">
          <button
            type="button"
            onClick={() => {
              const primaryVid = resolvePrimaryVideo(career);
              closeInAppRoadmap();
              openInAppVideo(
                primaryVid.title || career.name,
                primaryVid.embedId,
                primaryVid.url,
                'YouTube',
                career.youtubeSearchQuery,
                career,
                'youtube'
              );
            }}
            className="px-3.5 py-2 bg-white/10 hover:bg-white/15 text-slate-100 text-xs font-semibold rounded-xl flex items-center gap-1.5 transition-colors cursor-pointer border border-white/15"
          >
            <Play className="w-3.5 h-3.5 fill-current text-rose-400" />
            <span>Watch Video Tutorials</span>
          </button>

          <div className="flex items-center gap-2.5 ml-auto">
            <Link
              to={`/career/${career.id}`}
              onClick={closeInAppRoadmap}
              className="px-3.5 py-2 bg-white/10 hover:bg-white/15 text-slate-100 border border-white/15 text-xs font-semibold rounded-xl flex items-center gap-1.5 transition-colors"
            >
              <span>Full Guide Page</span>
              <ArrowRight className="w-3.5 h-3.5" />
            </Link>

            <button
              type="button"
              onClick={() => {
                closeInAppRoadmap();
                openAiMentor(career);
              }}
              className="px-4 py-2 bg-brand-600 hover:bg-brand-500 text-white text-xs font-semibold rounded-xl flex items-center gap-1.5 transition-colors cursor-pointer"
            >
              <MessageSquare className="w-3.5 h-3.5" />
              <span>Ask Career Advisor</span>
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
