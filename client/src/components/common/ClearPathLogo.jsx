import React, { useId } from 'react';

/**
 * ClearPathIcon - Product-Relevant Career Discovery & Roadmap Emblem
 * Visual story for ClearPath:
 * 1. Compass Horizon Disc (Aptitude exploration & clear direction)
 * 2. Perspective Winding Ascending Career Road (Structured roadmap from confusion to clarity)
 * 3. Warm Amber Destination Pin at Summit (Target career goal unlocked)
 */
export function ClearPathIcon({ className = 'w-6 h-6' }) {
  const uid = useId().replace(/:/g, '');
  const discId = `cp-disc-${uid}`;
  const ringId = `cp-ring-${uid}`;
  const roadId = `cp-road-${uid}`;
  const pinId = `cp-pin-${uid}`;

  return (
    <svg
      viewBox="0 0 36 36"
      fill="none"
      className={className}
      aria-hidden="true"
    >
      <defs>
        <linearGradient id={discId} x1="6" y1="6" x2="30" y2="30" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#1E2B6B" />
          <stop offset="60%" stopColor="#111842" />
          <stop offset="100%" stopColor="#090D26" />
        </linearGradient>
        <linearGradient id={ringId} x1="4" y1="4" x2="32" y2="32" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#38BDF8" stopOpacity="0.8" />
          <stop offset="100%" stopColor="#818CF8" stopOpacity="0.35" />
        </linearGradient>
        <linearGradient id={roadId} x1="10" y1="31" x2="24" y2="14" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#38BDF8" />
          <stop offset="45%" stopColor="#BAE6FD" />
          <stop offset="100%" stopColor="#FFFFFF" />
        </linearGradient>
        <linearGradient id={pinId} x1="19" y1="3" x2="29" y2="14" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FDE68A" />
          <stop offset="50%" stopColor="#F59E0B" />
          <stop offset="100%" stopColor="#EA580C" />
        </linearGradient>
      </defs>

      {/* Compass Horizon Disc */}
      <circle
        cx="18"
        cy="19"
        r="13.8"
        fill={`url(#${discId})`}
        stroke={`url(#${ringId})`}
        strokeWidth="1.4"
      />

      {/* Subtle Compass Cardinal Guide Marks */}
      <path d="M 4.8 19 H 6.8" stroke="#7DD3FC" strokeOpacity="0.45" strokeWidth="1.3" strokeLinecap="round" />
      <path d="M 29.2 19 H 31.2" stroke="#7DD3FC" strokeOpacity="0.45" strokeWidth="1.3" strokeLinecap="round" />
      <path d="M 18 5.8 V 7.8" stroke="#7DD3FC" strokeOpacity="0.45" strokeWidth="1.3" strokeLinecap="round" />

      {/* Winding Ascending Perspective Career Road (Wide Foreground -> Summit) */}
      <path
        d="M 8.4 29.2 C 12.2 26.3, 14.8 24.4, 13.4 22.0 C 11.8 19.2, 15.5 15.6, 22.4 14.3 L 24.7 15.1 C 19.7 17.3, 17.8 19.8, 19.6 22.6 C 21.8 25.8, 19.1 29.1, 16.9 31.5 Q 12.4 31.3, 8.4 29.2 Z"
        fill={`url(#${roadId})`}
      />

      {/* Center Roadmap Lane Line */}
      <path
        d="M 13.0 29.6 C 16.4 26.8, 17.5 24.2, 16.4 22.0 C 15.1 19.6, 17.9 16.7, 23.4 14.8"
        stroke="#0F172A"
        strokeOpacity="0.38"
        strokeWidth="1.25"
        strokeLinecap="round"
        strokeDasharray="2.1 2.3"
      />

      {/* Student Starting Checkpoint */}
      <circle cx="12.7" cy="29.8" r="1.6" fill="#10B981" stroke="#ECFDF5" strokeWidth="0.9" />

      {/* Destination Waypoint Pin at Summit */}
      <path
        d="M 23.8 2.6 C 20.8 2.6, 18.7 4.8, 18.7 7.6 C 18.7 10.6, 22.3 13.0, 23.8 14.6 C 25.3 13.0, 28.9 10.6, 28.9 7.6 C 28.9 4.8, 26.8 2.6, 23.8 2.6 Z"
        fill={`url(#${pinId})`}
      />
      <circle cx="23.8" cy="7.5" r="2.0" fill="#0B102B" />
      <circle cx="23.8" cy="7.5" r="0.85" fill="#FEF3C7" />
    </svg>
  );
}

/**
 * ClearPathLogo - Brand Emblem Crest + Wordmark Lockup
 */
export default function ClearPathLogo({
  size = 'md',
  showText = true,
  subtitle = null,
  variant = 'dark',
  badge = true,
  className = '',
  iconClassName = '',
  textClassName = '',
}) {
  const sizeMap = {
    sm: { badge: 'w-8 h-8 rounded-xl', icon: 'w-7 h-7', text: 'text-base', sub: 'text-[10px]' },
    md: { badge: 'w-10 h-10 rounded-xl', icon: 'w-8 h-8', text: 'text-[1.18rem]', sub: 'text-[10.5px]' },
    lg: { badge: 'w-12 h-12 rounded-2xl', icon: 'w-10 h-10', text: 'text-xl', sub: 'text-xs' },
    xl: { badge: 'w-14 h-14 rounded-2xl', icon: 'w-11 h-11', text: 'text-2xl', sub: 'text-sm' },
  };

  const currentSize = sizeMap[size] || sizeMap.md;

  const badgeSurface =
    variant === 'dark'
      ? 'bg-[#090D24] border border-white/15 border-t-sky-300/35 shadow-[0_6px_20px_-6px_rgba(56,189,248,0.4)] group-hover:border-sky-400/50 group-hover:shadow-[0_8px_24px_-4px_rgba(245,158,11,0.35)] group-hover:scale-105'
      : 'bg-slate-900 border border-indigo-400/30 shadow-md group-hover:scale-105';

  const textPrimary = variant === 'dark' ? 'text-white' : 'text-slate-900';
  const textMuted = variant === 'dark' ? 'text-slate-400' : 'text-slate-500';

  return (
    <div className={`inline-flex items-center gap-3 ${className}`}>
      {badge ? (
        <div
          className={`relative overflow-hidden ${currentSize.badge} ${badgeSurface} flex items-center justify-center transition-all duration-300 shrink-0`}
        >
          <ClearPathIcon className={`relative z-10 ${currentSize.icon} ${iconClassName}`} />
        </div>
      ) : (
        <ClearPathIcon className={`${currentSize.icon} ${iconClassName}`} />
      )}

      {showText && (
        <div className={`flex flex-col text-left ${textClassName}`}>
          <span className={`font-display font-extrabold ${currentSize.text} tracking-[-0.03em] leading-none flex items-baseline`}>
            <span className={textPrimary}>Clear</span>
            <span className="text-transparent bg-clip-text bg-gradient-to-r from-sky-300 via-cyan-200 to-amber-300">
              Path
            </span>
          </span>
          {subtitle && (
            <span className={`${currentSize.sub} font-semibold tracking-wide ${textMuted} mt-1 leading-none`}>
              {subtitle}
            </span>
          )}
        </div>
      )}
    </div>
  );
}
