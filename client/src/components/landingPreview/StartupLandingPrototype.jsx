import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence, useScroll, useSpring } from 'framer-motion';
import {
  Volume2, VolumeX, MessageSquare, Menu, X, User, ArrowRight, Compass
} from 'lucide-react';
import { useAssessment } from '../../context/AssessmentContext';
import { soundEngine } from '../../utils/soundEngine';
import { ClearPathIcon } from '../common/ClearPathLogo';
import LandingPage from '../../pages/LandingPage';
import AssessmentPage from '../../pages/AssessmentPage';
import CareersPage from '../../pages/CareersPage';
import CareerDetailPage from '../../pages/CareerDetailPage';
import ResourcesPage from '../../pages/ResourcesPage';
import MentorPage from '../../pages/MentorPage';
import DashboardPage from '../../pages/DashboardPage';
import LoginPage from '../../pages/LoginPage';
import RegisterPage from '../../pages/RegisterPage';

const APP_SCREENS = [
  { id: 'home', label: 'Home' },
  { id: 'assessment', label: 'Assessment' },
  { id: 'careers', label: 'Careers' },
  { id: 'resources', label: 'Resources' },
  { id: 'advisor', label: 'Advisor' },
  { id: 'dashboard', label: 'Dashboard' },
];

const SAMPLE_DOSSIERS = [
  { id: 'ai_ml_engineer', label: 'AI & ML Engineer' },
  { id: 'ui_ux_product_designer', label: 'UI/UX Product Designer' },
  { id: 'quantitative_trader_fintech', label: 'Quant & FinTech' },
  { id: 'aerospace_satellite_engineer', label: 'Aerospace Systems' },
  { id: 'civil_services_ias', label: 'Civil Services (IAS)' },
];

