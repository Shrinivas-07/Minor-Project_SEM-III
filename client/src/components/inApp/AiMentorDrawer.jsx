import React, { useState, useRef, useEffect, useMemo } from 'react';
import { useLocation } from 'react-router-dom';
import { X, Send, User, RefreshCw, MessageSquare, Sparkles } from 'lucide-react';
import { useAssessment } from '../../context/AssessmentContext';
import { useAuth } from '../../context/AuthContext';
import { api } from '../../services/api';
import { careersData } from '../../data/careersData';
import { getCareerSuggestedQuestions } from '../../utils/mentorPrompts';
import { trackChromaGlow } from '../../utils/pointerGlow';
import FormattedMessage from '../common/FormattedMessage';
import { ClearPathIcon } from '../common/ClearPathLogo';

export default function AiMentorDrawer() {
  const location = useLocation();
  const {
    isAiMentorOpen,
    openAiMentor,
    closeAiMentor,
    mentorCareerContext,
    assessmentResult,
  } = useAssessment();
  const { user, profile } = useAuth();

  const [activeCareerId, setActiveCareerId] = useState(mentorCareerContext?.id || '');
  const [messages, setMessages] = useState([
    {
      role: 'assistant',
      content:
        'Welcome to ClearPath Career Advisory. Select any career focus above or ask anything about roadmaps, college degrees, entrance exams, portfolio projects, or salaries in India and globally.',
    },
  ]);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const messagesEndRef = useRef(null);
  const lastAnnouncedCareerRef = useRef(null);

  // Sync career focus when opened explicitly for a career or opened on a /career/:id route
  useEffect(() => {
    if (mentorCareerContext?.id) {
      setActiveCareerId(mentorCareerContext.id);
    } else if (isAiMentorOpen && location.pathname.startsWith('/career/')) {
      const routeSlug = decodeURIComponent(location.pathname.replace('/career/', '').split('/')[0] || '');
      const matched = careersData.find((c) => c.id === routeSlug);
      if (matched) setActiveCareerId(matched.id);
    }
  }, [mentorCareerContext, isAiMentorOpen, location.pathname]);

  const activeCareer = useMemo(() => {
    if (activeCareerId) {
      return careersData.find((c) => c.id === activeCareerId) || mentorCareerContext || null;
    }
    return null;
  }, [activeCareerId, mentorCareerContext]);

  const suggestedQuestions = useMemo(
    () => getCareerSuggestedQuestions(activeCareer, assessmentResult?.topCareers),
    [activeCareer, assessmentResult?.topCareers]
  );

  // Announce focus change cleanly once per distinct career selection
  useEffect(() => {
    if (!isAiMentorOpen || !activeCareer?.id) return;
    if (lastAnnouncedCareerRef.current === activeCareer.id) return;
    lastAnnouncedCareerRef.current = activeCareer.id;

    setMessages((prev) => [
      ...prev,
      {
        role: 'assistant',
        content: `Focus Career: **${activeCareer.name}**\n\nI can help break down its 4-phase roadmap, salary outlook (${activeCareer.averageSalaryInr || '₹8 - 25 LPA'}), recommended degrees, or starter projects. Try one of the updated questions below or ask your own!`,
      },
    ]);
  }, [activeCareer, isAiMentorOpen]);

  useEffect(() => {
    if (isAiMentorOpen) {
      messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
    }
  }, [messages, loading, isAiMentorOpen]);

  const handleCareerSelectChange = (newId) => {
    setActiveCareerId(newId);
    if (!newId) {
      lastAnnouncedCareerRef.current = null;
    }
  };

  const handleSend = async (textToSend = input) => {
    const q = textToSend.trim();
    if (!q || loading) return;

    setInput('');
    const userMsg = { role: 'user', content: q };
    setMessages((prev) => [...prev, userMsg]);
    setLoading(true);

    try {
      const res = await api.chatWithMentor(
        q,
        activeCareer?.id || null,
        profile,
        messages,
        user?.id || null
      );

      if (res?.data?.reply) {
        setMessages((prev) => [...prev, { role: 'assistant', content: res.data.reply }]);
      } else {
        throw new Error('No reply from advisory service');
      }
    } catch {
      setMessages((prev) => [
        ...prev,
        {
          role: 'assistant',
          content: 'Unable to connect to the advisory service right now. Please try again in a moment.',
        },
      ]);
    } finally {
      setLoading(false);
    }
  };

  return (
    <>
      {/* Subtle Executive Trigger Button (Bottom-Right Corner) */}
      {!isAiMentorOpen && (
        <button
          type="button"
          onClick={() => openAiMentor()}
          onMouseMove={trackChromaGlow}
          className="!fixed bottom-6 right-6 z-50 w-auto inline-flex items-center gap-2 px-4 py-3 rounded-xl bg-[#12173A] hover:bg-[#19204F] text-white shadow-2xl font-semibold text-xs sm:text-sm cursor-pointer border border-sky-400/35 chroma-tab"
          aria-label="Open Career Advisor"
        >
          <MessageSquare className="w-4 h-4 text-sky-400" />
          <span>Career Advisor</span>
        </button>
      )}

      {/* Slide-over Drawer */}
      {isAiMentorOpen && (
        <div
          className="fixed inset-0 z-50 flex justify-end bg-slate-950/60 backdrop-blur-xs"
          onClick={closeAiMentor}
        >
          <div
            className="w-full max-w-md h-full bg-[#0A0E24] text-slate-100 shadow-2xl border-l border-white/15 flex flex-col"
            onClick={(e) => e.stopPropagation()}
          >
            {/* Header */}
            <div className="px-5 py-4 border-b border-white/10 bg-[#0D122C] space-y-3">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3 min-w-0">
                  <div className="w-9 h-9 rounded-xl bg-gradient-to-br from-[#19245B] via-[#10163E] to-[#080B22] border border-sky-400/35 shadow-[0_2px_12px_rgba(56,189,248,0.35)] flex items-center justify-center shrink-0">
                    <ClearPathIcon className="w-7 h-7" />
                  </div>
                  <div className="min-w-0">
                    <h3 className="text-sm font-bold text-white">
                      ClearPath Career Advisor
                    </h3>
                    <p className="text-[11px] text-slate-300 truncate">
                      {activeCareer ? `Focus: ${activeCareer.name}` : 'Personalized Career Guidance'}
                    </p>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={closeAiMentor}
                  className="p-2 rounded-lg text-slate-400 hover:text-white hover:bg-white/10 transition-colors cursor-pointer shrink-0"
                  aria-label="Close Drawer"
                >
                  <X className="w-5 h-5" />
                </button>
              </div>

              {/* Dynamic Focus Career Selector */}
              <div className="flex items-center gap-2 bg-[#080B1D] p-1.5 rounded-xl border border-white/15">
                <span className="text-[10px] font-bold uppercase tracking-wider text-slate-300 px-1.5 shrink-0 flex items-center gap-1">
                  <Sparkles className="w-3 h-3 text-sky-400" />
                  Role:
                </span>
                <select
                  value={activeCareerId}
                  onChange={(e) => handleCareerSelectChange(e.target.value)}
                  className="w-full bg-[#121738] border border-white/15 rounded-lg px-2.5 py-1 text-xs font-semibold text-white focus:outline-none focus:border-sky-400 cursor-pointer"
                >
                  <option value="">General Career Exploration</option>
                  {careersData.map((c) => (
                    <option key={c.id} value={c.id}>
                      {c.name}
                    </option>
                  ))}
                </select>
              </div>
            </div>

            {/* Conversation Messages */}
            <div className="flex-1 overflow-y-auto p-4 space-y-4 bg-[#070918]">
              {messages.map((msg, index) => {
                const isAdvisor = msg.role === 'assistant';
                return (
                  <div
                    key={index}
                    className={`flex items-start gap-2.5 ${isAdvisor ? '' : 'flex-row-reverse'}`}
                  >
                    <div
                      className={`w-7 h-7 rounded-lg flex items-center justify-center text-xs shrink-0 ${
                        isAdvisor ? 'bg-[#171E47] border border-white/15 text-sky-300' : 'bg-brand-600 text-white'
                      }`}
                    >
                      {isAdvisor ? <ClearPathIcon className="w-3.5 h-3.5" /> : <User className="w-3.5 h-3.5" />}
                    </div>
                    <div
                      className={`max-w-[88%] rounded-2xl px-4 py-3 text-xs leading-relaxed ${
                        isAdvisor
                          ? 'bg-[#111635] text-slate-100 border border-white/15 shadow-card'
                          : 'bg-brand-600 text-white'
                      }`}
                    >
                      {isAdvisor ? (
                        <FormattedMessage content={msg.content} isDark={true} />
                      ) : (
                        <div className="whitespace-pre-line">{msg.content}</div>
                      )}
                    </div>
                  </div>
                );
              })}

              {loading && (
                <div className="flex items-start gap-2.5">
                  <div className="w-7 h-7 rounded-lg bg-[#171E47] border border-white/15 text-sky-300 flex items-center justify-center text-xs">
                    <ClearPathIcon className="w-3.5 h-3.5" />
                  </div>
                  <div className="bg-[#111635] border border-white/15 rounded-xl px-4 py-2.5 shadow-card flex items-center gap-2">
                    <RefreshCw className="w-3.5 h-3.5 text-sky-400 animate-spin" />
                    <span className="text-xs text-slate-300 font-medium">Consulting ClearPath Advisor...</span>
                  </div>
                </div>
              )}
              <div ref={messagesEndRef} />
            </div>

            {/* Dynamic Career-Specific Suggested Prompt Chips */}
            <div className="px-4 py-2.5 bg-[#0D122C] border-t border-white/10">
              <div className="flex items-center justify-between mb-2">
                <p className="text-[10px] font-semibold uppercase tracking-wider text-slate-300">
                  Suggested Questions
                </p>
                {activeCareer && (
                  <span className="text-[10px] font-bold text-sky-300 bg-sky-500/15 px-2 py-0.5 rounded truncate max-w-[190px] border border-sky-400/25">
                    {activeCareer.name}
                  </span>
                )}
              </div>
              <div className="flex flex-wrap gap-1.5 max-h-28 overflow-y-auto py-0.5">
                {suggestedQuestions.map((q, qIdx) => (
                  <button
                    key={`${activeCareerId || 'general'}-${qIdx}`}
                    type="button"
                    onClick={() => handleSend(q)}
                    onMouseMove={trackChromaGlow}
                    className="chroma-tab text-[11px] text-slate-200 hover:text-white bg-white/5 hover:bg-white/10 border border-white/15 px-3 py-1 rounded-full text-left truncate max-w-full cursor-pointer"
                  >
                    {q}
                  </button>
                ))}
              </div>
            </div>

            {/* Input Form */}
            <form
              onSubmit={(e) => {
                e.preventDefault();
                handleSend();
              }}
              className="p-3 bg-[#0A0E24] border-t border-white/10 flex items-center gap-2"
            >
              <input
                type="text"
                value={input}
                onChange={(e) => setInput(e.target.value)}
                placeholder={
                  activeCareer
                    ? `Ask anything about ${activeCareer.name}...`
                    : 'Ask about skills, exams, colleges, or salaries...'
                }
                className="flex-1 px-4 py-2.5 rounded-xl bg-[#13183A] border border-white/15 text-xs text-white placeholder-slate-400 focus:outline-none focus:border-sky-400 transition-colors duration-150"
              />
              <button
                type="submit"
                disabled={!input.trim() || loading}
                className="p-2.5 rounded-xl bg-brand-600 hover:bg-brand-500 disabled:opacity-50 text-white transition-colors shrink-0 cursor-pointer"
                aria-label="Send message"
              >
                <Send className="w-4 h-4" />
              </button>
            </form>
          </div>
        </div>
      )}
    </>
  );
}
