import React, { useEffect, useState } from 'react';
import { motion, useMotionValue, useSpring, AnimatePresence } from 'framer-motion';

/**
 * StudentCursor — Context-Aware Magnetic Cursor
 * Uses Framer Motion motion values + springs for zero React re-renders during movement.
 * Automatically disables on touch devices and prefers-reduced-motion.
 * Reads [data-cursor] and [data-cursor-color] from hovered interactive ancestors.
 */
export default function StudentCursor({ enabled = true }) {
  const [visible, setVisible] = useState(false);
  const [label, setLabel] = useState('');
  const [accentColor, setAccentColor] = useState('#3B82F6');
  const [isPressed, setIsPressed] = useState(false);
  const [isInteractive, setIsInteractive] = useState(false);
  const [supported, setSupported] = useState(false);

  const mouseX = useMotionValue(-100);
  const mouseY = useMotionValue(-100);

  const ringX = useSpring(mouseX, { damping: 28, stiffness: 380, mass: 0.5 });
  const ringY = useSpring(mouseY, { damping: 28, stiffness: 380, mass: 0.5 });

  useEffect(() => {
    if (typeof window === 'undefined') return;
    const finePointer = window.matchMedia('(pointer: fine)').matches;
    const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    setSupported(finePointer && !reducedMotion && enabled);
  }, [enabled]);

  useEffect(() => {
    if (!supported) return;

    const handleMove = (e) => {
      mouseX.set(e.clientX);
      mouseY.set(e.clientY);
      if (!visible) setVisible(true);

      const target = e.target instanceof Element ? e.target : null;
      const cursorZone = target?.closest('[data-cursor]');
      const clickable = target?.closest('a, button, input[type="range"], [role="button"]');

      if (cursorZone) {
        setLabel(cursorZone.getAttribute('data-cursor') || '');
        setAccentColor(cursorZone.getAttribute('data-cursor-color') || '#3B82F6');
        setIsInteractive(true);
      } else if (clickable) {
        setLabel('');
        setAccentColor('#2563EB');
        setIsInteractive(true);
      } else {
        setLabel('');
        setAccentColor('#3B82F6');
        setIsInteractive(false);
      }
    };

    const handleLeave = () => setVisible(false);
    const handleDown = () => setIsPressed(true);
    const handleUp = () => setIsPressed(false);

    window.addEventListener('mousemove', handleMove, { passive: true });
    document.addEventListener('mouseleave', handleLeave);
    window.addEventListener('mousedown', handleDown);
    window.addEventListener('mouseup', handleUp);

    return () => {
      window.removeEventListener('mousemove', handleMove);
      document.removeEventListener('mouseleave', handleLeave);
      window.removeEventListener('mousedown', handleDown);
      window.removeEventListener('mouseup', handleUp);
    };
  }, [supported, visible, mouseX, mouseY]);

  if (!supported || !visible) return null;

  const hasLabel = Boolean(label);

  return (
    <div className="pointer-events-none fixed inset-0 z-[9999] overflow-hidden" aria-hidden="true">
      {/* Fluid Trailing Magnetic Halo / Context Pill */}
      <motion.div
        style={{
          x: ringX,
          y: ringY,
          translateX: '-50%',
          translateY: '-50%',
        }}
        animate={{
          width: hasLabel ? 'auto' : isInteractive ? 42 : 28,
          height: hasLabel ? 32 : isInteractive ? 42 : 28,
          scale: isPressed ? 0.86 : 1,
          borderColor: accentColor,
          backgroundColor: hasLabel ? '#17153B' : `${accentColor}1A`,
        }}
        transition={{ type: 'spring', stiffness: 420, damping: 26 }}
        className={`fixed top-0 left-0 rounded-full border-2 flex items-center justify-center backdrop-blur-sm shadow-sm ${
          hasLabel ? 'px-3.5' : ''
        }`}
      >
        <AnimatePresence mode="wait">
          {hasLabel && (
            <motion.span
              key={label}
              initial={{ opacity: 0, scale: 0.85 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.85 }}
              transition={{ duration: 0.12 }}
              className="text-[11px] font-bold tracking-wide text-white whitespace-nowrap"
            >
              {label}
            </motion.span>
          )}
        </AnimatePresence>
      </motion.div>

      {/* Instant Center Precision Dot */}
      {!hasLabel && (
        <motion.div
          style={{
            x: mouseX,
            y: mouseY,
            translateX: '-50%',
            translateY: '-50%',
            backgroundColor: accentColor,
          }}
          animate={{ scale: isPressed ? 1.5 : isInteractive ? 0.6 : 1 }}
          className="fixed top-0 left-0 w-2 h-2 rounded-full"
        />
      )}
    </div>
  );
}