export default function StartupLandingPrototype({
  isCompact = false,
  activeScreen = 'home',
  onScreenChange,
}) {
  const { openAiMentor } = useAssessment();
  const [internalScreen, setInternalScreen] = useState(activeScreen);
  const [selectedCareerId, setSelectedCareerId] = useState('ai_ml_engineer');
  const [authMode, setAuthMode] = useState('login');
  const [sfxOn, setSfxOn] = useState(() => soundEngine.isEnabled());
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  const currentScreen = onScreenChange ? activeScreen : internalScreen;
  const setScreen = (screenId) => {
    setMobileMenuOpen(false);
    if (onScreenChange) onScreenChange(screenId);
    else setInternalScreen(screenId);
  };

  useEffect(() => soundEngine.subscribe(setSfxOn), []);

  const { scrollYProgress } = useScroll();
  const scaleX = useSpring(scrollYProgress, { stiffness: 220, damping: 28, restDelta: 0.001 });

  return (
    <div className="bg-[#070918] text-slate-100 min-h-screen overflow-x-hidden relative font-sans">
      {/* Scroll-Driven Field Spectrum Progress Ribbon */}
      {!isCompact && (
        <motion.div
          style={{ scaleX, transformOrigin: '0%' }}
          className="fixed top-0 left-0 right-0 h-1 z-50 bg-gradient-to-r from-brand-500 via-violet-500 via-rose-500 to-amber-400 pointer-events-none"
        />
      )}

      {/* Dark Cosmic Navigation Preview Shell matching live Navbar */}
      <header className="sticky top-0 z-40 px-3 sm:px-6 pt-3">
        <div className="max-w-7xl mx-auto rounded-2xl bg-[#090C1E]/92 backdrop-blur-md border border-white/10 shadow-[0_8px_28px_-8px_rgba(0,0,0,0.65)] px-4 py-2.5 flex items-center justify-between gap-3">
          <button
            type="button"
            onClick={() => {
              soundEngine.playPop();
              setScreen('home');
            }}
            className="flex items-center gap-2.5 group shrink-0 cursor-pointer"
          >
            <div className="w-9 h-9 rounded-xl bg-brand-600/20 border border-brand-400/30 flex items-center justify-center text-white shadow-sm group-hover:scale-105 transition-transform">
              <ClearPathIcon className="w-5 h-5 text-sky-400" />
            </div>
            <div className="flex flex-col text-left">
              <span className="font-display font-extrabold text-lg tracking-tight text-white leading-none">
                Clear<span className="text-brand-400">Path</span>
              </span>
              <span className="text-[10px] font-medium text-slate-400 mt-0.5 leading-none">
                Career Architecture
              </span>
            </div>
          </button>

          {!isCompact && (
            <nav className="hidden lg:flex items-center gap-1 bg-[#121636]/90 p-1 rounded-xl border border-white/10">
              {APP_SCREENS.map((item) => {
                const isSelected =
                  currentScreen === item.id ||
                  (item.id === 'careers' && currentScreen === 'careerDetail');
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => {
                      soundEngine.playTab();
                      setScreen(item.id);
                    }}
                    className={`relative px-3.5 py-1.5 rounded-lg text-xs font-bold transition-colors cursor-pointer ${
                      isSelected ? 'text-white' : 'text-slate-300 hover:text-white'
                    }`}
                  >
                    {isSelected && (
                      <motion.span
                        layoutId="prototype-nav-pill"
                        transition={{ type: 'spring', stiffness: 420, damping: 30 }}
                        className="absolute inset-0 rounded-lg bg-brand-600 shadow-sm"
                      />
                    )}
                    <span className="relative z-10">{item.label}</span>
                  </button>
                );
              })}
            </nav>
          )}

          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => soundEngine.toggle()}
              className={`flex items-center gap-1.5 px-2.5 py-1.5 rounded-xl text-xs font-bold border transition-all cursor-pointer ${
                sfxOn
                  ? 'bg-emerald-500/15 text-emerald-300 border-emerald-400/30'
                  : 'bg-white/5 text-slate-300 border-white/10'
              }`}
              title="Toggle UI Sound Effects"
            >
              {sfxOn ? <Volume2 className="w-3.5 h-3.5 text-emerald-400" /> : <VolumeX className="w-3.5 h-3.5" />}
              <span className={isCompact ? 'hidden' : 'hidden sm:inline'}>
                {sfxOn ? 'Sound On' : 'Muted'}
              </span>
            </button>

            {!isCompact && (
              <>
                <button
                  type="button"
                  onClick={() => {
                    soundEngine.playPop();
                    openAiMentor();
                  }}
                  className="hidden sm:flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold bg-violet-500/15 text-violet-200 border border-violet-400/30 hover:bg-violet-500/25 cursor-pointer"
                >
                  <MessageSquare className="w-3.5 h-3.5 text-violet-300" />
                  <span>Ask AI</span>
                </button>

                <button
                  type="button"
                  onClick={() => {
                    soundEngine.playPop(1.05);
                    setScreen('auth');
                  }}
                  className="hidden lg:inline-flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-bold bg-brand-600 text-white border-b-[3px] border-brand-800 hover:bg-brand-500 tactile-btn cursor-pointer"
                >
                  <User className="w-3.5 h-3.5" />
                  <span>Account</span>
                </button>
              </>
            )}

            <button
              type="button"
              onClick={() => {
                soundEngine.playTab();
                setMobileMenuOpen((v) => !v);
              }}
              className={`${isCompact ? 'flex' : 'flex lg:hidden'} p-2 rounded-xl bg-[#121636] border border-white/15 text-white cursor-pointer`}
              aria-label="Toggle Menu"
            >
              {mobileMenuOpen ? <X className="w-4 h-4" /> : <Menu className="w-4 h-4" />}
            </button>
          </div>
        </div>

        <AnimatePresence>
          {mobileMenuOpen && (
            <motion.div
              initial={{ opacity: 0, y: -8 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -8 }}
              className="max-w-7xl mx-auto mt-2 rounded-2xl bg-[#0F1430] border border-white/15 shadow-2xl p-4 space-y-2"
            >
              <div className="grid grid-cols-2 gap-2">
                {APP_SCREENS.map((s) => (
                  <button
                    key={s.id}
                    type="button"
                    onClick={() => {
                      soundEngine.playPop();
                      setScreen(s.id);
                    }}
                    className={`px-3 py-2.5 rounded-xl text-xs font-bold border text-center cursor-pointer ${
                      currentScreen === s.id
                        ? 'bg-brand-600 text-white border-brand-500'
                        : 'bg-[#161C42] text-slate-200 border-white/10 hover:text-white'
                    }`}
                  >
                    {s.label}
                  </button>
                ))}
              </div>
              <button
                type="button"
                onClick={() => {
                  soundEngine.playPop();
                  setScreen('auth');
                }}
                className="w-full py-2.5 rounded-xl bg-brand-600 hover:bg-brand-500 text-white text-xs font-bold flex items-center justify-center gap-1.5 cursor-pointer"
              >
                <span>Sign In / Create Account</span>
                <ArrowRight className="w-3.5 h-3.5" />
              </button>
            </motion.div>
          )}
        </AnimatePresence>
      </header>

      {/* Active ClearPath Blueprint View Switcher */}
      <AnimatePresence mode="wait">
        <motion.div
          key={`${currentScreen}-${selectedCareerId}-${authMode}`}
          initial={{ opacity: 0, y: 8 }}
          animate={{ opacity: 1, y: 0 }}
          exit={{ opacity: 0, y: -6 }}
          transition={{ duration: 0.22 }}
        >
          {currentScreen === 'home' && <LandingPage />}
          {currentScreen === 'assessment' && <AssessmentPage />}
          {currentScreen === 'careers' && <CareersPage />}
          {currentScreen === 'careerDetail' && (
            <div>
              <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-6">
                <div className="rounded-2xl bg-[#0F1430]/90 border border-white/10 px-4 py-2.5 flex flex-wrap items-center gap-2">
                  <span className="inline-flex items-center gap-1.5 text-[11px] font-bold uppercase tracking-wider text-sky-300 mr-1">
                    <Compass className="w-3.5 h-3.5" />
                    <span>Sample Dossier:</span>
                  </span>
                  {SAMPLE_DOSSIERS.map((sample) => (
                    <button
                      key={sample.id}
                      type="button"
                      onClick={() => {
                        soundEngine.playTab();
                        setSelectedCareerId(sample.id);
                      }}
                      className={`px-3 py-1 rounded-lg text-xs font-bold transition-colors cursor-pointer ${
                        selectedCareerId === sample.id
                          ? 'bg-brand-600 text-white'
                          : 'bg-[#161C42] text-slate-300 hover:text-white border border-white/10'
                      }`}
                    >
                      {sample.label}
                    </button>
                  ))}
                </div>
              </div>
              <CareerDetailPage fallbackCareerId={selectedCareerId} />
            </div>
          )}
          {currentScreen === 'resources' && <ResourcesPage />}
          {currentScreen === 'advisor' && <MentorPage />}
          {currentScreen === 'dashboard' && <DashboardPage />}
          {currentScreen === 'auth' && (
            <div>
              <div className="max-w-md mx-auto px-4 pt-6 flex items-center justify-center gap-2">
                <button
                  type="button"
                  onClick={() => {
                    soundEngine.playTab();
                    setAuthMode('login');
                  }}
                  className={`px-4 py-1.5 rounded-xl text-xs font-bold cursor-pointer ${
                    authMode === 'login'
                      ? 'bg-brand-600 text-white'
                      : 'bg-[#0F1430] text-slate-300 border border-white/10'
                  }`}
                >
                  Sign In View
                </button>
                <button
                  type="button"
                  onClick={() => {
                    soundEngine.playTab();
                    setAuthMode('register');
                  }}
                  className={`px-4 py-1.5 rounded-xl text-xs font-bold cursor-pointer ${
                    authMode === 'register'
                      ? 'bg-brand-600 text-white'
                      : 'bg-[#0F1430] text-slate-300 border border-white/10'
                  }`}
                >
                  Create Account View
                </button>
              </div>
              {authMode === 'login' ? <LoginPage /> : <RegisterPage />}
            </div>
          )}
        </motion.div>
      </AnimatePresence>

      {/* Dark Footer */}
      <footer className="bg-[#050714] text-slate-300 py-10 px-4 sm:px-6 lg:px-8 border-t border-white/10 pb-24">
        <div className="max-w-7xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-4 text-xs">
          <div className="flex items-center gap-2.5">
            <ClearPathIcon className="w-5 h-5 text-sky-400" />
            <span className="font-display font-bold text-white text-sm">ClearPath</span>
            <span className="text-slate-400">Career Discovery &amp; Educational Roadmaps</span>
          </div>
          <div className="flex flex-wrap items-center gap-4 font-semibold">
            {APP_SCREENS.map((s) => (
              <button
                key={s.id}
                type="button"
                onClick={() => {
                  soundEngine.playTab();
                  setScreen(s.id);
                }}
                className="text-slate-300 hover:text-white cursor-pointer"
              >
                {s.label}
              </button>
            ))}
          </div>
        </div>
      </footer>
    </div>
  );
}
