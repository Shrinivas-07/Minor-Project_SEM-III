import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { soundEngine } from '../../utils/soundEngine';

/**
 * PathyMascot — Sculpted 3D-Shaded Compass-Owl Companion
 * Designed without cheesy emojis or synthetic chatbot banter; provides subtle
 * animated personality and optional concise domain cues.
 */
export default function PathyMascot({
  mood = 'happy',
  speechText = null,
  size = 96,
  interactive = true,
  className = '',
  showSpeech = true,
  accentHex = '#2563EB',
}) {
  const [isBlinking, setIsBlinking] = useState(false);
  const [pulseCount, setPulseCount] = useState(0);

  useEffect(() => {
    const interval = setInterval(() => {
      setIsBlinking(true);
      setTimeout(() => setIsBlinking(false), 150);
    }, 3900);
    return () => clearInterval(interval);
  }, []);

  const handleTap = () => {
    if (!interactive) return;
    soundEngine.playSparkle();
    setPulseCount((c) => c + 1);
  };

  const isJoyful = mood === 'celebrate' || mood === 'excited' || pulseCount > 0;

  return (
    <div className={`relative inline-flex flex-col items-center select-none ${className}`}>
      <AnimatePresence mode="wait">
        {showSpeech && speechText && (
          <motion.div
            key={speechText}
            initial={{ opacity: 0, y: 6, scale: 0.94 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: -4, scale: 0.95 }}
            transition={{ type: 'spring', stiffness: 360, damping: 24 }}
            className="mb-2 max-w-[235px] px-3.5 py-2 rounded-2xl bg-white text-cosmic-950 border border-cosmic-950/15 shadow-lg text-[11.5px] font-semibold leading-snug text-center relative z-20"
          >
            <span>{speechText}</span>
            <span className="absolute -bottom-1.5 left-1/2 -translate-x-1/2 w-2.5 h-2.5 bg-white border-r border-b border-cosmic-950/15 rotate-45" />
          </motion.div>
        )}
      </AnimatePresence>

      <motion.button
        type="button"
        onClick={handleTap}
        data-cursor={interactive ? 'Companion' : undefined}
        data-cursor-color={accentHex}
        aria-label="ClearPath Companion"
        whileHover={interactive ? { scale: 1.07, rotate: [-1, 2, 0] } : undefined}
        whileTap={interactive ? { scale: 0.92, y: 3 } : undefined}
        animate={
          isJoyful
            ? { y: [0, -6, 0], rotate: [0, -3, 3, 0] }
            : { y: [0, -4, 0] }
        }
        transition={
          isJoyful
            ? { duration: 1.8, repeat: Infinity, ease: 'easeInOut' }
            : { duration: 3, repeat: Infinity, ease: 'easeInOut' }
        }
        className={`relative focus:outline-none ${interactive ? 'cursor-pointer' : 'cursor-default'}`}
        style={{ width: size, height: size }}
      >
        <div
          className="absolute inset-2 rounded-full blur-xl opacity-45 pointer-events-none transition-colors duration-500"
          style={{
            background: `radial-gradient(circle, ${accentHex}B3 0%, rgba(139,92,246,0.4) 65%, transparent 100%)`,
          }}
        />

        <svg
          viewBox="0 0 140 140"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
          className="w-full h-full relative z-10 drop-shadow-[0_10px_18px_rgba(16,13,48,0.28)]"
        >
          <defs>
            <linearGradient id="pathyBodyGrad" x1="30" y1="28" x2="110" y2="116" gradientUnits="userSpaceOnUse">
              <stop offset="0%" stopColor="#3B82F6" />
              <stop offset="55%" stopColor="#2563EB" />
              <stop offset="100%" stopColor="#1E3A8A" />
            </linearGradient>
            <linearGradient id="pathyVisorGrad" x1="38" y1="38" x2="102" y2="74" gradientUnits="userSpaceOnUse">
              <stop offset="0%" stopColor="#1E1B4B" />
              <stop offset="100%" stopColor="#0F172A" />
            </linearGradient>
          </defs>

          {/* Sculpted Owl Ear Tufts */}
          <path d="M35 39 C29 22 45 19 52 30 Z" fill="#2563EB" />
          <path d="M37 32 C34 25 42 23 46 28 Z" fill="#F59E0B" />
          <path d="M105 39 C111 22 95 19 88 30 Z" fill="#2563EB" />
          <path d="M103 32 C106 25 98 23 94 28 Z" fill="#F59E0B" />

          {/* Wings */}
          <motion.path
            d="M28 74 C14 78 14 99 29 102 C35 103 38 92 36 80 Z"
            fill="#1D4ED8"
            stroke="#100D30"
            strokeWidth="3"
            animate={mood === 'waving' ? { rotate: [0, -16, 6, -12, 0] } : { rotate: [0, -3, 0] }}
            transition={{ duration: 1.6, repeat: Infinity, ease: 'easeInOut' }}
            style={{ originX: '34px', originY: '82px' }}
          />
          <motion.path
            d="M112 74 C126 78 126 99 111 102 C105 103 102 92 104 80 Z"
            fill="#1D4ED8"
            stroke="#100D30"
            strokeWidth="3"
            animate={{ rotate: [0, 3, 0] }}
            transition={{ duration: 1.6, repeat: Infinity, ease: 'easeInOut' }}
            style={{ originX: '106px', originY: '82px' }}
          />

          {/* 3D Shaded Rounded Body */}
          <rect
            x="30"
            y="28"
            width="80"
            height="88"
            rx="40"
            fill="url(#pathyBodyGrad)"
            stroke="#100D30"
            strokeWidth="3.5"
          />

          {/* Warm Paper Belly */}
          <rect x="42" y="74" width="56" height="36" rx="22" fill="#FAF8F3" />

          {/* ClearPath North-East Crest */}
          <circle cx="70" cy="92" r="13" fill="#17153B" />
          <path
            d="M64 98 C66 94 70 90 76 85 M71 85 H76 V90"
            stroke="#38BDF8"
            strokeWidth="2.6"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
          <circle cx="64" cy="98" r="2" fill="#F59E0B" />

          {/* Visor */}
          <rect
            x="37"
            y="38"
            width="66"
            height="36"
            rx="18"
            fill="url(#pathyVisorGrad)"
            stroke="#60A5FA"
            strokeWidth="2.2"
          />
          <path d="M46 44 H62" stroke="#FFFFFF" strokeOpacity="0.35" strokeWidth="3" strokeLinecap="round" />

          {/* Eyes */}
          {isBlinking ? (
            <>
              <path d="M50 56 Q55 59 60 56" stroke="#FFFFFF" strokeWidth="3" strokeLinecap="round" />
              <path d="M80 56 Q85 59 90 56" stroke="#FFFFFF" strokeWidth="3" strokeLinecap="round" />
            </>
          ) : isJoyful ? (
            <>
              <path d="M49 58 Q55 49 61 58" stroke="#38BDF8" strokeWidth="3.5" strokeLinecap="round" />
              <path d="M79 58 Q85 49 91 58" stroke="#38BDF8" strokeWidth="3.5" strokeLinecap="round" />
            </>
          ) : (
            <>
              <circle cx="55" cy="56" r="6.5" fill="#FFFFFF" />
              <circle cx={mood === 'thinking' ? 57 : 56} cy="55" r="3" fill="#17153B" />
              <circle cx="57.5" cy="53.5" r="1.4" fill="#FFFFFF" />
              <circle cx="85" cy="56" r="6.5" fill="#FFFFFF" />
              <circle cx={mood === 'thinking' ? 87 : 86} cy="55" r="3" fill="#17153B" />
              <circle cx="87.5" cy="53.5" r="1.4" fill="#FFFFFF" />
            </>
          )}

          {/* Soft Cheeks & Beak */}
          <ellipse cx="45" cy="63" rx="4.2" ry="2.4" fill="#F43F5E" opacity="0.65" />
          <ellipse cx="95" cy="63" rx="4.2" ry="2.4" fill="#F43F5E" opacity="0.65" />
          <path
            d="M66 59 L74 59 L70 65 Z"
            fill="#F59E0B"
            stroke="#100D30"
            strokeWidth="1.5"
            strokeLinejoin="round"
          />

          {/* Compass Antenna */}
          <line x1="70" y1="28" x2="70" y2="17" stroke="#100D30" strokeWidth="3" strokeLinecap="round" />
          <circle cx="70" cy="14" r="5" fill="#F59E0B" stroke="#100D30" strokeWidth="2.5" />

          {/* Feet */}
          <rect x="49" y="113" width="14" height="8" rx="4" fill="#F59E0B" stroke="#100D30" strokeWidth="2.5" />
          <rect x="77" y="113" width="14" height="8" rx="4" fill="#F59E0B" stroke="#100D30" strokeWidth="2.5" />
        </svg>
      </motion.button>
    </div>
  );
}
