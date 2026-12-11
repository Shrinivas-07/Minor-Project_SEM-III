import React, { useState, useEffect } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { motion } from 'framer-motion';
import { MessageSquare, User, LogOut, Menu, X, Volume2, VolumeX } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import { useAssessment } from '../../context/AssessmentContext';
import ClearPathLogo from './ClearPathLogo';
import { trackChromaGlow } from '../../utils/pointerGlow';
import { soundEngine } from '../../utils/soundEngine';

export default function Navbar() {
  const location = useLocation();
  const { user, profile, signOut } = useAuth();
  const { openAiMentor } = useAssessment();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [profileDropdownOpen, setProfileDropdownOpen] = useState(false);
  const [sfxOn, setSfxOn] = useState(() => soundEngine.isEnabled());

  useEffect(() => soundEngine.subscribe(setSfxOn), []);

  const navLinks = [
    { name: 'Home', path: '/' },
    { name: 'Assessment', path: '/assessment' },
    { name: 'Careers', path: '/careers' },
    { name: 'Resources', path: '/resources' },
    { name: 'Advisor', path: '/mentor' },
  ];

  const isActive = (path) => {
    if (path === '/') return location.pathname === '/';
    return location.pathname.startsWith(path);
  };

  return (
    <header className="sticky top-0 z-40 w-full bg-[#090C1E]/88 backdrop-blur-xl border-b border-white/10">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between">
        {/* Brand Logo */}
        <Link to="/" onClick={() => soundEngine.playPop()} className="group">
          <ClearPathLogo variant="dark" size="md" subtitle="Career Guidance Platform" />
        </Link>

        {/* Desktop Navigation Links */}
        <nav className="hidden md:flex items-center gap-1.5">
          {navLinks.map((link) => {
            const active = isActive(link.path);
            return (
              <Link
                key={link.name}
                to={link.path}
                onClick={() => soundEngine.playTab()}
                onMouseMove={trackChromaGlow}
                className={`chroma-tab relative px-3.5 py-2 rounded-xl text-sm font-medium transition-colors ${
                  active
                    ? 'chroma-tab-active bg-[#141A3B] text-white font-semibold border border-white/15'
                    : 'text-slate-300 hover:text-white bg-transparent hover:bg-white/5 border border-transparent'
                }`}
              >
                {active && (
                  <motion.span
                    layoutId="navbar-active-indicator"
                    transition={{ type: 'spring', stiffness: 420, damping: 32 }}
                    className="absolute inset-x-3 -bottom-px h-0.5 rounded-full bg-gradient-to-r from-sky-400 via-indigo-400 to-amber-400"
                  />
                )}
                <span>{link.name}</span>
              </Link>
            );
          })}
        </nav>

        {/* Right Actions */}
        <div className="hidden md:flex items-center gap-2.5">
          <button
            type="button"
            onClick={() => soundEngine.toggle()}
            className={`flex items-center gap-1.5 px-2.5 py-1.5 rounded-xl text-xs font-semibold border transition-colors cursor-pointer ${
              sfxOn
                ? 'bg-emerald-500/15 text-emerald-300 border-emerald-400/30 hover:bg-emerald-500/25'
                : 'bg-white/5 text-slate-400 border-white/10 hover:text-slate-200'
            }`}
            title="Toggle UI Sound Effects"
          >
            {sfxOn ? <Volume2 className="w-3.5 h-3.5" /> : <VolumeX className="w-3.5 h-3.5" />}
            <span className="hidden lg:inline">{sfxOn ? 'Sound' : 'Muted'}</span>
          </button>

          <button
            onClick={() => {
              soundEngine.playPop();
              openAiMentor();
            }}
            onMouseMove={trackChromaGlow}
            className="chroma-tab flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-semibold text-slate-100 bg-[#13183A] border border-white/15 hover:bg-[#19204B] cursor-pointer"
            title="Open Career Advisor"
          >
            <MessageSquare className="w-3.5 h-3.5 text-sky-400" />
            <span>Career Advisor</span>
          </button>

          {user ? (
            <div className="relative">
              <button
                onClick={() => setProfileDropdownOpen(!profileDropdownOpen)}
                className="flex items-center gap-2 pl-1.5 pr-3 py-1 rounded-full border border-white/15 bg-[#13183A] hover:bg-[#1B224D] transition-colors cursor-pointer"
              >
                <img
                  src={profile?.avatar_url || 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100&auto=format&fit=crop&q=80'}
                  alt="avatar"
                  className="w-7 h-7 rounded-full object-cover border border-white/20"
                />
                <span className="text-xs font-semibold text-slate-100 max-w-[110px] truncate">
                  {profile?.full_name || 'Account'}
                </span>
              </button>

              {profileDropdownOpen && (
                <div className="absolute right-0 mt-2 w-56 rounded-xl bg-[#0F1430] border border-white/15 shadow-2xl py-1.5 z-50">
                  <div className="px-4 py-2.5 border-b border-white/10">
                    <p className="text-xs font-bold text-white truncate">{profile?.full_name || 'Student'}</p>
                    <p className="text-[11px] text-slate-400 truncate mt-0.5">{user?.email}</p>
                  </div>
                  <Link
                    to="/dashboard"
                    onClick={() => setProfileDropdownOpen(false)}
                    className="flex items-center gap-2 px-4 py-2 text-xs font-medium text-slate-200 hover:bg-white/10"
                  >
                    <User className="w-4 h-4 text-sky-400" />
                    Profile &amp; Saved Careers
                  </Link>
                  <button
                    onClick={() => {
                      setProfileDropdownOpen(false);
                      signOut();
                    }}
                    className="w-full flex items-center gap-2 px-4 py-2 text-xs font-medium text-rose-400 hover:bg-rose-500/15 text-left"
                  >
                    <LogOut className="w-4 h-4 text-rose-400" />
                    Sign Out
                  </button>
                </div>
              )}
            </div>
          ) : (
            <div className="flex items-center gap-2 pl-1">
              <Link
                to="/login"
                onClick={() => soundEngine.playPop()}
                className="px-3.5 py-2 rounded-lg text-xs font-semibold text-slate-200 hover:text-white hover:bg-white/10 transition-colors"
              >
                Sign In
              </Link>
              <Link
                to="/register"
                onClick={() => soundEngine.playPop(1.08)}
                className="px-4 py-2 rounded-xl text-xs font-bold bg-brand-600 hover:bg-brand-500 text-white border-b-2 border-brand-800 tactile-btn"
              >
                Create Account
              </Link>
            </div>
          )}
        </div>

        {/* Mobile Menu Controls */}
        <div className="flex md:hidden items-center gap-2">
          <button
            type="button"
            onClick={() => soundEngine.toggle()}
            className="p-2 rounded-lg text-slate-200 bg-white/10 hover:bg-white/15"
            aria-label="Toggle Sound"
          >
            {sfxOn ? <Volume2 className="w-4 h-4 text-emerald-400" /> : <VolumeX className="w-4 h-4 text-slate-400" />}
          </button>
          <button
            onClick={() => openAiMentor()}
            className="p-2 rounded-lg text-slate-200 bg-white/10 hover:bg-white/15"
            aria-label="Open Career Advisor"
          >
            <MessageSquare className="w-5 h-5 text-sky-400" />
          </button>
          <button
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            className="p-2 rounded-lg text-slate-200 hover:text-white hover:bg-white/10"
            aria-label="Toggle menu"
          >
            {mobileMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
          </button>
        </div>
      </div>

      {/* Mobile Drawer */}
      {mobileMenuOpen && (
        <div className="md:hidden border-t border-white/10 bg-[#0A0E24] px-4 pt-3 pb-6 space-y-1 shadow-2xl">
          {navLinks.map((link) => (
            <Link
              key={link.name}
              to={link.path}
              onClick={() => {
                soundEngine.playTab();
                setMobileMenuOpen(false);
              }}
              className={`block px-3 py-2.5 rounded-lg text-sm font-medium ${
                isActive(link.path)
                  ? 'bg-brand-600/25 text-white font-semibold border border-brand-500/30'
                  : 'text-slate-300 hover:bg-white/5'
              }`}
            >
              {link.name}
            </Link>
          ))}
          <div className="pt-3 mt-2 border-t border-white/10 flex flex-col gap-2">
            {user ? (
              <>
                <Link
                  to="/dashboard"
                  onClick={() => setMobileMenuOpen(false)}
                  className="px-3 py-2 text-sm font-medium text-slate-200 flex items-center gap-2"
                >
                  <User className="w-4 h-4 text-sky-400" /> My Profile
                </Link>
                <button
                  onClick={() => {
                    setMobileMenuOpen(false);
                    signOut();
                  }}
                  className="px-3 py-2 text-sm font-medium text-rose-400 text-left flex items-center gap-2"
                >
                  <LogOut className="w-4 h-4" /> Sign Out
                </button>
              </>
            ) : (
              <div className="flex flex-col gap-2 pt-1">
                <Link
                  to="/login"
                  onClick={() => setMobileMenuOpen(false)}
                  className="w-full text-center py-2.5 text-sm font-semibold text-slate-100 bg-white/10 rounded-lg hover:bg-white/15 transition-colors"
                >
                  Sign In
                </Link>
                <Link
                  to="/register"
                  onClick={() => setMobileMenuOpen(false)}
                  className="w-full text-center py-2.5 text-sm font-semibold text-white bg-brand-600 rounded-lg hover:bg-brand-500 transition-colors"
                >
                  Create Account
                </Link>
              </div>
            )}
          </div>
        </div>
      )}
    </header>
  );
}
