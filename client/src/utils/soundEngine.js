/**
 * ClearPath Micro-Sound Engine (Web Audio API Synthesizer)
 * Zero external audio downloads, instant 0ms response, respects browser autoplay policies,
 * and persists user preference cleanly in localStorage.
 */

const STORAGE_KEY = 'clearpath_sfx_enabled';

// Pentatonic frequencies (C5 -> E6) for pleasant, Duolingo-style marimba ticks
const PENTATONIC_SCALE = [
  523.25, // C5
  587.33, // D5
  659.25, // E5
  783.99, // G5
  880.0,  // A5
  1046.5, // C6
  1174.66,// D6
  1318.51,// E6
  1567.98,// G6
  1760.0, // A6
];

class SoundEngine {
  constructor() {
    this.ctx = null;
    this.lastTickTime = 0;
    this.lastHoverTime = 0;
    this.listeners = new Set();
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      this.enabled = saved === null ? true : saved === 'true';
    } catch {
      this.enabled = true;
    }
  }

  getContext() {
    if (typeof window === 'undefined') return null;
    if (!this.ctx) {
      const AudioCtx = window.AudioContext || window.webkitAudioContext;
      if (!AudioCtx) return null;
      this.ctx = new AudioCtx();
    }
    if (this.ctx.state === 'suspended') {
      this.ctx.resume().catch(() => {});
    }
    return this.ctx;
  }

  isEnabled() {
    return this.enabled;
  }

  subscribe(fn) {
    this.listeners.add(fn);
    return () => this.listeners.delete(fn);
  }

  setEnabled(next) {
    this.enabled = Boolean(next);
    try {
      localStorage.setItem(STORAGE_KEY, String(this.enabled));
    } catch {}
    this.listeners.forEach((fn) => fn(this.enabled));
  }

  toggle() {
    const next = !this.enabled;
    this.setEnabled(next);
    if (next) {
      this.playToggle(true);
    }
    return next;
  }

  /**
   * Soft tactile bubble pop for buttons, chips, and checklist ticks
   */
  playPop(pitchMultiplier = 1) {
    if (!this.enabled) return;
    const ctx = this.getContext();
    if (!ctx) return;

    const now = ctx.currentTime;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();

    osc.type = 'sine';
    osc.frequency.setValueAtTime(420 * pitchMultiplier, now);
    osc.frequency.exponentialRampToValueAtTime(760 * pitchMultiplier, now + 0.055);

    gain.gain.setValueAtTime(0.001, now);
    gain.gain.linearRampToValueAtTime(0.11, now + 0.008);
    gain.gain.exponentialRampToValueAtTime(0.001, now + 0.08);

    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(now);
    osc.stop(now + 0.085);
  }

  /**
   * Musical marimba/kalimba tick when dragging aptitude sliders (1..10)
   */
  playSliderTick(value = 5) {
    if (!this.enabled) return;
    const nowMs = performance.now();
    if (nowMs - this.lastTickTime < 48) return;
    this.lastTickTime = nowMs;

    const ctx = this.getContext();
    if (!ctx) return;

    const idx = Math.max(0, Math.min(PENTATONIC_SCALE.length - 1, Math.round(value) - 1));
    const freq = PENTATONIC_SCALE[idx];
    const now = ctx.currentTime;

    const osc = ctx.createOscillator();
    const gain = ctx.createGain();

    osc.type = 'triangle';
    osc.frequency.setValueAtTime(freq, now);

    gain.gain.setValueAtTime(0.001, now);
    gain.gain.linearRampToValueAtTime(0.09, now + 0.006);
    gain.gain.exponentialRampToValueAtTime(0.001, now + 0.09);

    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(now);
    osc.stop(now + 0.095);
  }

  /**
   * Crisp glass switch for tabs & artboard toggles
   */
  playTab() {
    if (!this.enabled) return;
    const ctx = this.getContext();
    if (!ctx) return;

    const now = ctx.currentTime;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();

    osc.type = 'triangle';
    osc.frequency.setValueAtTime(640, now);
    osc.frequency.exponentialRampToValueAtTime(480, now + 0.045);

    gain.gain.setValueAtTime(0.001, now);
    gain.gain.linearRampToValueAtTime(0.07, now + 0.005);
    gain.gain.exponentialRampToValueAtTime(0.001, now + 0.055);

    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(now);
    osc.stop(now + 0.06);
  }

  /**
   * Joyful ascending arpeggio chime for 95%+ matches, archetypes, & mascot pats
   */
  playSparkle() {
    if (!this.enabled) return;
    const ctx = this.getContext();
    if (!ctx) return;

    const notes = [523.25, 659.25, 783.99, 1046.5];
    const now = ctx.currentTime;

    notes.forEach((freq, idx) => {
      const start = now + idx * 0.055;
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();

      osc.type = 'sine';
      osc.frequency.setValueAtTime(freq, start);

      gain.gain.setValueAtTime(0.001, start);
      gain.gain.linearRampToValueAtTime(0.085, start + 0.01);
      gain.gain.exponentialRampToValueAtTime(0.001, start + 0.22);

      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(start);
      osc.stop(start + 0.23);
    });
  }

  /**
   * Whisper-soft hover tick (throttled so fast cursor sweeps stay peaceful)
   */
  playHover() {
    if (!this.enabled) return;
    const nowMs = performance.now();
    if (nowMs - this.lastHoverTime < 85) return;
    this.lastHoverTime = nowMs;

    const ctx = this.getContext();
    if (!ctx) return;

    const now = ctx.currentTime;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();

    osc.type = 'sine';
    osc.frequency.setValueAtTime(920, now);
    gain.gain.setValueAtTime(0.001, now);
    gain.gain.linearRampToValueAtTime(0.025, now + 0.004);
    gain.gain.exponentialRampToValueAtTime(0.001, now + 0.03);

    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(now);
    osc.stop(now + 0.035);
  }

  /**
   * Toggle sound feedback
   */
  playToggle(on = true) {
    const ctx = this.getContext();
    if (!ctx) return;

    const now = ctx.currentTime;
    const notes = on ? [523.25, 783.99] : [587.33, 392.0];
    notes.forEach((freq, i) => {
      const start = now + i * 0.05;
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(freq, start);
      gain.gain.setValueAtTime(0.001, start);
      gain.gain.linearRampToValueAtTime(0.08, start + 0.008);
      gain.gain.exponentialRampToValueAtTime(0.001, start + 0.11);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(start);
      osc.stop(start + 0.12);
    });
  }
}

export const soundEngine = new SoundEngine();
