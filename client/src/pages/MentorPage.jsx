import React, { useState, useRef, useEffect, useMemo } from 'react';
import { useSearchParams } from 'react-router-dom';
import { Send, User, RefreshCw, MessageSquare } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { useAssessment } from '../context/AssessmentContext';
import { api } from '../services/api';
import { careersData } from '../data/careersData';
import { getCareerSuggestedQuestions } from '../utils/mentorPrompts';
import { trackChromaGlow } from '../utils/pointerGlow';
import FormattedMessage from '../components/common/FormattedMessage';
import { ClearPathIcon } from '../components/common/ClearPathLogo';

export default function MentorPage() {
  const [searchParams] = useSearchParams();
  const { user, profile } = useAuth();
  const { assessmentResult } = useAssessment();

  const initialCareerParam = searchParams.get('career') || '';
  const [selectedCareerId, setSelectedCareerId] = useState(
    careersData.some((c) => c.id === initialCareerParam) ? initialCareerParam : ''
  );

  const selectedCareer = useMemo(
    () => careersData.find((c) => c.id === selectedCareerId) || null,
    [selectedCareerId]
  );

  const starterPrompts = useMemo(
    () => getCareerSuggestedQuestions(selectedCareer, assessmentResult?.topCareers),
    [selectedCareer, assessmentResult?.topCareers]
  );

  const [messages, setMessages] = useState([
    {
      role: 'assistant',
      content: `Hello${profile?.full_name ? `, ${profile.full_name}` : ''}. Welcome to ClearPath Career Advisory.\n\nYou can ask questions about:\n• Degree programs and entrance exam timelines\n• Salary progressions across Indian and global markets\n• Portfolio projects and internships to build\n• Comparing two career tracks side by side`,
    },
  ]);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const messagesEndRef = useRef(null);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages, loading]);

  const handleCareerChange = (careerId) => {
    setSelectedCareerId(careerId);
    const chosen = careersData.find((c) => c.id === careerId);
    if (chosen) {
      setMessages((prev) => [
        ...prev,
        {
          role: 'assistant',
          content: `Switched advisory focus to **${chosen.name}** (${chosen.category}).\n\nI have updated the suggested questions below for this career track (${chosen.averageSalaryInr || 'India package'}). Click any prompt or ask your own question!`,
        },
      ]);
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
        selectedCareerId || null,
        profile,
        messages,
        user?.id || null
      );

      if (res?.data?.reply) {
        setMessages((prev) => [...prev, { role: 'assistant', content: res.data.reply }]);
      } else {
        throw new Error('No reply');
      }
    } catch {
      setMessages((prev) => [
        ...prev,
        {
          role: 'assistant',
          content: "I'm having trouble connecting to the advisory service right now. Please try your question again shortly.",
        },
      ]);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#070918] bg-subtle-grid text-slate-100 py-8">
      <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
        {/* Header */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
          <div>
            <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-[#13183A] border border-white/15 text-slate-200 text-xs font-semibold mb-2">
              <MessageSquare className="w-3.5 h-3.5 text-sky-400" /> ClearPath Career Advisor
            </div>
            <h1 className="text-2xl sm:text-3xl font-extrabold text-white tracking-tight">
              Personalized Career Advisory
            </h1>
          </div>

          <div className="flex items-center gap-2">
            <span className="text-xs text-slate-300 font-medium">Focus Career:</span>
            <select
              value={selectedCareerId}
              onChange={(e) => handleCareerChange(e.target.value)}
              className="px-3 py-1.5 rounded-lg bg-[#111635] border border-white/15 text-xs font-semibold text-white focus:outline-none focus:border-sky-400 cursor-pointer"
            >
              <option value="">General Career Exploration</option>
              {careersData.map((c) => (
                <option key={c.id} value={c.id}>{c.name}</option>
              ))}
            </select>
          </div>
        </div>

        {/* Chat Container */}
        <div className="pro-card rounded-2xl overflow-hidden flex flex-col h-[72vh]">
          <div className="flex-1 overflow-y-auto p-6 space-y-5 bg-[#080B1D]/80">
            {messages.map((msg, idx) => {
              const isAdvisor = msg.role === 'assistant';
              return (
                <div
                  key={idx}
                  className={`flex items-start gap-3 ${isAdvisor ? '' : 'flex-row-reverse'}`}
                >
                  <div
                    className={`w-8 h-8 rounded-lg flex items-center justify-center text-xs shrink-0 ${
                      isAdvisor ? 'bg-[#171E47] border border-white/15 text-sky-300' : 'bg-brand-600 text-white'
                    }`}
                  >
                    {isAdvisor ? <ClearPathIcon className="w-4 h-4" /> : <User className="w-4 h-4" />}
                  </div>

                  <div
                    className={`max-w-[88%] rounded-2xl p-4 sm:p-5 text-xs sm:text-sm leading-relaxed ${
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
              <div className="flex items-start gap-3">
                <div className="w-8 h-8 rounded-lg bg-[#171E47] border border-white/15 text-sky-300 flex items-center justify-center">
                  <ClearPathIcon className="w-4 h-4" />
                </div>
                <div className="bg-[#111635] border border-white/15 rounded-xl px-4 py-3 shadow-card flex items-center gap-2.5">
                  <RefreshCw className="w-4 h-4 text-sky-400 animate-spin" />
                  <span className="text-xs font-medium text-slate-300">
                    Consulting ClearPath Advisor...
                  </span>
                </div>
              </div>
            )}
            <div ref={messagesEndRef} />
          </div>

          {/* Dynamic Career-Specific Starter Prompts */}
          <div className="px-6 py-3 bg-[#0E1330] border-t border-white/10 space-y-1.5">
            <div className="flex items-center justify-between gap-2">
              <span className="text-[11px] font-semibold text-slate-300">
                Suggested{selectedCareer ? ` for ${selectedCareer.name}` : ''}:
              </span>
            </div>
            <div className="flex items-center gap-2 overflow-x-auto pb-1 no-scrollbar">
              {starterPrompts.map((p, i) => (
                <button
                  key={`${selectedCareerId || 'general'}-${i}`}
                  type="button"
                  onClick={() => handleSend(p)}
                  onMouseMove={trackChromaGlow}
                  className="chroma-tab text-xs text-slate-200 hover:text-white bg-white/5 hover:bg-white/10 border border-white/15 px-3 py-1.5 rounded-full whitespace-nowrap cursor-pointer"
                >
                  {p}
                </button>
              ))}
            </div>
          </div>

          {/* Input Bar */}
          <form
            onSubmit={(e) => {
              e.preventDefault();
              handleSend();
            }}
            className="p-4 bg-[#0B0F26] border-t border-white/10 flex items-center gap-3"
          >
            <input
              type="text"
              value={input}
              onChange={(e) => setInput(e.target.value)}
              placeholder={
                selectedCareer
                  ? `Ask about ${selectedCareer.name} skills, exams, or salary...`
                  : 'Ask about college degrees, entrance exams, roadmaps, or salaries...'
              }
              className="flex-1 px-4 py-3 rounded-xl bg-[#13183A] border border-white/15 text-xs sm:text-sm text-white placeholder-slate-400 focus:outline-none focus:border-sky-400 transition-colors duration-150"
            />
            <button
              type="submit"
              disabled={!input.trim() || loading}
              className="px-5 py-3 rounded-xl bg-brand-600 hover:bg-brand-500 disabled:opacity-50 text-white font-semibold text-xs sm:text-sm transition-colors flex items-center gap-2 shrink-0 cursor-pointer"
            >
              <span>Send</span>
              <Send className="w-4 h-4" />
            </button>
          </form>
        </div>
      </div>
    </div>
  );
}
