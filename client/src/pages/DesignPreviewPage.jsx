import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import {
  Monitor, Smartphone, Maximize2, Palette, Download,
  Volume2, Check, Copy, ArrowLeft, ExternalLink, MousePointer2, Sparkles
} from 'lucide-react';
import StartupLandingPrototype from '../components/landingPreview/StartupLandingPrototype';
import PathyMascot from '../components/landingPreview/PathyMascot';
import StudentCursor from '../components/landingPreview/StudentCursor';
import { DESIGN_TOKENS } from '../components/landingPreview/designSystemSpec';
import { soundEngine } from '../utils/soundEngine';

const SCREEN_TABS = [
  { id: 'home', label: 'Home' },
  { id: 'assessment', label: 'Assessment' },
  { id: 'careers', label: 'Careers' },
  { id: 'careerDetail', label: 'Dossier' },
  { id: 'resources', label: 'Resources' },
  { id: 'advisor', label: 'Advisor' },
  { id: 'dashboard', label: 'Workspace' },
  { id: 'auth', label: 'Auth' },
];

export default function DesignPreviewPage() {
  const [viewMode, setViewMode] = useState('full'); // 'full' | 'desktop' | 'mobile' | 'spec'
  const [activeScreen, setActiveScreen] = useState('home');
  const [cursorEnabled, setCursorEnabled] = useState(true);
  const [copiedHex, setCopiedHex] = useState(null);

  const handleCopy = (hex) => {
    navigator.clipboard?.writeText(hex);
    soundEngine.playPop(1.2);
    setCopiedHex(hex);
    setTimeout(() => setCopiedHex(null), 1400);
  };

  const playTestSfx = (id) => {
    if (id === 'pop') soundEngine.playPop(1.1);
    if (id === 'tick') soundEngine.playSliderTick(8);
    if (id === 'tab') soundEngine.playTab();
    if (id === 'sparkle') soundEngine.playSparkle();
  };

  return (
    <div className="min-h-screen bg-[#050714] flex flex-col">
      {/* Context-Aware Magnetic Cursor */}
      <StudentCursor enabled={cursorEnabled} />

      {/* Studio Control Bar */}
      <div className="sticky top-0 z-50 bg-[#070918]/95 backdrop-blur-md border-b border-white/10 px-3 sm:px-6 py-2.5 text-white">
        <div className="max-w-7xl mx-auto flex flex-col gap-2">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div className="flex items-center gap-3">
              <Link
                to="/"
                onClick={() => soundEngine.playPop()}
                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-xs font-semibold text-slate-200 border border-slate-700"
              >
                <ArrowLeft className="w-3.5 h-3.5" />
                <span>Live App</span>
              </Link>
              <div className="hidden md:block">
                <p className="text-xs font-bold text-white">
                  ClearPath Full-App Design Prototype Studio
                </p>
                <p className="text-[10px] text-slate-400">
                  60-30-10 EdTech Color Science • WebGL 3D Compass • Scroll &amp; Cursor Physics
                </p>
              </div>
            </div>

            <div className="flex flex-wrap items-center gap-2">
              <button
                type="button"
                onClick={() => {
                  soundEngine.playTab();
                  setCursorEnabled((v) => !v);
                }}
                className={`px-2.5 py-1.5 rounded-lg text-xs font-bold border flex items-center gap-1.5 cursor-pointer ${
                  cursorEnabled
                    ? 'bg-indigo-950 text-sky-300 border-indigo-700'
                    : 'bg-slate-900 text-slate-400 border-slate-700'
                }`}
              >
                <MousePointer2 className="w-3.5 h-3.5" />
                <span className="hidden sm:inline">{cursorEnabled ? 'Cursor FX On' : 'Cursor FX Off'}</span>
              </button>

              <div className="flex items-center gap-1 bg-slate-900 p-1 rounded-xl border border-slate-800">
                {[
                  { id: 'full', label: 'Full Prototype', icon: Maximize2 },
                  { id: 'desktop', label: 'Desktop 1440', icon: Monitor },
                  { id: 'mobile', label: 'Mobile 390', icon: Smartphone },
                  { id: 'spec', label: 'Color Science & Kit', icon: Palette },
                ].map((mode) => {
                  const Icon = mode.icon;
                  const active = viewMode === mode.id;
                  return (
                    <button
                      key={mode.id}
                      type="button"
                      onClick={() => {
                        soundEngine.playTab();
                        setViewMode(mode.id);
                      }}
                      className={`px-2.5 py-1.5 rounded-lg text-xs font-bold flex items-center gap-1.5 transition-colors cursor-pointer ${
                        active
                          ? 'bg-brand-600 text-white shadow-sm'
                          : 'text-slate-400 hover:text-white hover:bg-slate-800'
                      }`}
                    >
                      <Icon className="w-3.5 h-3.5" />
                      <span className="hidden lg:inline">{mode.label}</span>
                    </button>
                  );
                })}
              </div>
            </div>
          </div>

          {/* Whole-App Page Switcher Strip */}
          {viewMode !== 'spec' && (
            <div className="flex items-center gap-1.5 overflow-x-auto pb-0.5 no-scrollbar">
              <span className="text-[10px] font-bold uppercase tracking-wider text-slate-400 mr-1 shrink-0">
                Screens:
              </span>
              {SCREEN_TABS.map((s) => {
                const active = activeScreen === s.id;
                return (
                  <button
                    key={s.id}
                    type="button"
                    onClick={() => {
                      soundEngine.playTab();
                      setActiveScreen(s.id);
                    }}
                    className={`px-3 py-1 rounded-lg text-[11px] font-bold whitespace-nowrap transition-colors cursor-pointer ${
                      active
                        ? 'bg-brand-600 text-white shadow-sm'
                        : 'bg-slate-800/80 text-slate-300 hover:bg-slate-800 hover:text-white'
                    }`}
                  >
                    {s.label}
                  </button>
                );
              })}
            </div>
          )}
        </div>
      </div>

      {/* Main Studio Canvas */}
      <div className="flex-1 overflow-auto">
        {viewMode === 'full' && (
          <StartupLandingPrototype
            isCompact={false}
            activeScreen={activeScreen}
            onScreenChange={setActiveScreen}
          />
        )}

        {viewMode === 'desktop' && (
          <div className="p-4 sm:p-8 flex flex-col items-center">
            <div className="w-full max-w-[1440px] rounded-2xl overflow-hidden border-4 border-slate-700 shadow-2xl bg-[#070918]">
              <div className="bg-slate-800 px-4 py-2 flex items-center justify-between text-[11px] text-slate-300 border-b border-slate-700">
                <div className="flex items-center gap-1.5">
                  <span className="w-2.5 h-2.5 rounded-full bg-rose-500" />
                  <span className="w-2.5 h-2.5 rounded-full bg-amber-400" />
                  <span className="w-2.5 h-2.5 rounded-full bg-emerald-400" />
                  <span className="ml-2 font-mono">Desktop Frame — 1440px ({activeScreen})</span>
                </div>
                <span className="text-slate-400">ClearPath Prototype</span>
              </div>
              <StartupLandingPrototype
                isCompact={false}
                activeScreen={activeScreen}
                onScreenChange={setActiveScreen}
              />
            </div>
          </div>
        )}

        {viewMode === 'mobile' && (
          <div className="py-8 px-4 flex flex-col items-center">
            <div className="w-[390px] max-w-full rounded-[44px] border-[10px] border-slate-800 shadow-[0_25px_80px_rgba(0,0,0,0.6)] bg-[#070918] overflow-hidden">
              <div className="bg-cosmic-950 text-white py-2 px-5 flex items-center justify-between text-[10px] font-mono">
                <span>9:41</span>
                <span className="w-20 h-3.5 rounded-full bg-slate-900 border border-slate-700" />
                <span>5G</span>
              </div>
              <div className="max-h-[760px] overflow-y-auto">
                <StartupLandingPrototype
                  isCompact={true}
                  activeScreen={activeScreen}
                  onScreenChange={setActiveScreen}
                />
              </div>
            </div>
          </div>
        )}

        {viewMode === 'spec' && (
          <div className="max-w-6xl mx-auto p-6 sm:p-10 text-white space-y-12">
            {/* Color Science Header */}
            <div className="bg-cosmic-stars rounded-3xl p-8 border border-indigo-400/25 flex flex-col md:flex-row items-center justify-between gap-6">
              <div>
                <span className="text-xs font-bold uppercase tracking-widest text-sky-300">
                  Design Research &amp; Hand-Off
                </span>
                <h1 className="font-display text-3xl font-extrabold mt-2">
                  {DESIGN_TOKENS.themeName}
                </h1>
                <p className="text-sm text-indigo-100/85 mt-2 max-w-xl">
                  Built on Dark Cosmic EdTech color science (60% Deep Cosmic Obsidian, 30% Elevated Indigo Glass surfaces,
                  10% high-contrast field-specific accents) paired with interactive 3D depth, smooth motion physics, and subtle Web Audio SFX.
                </p>
                <a
                  href="https://www.figma.com/design/AWlAvy5pxydyqucdfSr6g8"
                  target="_blank"
                  rel="noreferrer"
                  className="inline-flex items-center gap-2 mt-4 px-4 py-2 rounded-xl bg-white/10 hover:bg-white/20 text-xs font-bold border border-white/20"
                >
                  <span>Open Figma File (AWlAvy5pxydyqucdfSr6g8)</span>
                  <ExternalLink className="w-3.5 h-3.5" />
                </a>
              </div>
              <PathyMascot mood="celebrate" showSpeech={false} size={110} />
            </div>

            {/* 60-30-10 Research Breakdown */}
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              {DESIGN_TOKENS.colorScienceRule.map((rule) => (
                <div key={rule.share} className="bg-slate-800/85 rounded-2xl p-5 border border-slate-700 space-y-2">
                  <span className="font-mono text-xs text-sky-300 font-bold">{rule.hex}</span>
                  <h3 className="font-display text-base font-extrabold text-white">{rule.share}</h3>
                  <p className="text-xs text-slate-300 leading-relaxed">{rule.psychology}</p>
                </div>
              ))}
            </div>

            {/* Color Palette */}
            <div>
              <h2 className="font-display text-xl font-extrabold mb-4">Palette Tokens (Click to Copy)</h2>
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
                {DESIGN_TOKENS.palette.map((c) => (
                  <button
                    key={c.token}
                    type="button"
                    onClick={() => handleCopy(c.hex)}
                    className="bg-slate-800/90 hover:bg-slate-800 rounded-2xl p-3 border border-slate-700 text-left transition-transform hover:-translate-y-0.5 cursor-pointer"
                  >
                    <div
                      className="h-16 rounded-xl border border-white/10 mb-3 flex items-end justify-end p-2"
                      style={{ backgroundColor: c.hex }}
                    >
                      <span className="px-2 py-0.5 rounded bg-black/55 text-[10px] font-mono text-white flex items-center gap-1">
                        {copiedHex === c.hex ? <Check className="w-3 h-3 text-emerald-400" /> : <Copy className="w-3 h-3" />}
                        {copiedHex === c.hex ? 'Copied' : c.hex}
                      </span>
                    </div>
                    <p className="text-xs font-bold text-white">{c.name}</p>
                    <p className="text-[11px] font-mono text-sky-300">{c.token}</p>
                    <p className="text-[11px] text-slate-400 mt-1 leading-snug">{c.role}</p>
                  </button>
                ))}
              </div>
            </div>

            {/* 3D & Interaction Architecture + Soundboard */}
            <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
              <div className="bg-slate-800/80 rounded-3xl p-6 border border-slate-700 space-y-4">
                <h2 className="font-display text-xl font-extrabold flex items-center gap-2">
                  <Sparkles className="w-4 h-4 text-amber-400" />
                  <span>3D, Scroll &amp; Cursor Architecture</span>
                </h2>
                {DESIGN_TOKENS.interactionArchitecture.map((item) => (
                  <div key={item.title} className="p-3.5 rounded-xl bg-slate-900/90 border border-slate-700/80">
                    <p className="text-xs font-bold text-white">{item.title}</p>
                    <p className="text-[11px] text-slate-300 mt-1 leading-relaxed">{item.detail}</p>
                  </div>
                ))}
              </div>

              <div className="bg-slate-800/80 rounded-3xl p-6 border border-slate-700 space-y-4">
                <h2 className="font-display text-xl font-extrabold">Web Audio Micro-SFX Soundboard</h2>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  {DESIGN_TOKENS.sfxMap.map((sfx) => (
                    <button
                      key={sfx.id}
                      type="button"
                      onClick={() => playTestSfx(sfx.id)}
                      className="p-4 rounded-2xl bg-slate-900 hover:bg-cosmic-800 border border-slate-700 hover:border-sky-400/50 text-left transition-colors cursor-pointer group"
                    >
                      <div className="flex items-center justify-between mb-1.5">
                        <span className="text-xs font-bold text-white">{sfx.label}</span>
                        <Volume2 className="w-4 h-4 text-amber-400 group-hover:scale-110 transition-transform" />
                      </div>
                      <p className="text-[11px] text-slate-300">{sfx.trigger}</p>
                      <p className="text-[10px] font-mono text-sky-300 mt-1">{sfx.detail}</p>
                    </button>
                  ))}
                </div>
              </div>
            </div>

            {/* Downloadable Figma SVG Kit */}
            <div>
              <h2 className="font-display text-xl font-extrabold mb-4">Exportable SVG Assets for Figma</h2>
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                {DESIGN_TOKENS.figmaKitAssets.map((asset) => (
                  <div
                    key={asset.file}
                    className="bg-slate-800/80 rounded-2xl p-4 border border-slate-700 flex flex-col justify-between gap-4"
                  >
                    <div className="h-32 rounded-xl bg-[#13183A] border border-white/10 flex items-center justify-center p-4">
                      <img src={asset.file} alt={asset.name} className="max-h-full max-w-full object-contain" />
                    </div>
                    <div>
                      <p className="text-xs font-bold text-white">{asset.name}</p>
                      <p className="text-[11px] text-slate-400 mt-0.5">{asset.hint}</p>
                      <a
                        href={asset.file}
                        download
                        onClick={() => soundEngine.playPop()}
                        className="mt-3 w-full py-2 px-3 rounded-xl bg-brand-600 hover:bg-brand-500 text-white text-xs font-bold flex items-center justify-center gap-1.5"
                      >
                        <Download className="w-3.5 h-3.5" />
                        <span>Download SVG</span>
                      </a>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
