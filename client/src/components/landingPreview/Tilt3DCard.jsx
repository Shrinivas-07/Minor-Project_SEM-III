import React, { useRef, useState } from 'react';
import { motion, useMotionValue, useSpring, useTransform } from 'framer-motion';

/**
 * Tilt3DCard — GPU-Accelerated 3D Perspective Card
 * Tilts smoothly toward the cursor in 3D space with an optional specular glare layer.
 */
export default function Tilt3DCard({
  children,
  className = '',
  maxTilt = 8,
  glowColor = 'rgba(59, 130, 246, 0.18)',
  cursorLabel = '',
  cursorColor = '#3B82F6',
}) {
  const ref = useRef(null);
  const [hovered, setHovered] = useState(false);

  const rawX = useMotionValue(0.5);
  const rawY = useMotionValue(0.5);

  const springX = useSpring(rawX, { stiffness: 260, damping: 24 });
  const springY = useSpring(rawY, { stiffness: 260, damping: 24 });

  const rotateX = useTransform(springY, [0, 1], [maxTilt, -maxTilt]);
  const rotateY = useTransform(springX, [0, 1], [-maxTilt, maxTilt]);
  const glareX = useTransform(springX, [0, 1], ['0%', '100%']);
  const glareY = useTransform(springY, [0, 1], ['0%', '100%']);

  const handleMove = (e) => {
    if (!ref.current) return;
    const rect = ref.current.getBoundingClientRect();
    const px = Math.min(1, Math.max(0, (e.clientX - rect.left) / rect.width));
    const py = Math.min(1, Math.max(0, (e.clientY - rect.top) / rect.height));
    rawX.set(px);
    rawY.set(py);
  };

  const handleLeave = () => {
    setHovered(false);
    rawX.set(0.5);
    rawY.set(0.5);
  };

  return (
    <div style={{ perspective: 1100 }} className="h-full">
      <motion.div
        ref={ref}
        onMouseEnter={() => setHovered(true)}
        onMouseMove={handleMove}
        onMouseLeave={handleLeave}
        style={{
          rotateX,
          rotateY,
          transformStyle: 'preserve-3d',
        }}
        data-cursor={cursorLabel || undefined}
        data-cursor-color={cursorColor || undefined}
        className={`relative h-full will-change-transform ${className}`}
      >
        {/* Dynamic Cursor-Following Specular Sheen */}
        <motion.div
          aria-hidden="true"
          className="pointer-events-none absolute inset-0 rounded-[inherit] transition-opacity duration-200 z-10"
          style={{
            opacity: hovered ? 1 : 0,
            background: useTransform(
              [glareX, glareY],
              ([x, y]) =>
                `radial-gradient(280px circle at ${x} ${y}, ${glowColor}, transparent 75%)`
            ),
          }}
        />
        <div className="relative z-20 h-full">{children}</div>
      </motion.div>
    </div>
  );
}
