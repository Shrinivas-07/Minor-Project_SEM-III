/**
 * ClearPath Design System Specification
 * Grounded in 60-30-10 Dark Cosmic EdTech Color Science (Focus, Clarity & Motivation)
 */

export const DESIGN_TOKENS = {
  themeName: 'ClearPath — Dark Cosmic EdTech Color Science & 3D Interaction System',
  colorScienceRule: [
    {
      share: '60% Deep Cosmic Obsidian Canvas',
      hex: '#070918',
      psychology: 'Low-glare deep midnight indigo-obsidian base reduces screen fatigue during long career exploration and 36-trait sessions while making data pop.',
    },
    {
      share: '30% Elevated Indigo Glass & Crisp Polar Ink',
      hex: '#0F1430 / #F8FAFC',
      psychology: 'Layered translucent indigo cards (#0F1430 / #13183A) paired with high-contrast #F8FAFC and #CBD5E1 typography deliver effortless legibility.',
    },
    {
      share: '10% Field-Specific Dopamine Accents',
      hex: '#3B82F6 / #10B981 / #F59E0B / #F43F5E',
      psychology: 'Localized luminous accents per academic discipline guide attention to career fit percentages, roadmaps, and interactive 3D landmarks.',
    },
  ],
  palette: [
    { name: 'Cosmic Obsidian Canvas', token: 'surface.base', hex: '#070918', role: 'Primary reading & exploration canvas (60%)' },
    { name: 'Elevated Indigo Glass', token: 'surface.card', hex: '#0F1430', role: 'Primary cards, modals & interactive containers (30%)' },
    { name: 'Deep Nebula Panel', token: 'surface.panel', hex: '#13183A', role: 'Nested cards, filter rails & inputs' },
    { name: 'Crisp Polar Ink', token: 'ink.polar', hex: '#F8FAFC', role: 'High-contrast headings, labels & primary stats' },
    { name: 'Tech Cobalt', token: 'field.tech', hex: '#3B82F6', role: 'Software, AI & primary CTA actions' },
    { name: 'Bio Mint', token: 'field.bio', hex: '#10B981', role: 'Healthcare, fit scores & milestone completion' },
    { name: 'Aerospace Cyan', token: 'field.aero', hex: '#06B6D4', role: 'Aviation, Space & Deep Engineering' },
    { name: 'Creative Coral', token: 'field.design', hex: '#F43F5E', role: 'Design, Media & storytelling fields' },
    { name: 'Governance Amber', token: 'field.govt', hex: '#F59E0B', role: 'UPSC, Law, achievements & highlights' },
    { name: 'Quant Violet', token: 'field.finance', hex: '#8B5CF6', role: 'Finance, AI Mentor & advisory tools' },
  ],
  typography: [
    { role: 'Display Headlines', family: 'Plus Jakarta Sans (800)', size: '52px–64px', tracking: '-0.03em' },
    { role: 'Numeric & Milestone Accent', family: 'Fredoka (600–700)', size: '14px–28px', tracking: '0em' },
    { role: 'Body Copy', family: 'Inter (400–600)', size: '15px–17px', tracking: '-0.005em' },
    { role: 'Compensation & Match %', family: 'JetBrains Mono (700)', size: '12px–15px', tracking: '-0.02em' },
  ],
  interactionArchitecture: [
    {
      title: 'Interactive WebGL 3D Career Compass',
      detail: 'Three.js orbital polyhedron & satellite nodes with drag rotation, scroll parallax, and live color shifting by career sector.',
    },
    {
      title: 'GPU 3D Perspective Tilt Cards',
      detail: 'Career cards, pillars, and assessment tiles respond to pointer position with smooth spring rotateX/rotateY and specular sheen.',
    },
    {
      title: 'Scroll-Linked Narrative Choreography',
      detail: 'Top field-spectrum progress ribbon, hero depth transitions, and GPU-accelerated section motion.',
    },
    {
      title: 'Context-Aware Magnetic Cursor',
      detail: 'Zero-rerender Framer Motion spring cursor that morphs with contextual action pills (Rotate 3D, Explore, Compare, Ask AI).',
    },
  ],
  sfxMap: [
    { id: 'pop', label: 'Soft Tactile Pop', trigger: 'Buttons, field selectors, milestone checks', detail: '420Hz -> 760Hz sine glide (80ms)' },
    { id: 'tick', label: 'Pentatonic Slider Tick', trigger: 'Dragging 36-Trait or Hero sliders (1–10)', detail: 'C5–A6 triangle chime (90ms)' },
    { id: 'tab', label: 'Clean Tab Snap', trigger: 'Switching screens, tabs & layout modes', detail: '640Hz -> 480Hz tactile snap (55ms)' },
    { id: 'sparkle', label: 'Match Chime', trigger: 'Calculating Top-10 matches & high fit', detail: '4-note major arpeggio (230ms)' },
  ],
  figmaKitAssets: [
    {
      name: 'Compass Companion (Happy)',
      file: '/figma-kit/pathy-mascot-happy.svg',
      hint: 'Editable layered vector for onboarding & mentor',
    },
    {
      name: 'Compass Companion (Milestone)',
      file: '/figma-kit/pathy-mascot-celebrate.svg',
      hint: 'Match celebration & roadmap completion states',
    },
    {
      name: 'ClearPath Brand Crest',
      file: '/figma-kit/clearpath-brand-badge.svg',
      hint: 'Primary app mark and navigation anchor',
    },
    {
      name: 'Top Match Crest',
      file: '/figma-kit/sticker-ai-rocket.svg',
      hint: 'Match percentage badge sticker',
    },
  ],
};
