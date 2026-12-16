import { careersData } from '../data/careersData';
import { resourcesData } from '../data/resourcesData';
import { supabase } from './supabase';

const API_BASE = (
  import.meta.env.VITE_API_BASE_URL ||
  import.meta.env.VITE_API_URL ||
  (typeof window !== 'undefined' &&
   !window.location.hostname.includes('localhost') &&
   !window.location.hostname.includes('127.0.0.1')
    ? 'https://sahichayan.onrender.com'
    : '')
).replace(/\/$/, ''); // Strip trailing slash

/**
 * Helper to build JSON headers with optional Supabase Bearer token
 */
async function getHeaders() {
  const headers = { 'Content-Type': 'application/json' };
  let token = null;

  if (supabase) {
    try {
      const { data: { session } } = await supabase.auth.getSession();
      if (session?.access_token) {
        token = session.access_token;
      }
    } catch (e) {
      // Ignore
    }
  }

  if (!token) {
    try {
      token = localStorage.getItem('clearpath_auth_token') || localStorage.getItem('sahichayan_auth_token');
    } catch (e) {}
  }

  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }

  return headers;
}

export const api = {
  // Assessment
  async calculateAssessment(scores, userId = null) {
    try {
      const headers = await getHeaders();
      const res = await fetch(`${API_BASE}/api/assessment/calculate`, {
        method: 'POST',
        headers,
        body: JSON.stringify({ scores, userId }),
      });
      if (!res.ok) throw new Error('API server error');
      return await res.json();
    } catch (err) {
      // Local calculation fallback if backend is offline
      return calculateLocalAssessment(scores);
    }
  },

  // Careers
  async getCareers(category = 'All', search = '') {
    try {
      const params = new URLSearchParams();
      if (category && category !== 'All') params.append('category', category);
      if (search) params.append('search', search);

      const res = await fetch(`${API_BASE}/api/careers?${params.toString()}`);
      if (!res.ok) throw new Error('Failed to fetch careers');
      return await res.json();
    } catch (err) {
      let filtered = [...careersData];
      if (category && category !== 'All') {
        filtered = filtered.filter(c => c.category.toLowerCase() === category.toLowerCase());
      }
      if (search) {
        const q = search.toLowerCase();
        filtered = filtered.filter(c => 
          c.name.toLowerCase().includes(q) || 
          c.description.toLowerCase().includes(q) ||
          c.skills.some(s => s.toLowerCase().includes(q))
        );
      }
      return { success: true, count: filtered.length, data: filtered };
    }
  },

  async getCareerById(id) {
    try {
      const res = await fetch(`${API_BASE}/api/careers/${id}`);
      if (!res.ok) throw new Error('Career not found');
      return await res.json();
    } catch (err) {
      const found = careersData.find(c => c.id === id);
      return { success: Boolean(found), data: found };
    }
  },

  // AI Mentor Chat
  async chatWithMentor(message, careerId = null, userProfile = null, history = [], userId = null) {
    try {
      const headers = await getHeaders();
      const res = await fetch(`${API_BASE}/api/ai/chat`, {
        method: 'POST',
        headers,
        body: JSON.stringify({ message, careerId, userProfile, history, userId }),
      });
      if (!res.ok) throw new Error('Advisory service error');
      return await res.json();
    } catch (err) {
      return {
        success: true,
        data: {
          reply: `Focusing on core domain fundamentals, completing structured 4-phase milestones, and building documented portfolio projects are the strongest ways to break into this field. You can also explore verified courses and salary benchmarks in the Career Directory.`,
          careerId,
          timestamp: new Date().toISOString()
        }
      };
    }
  },

  // Resources
  async getResources(category = 'All', type = 'All', search = '') {
    try {
      const params = new URLSearchParams();
      if (category && category !== 'All') params.append('category', category);
      if (type && type !== 'All') params.append('type', type);
      if (search) params.append('search', search);

      const res = await fetch(`${API_BASE}/api/resources?${params.toString()}`);
      if (!res.ok) throw new Error('Failed to fetch resources');
      return await res.json();
    } catch (err) {
      let filtered = [...resourcesData];
      if (category && category !== 'All') {
        filtered = filtered.filter(r => r.category.toLowerCase() === category.toLowerCase());
      }
      if (type && type !== 'All') {
        filtered = filtered.filter(r => r.type.toLowerCase() === type.toLowerCase());
      }
      if (search) {
        const q = search.toLowerCase();
        filtered = filtered.filter(r => r.title.toLowerCase().includes(q) || r.description.toLowerCase().includes(q));
      }
      return { success: true, count: filtered.length, data: filtered };
    }
  },

  // Save / Bookmark Career
  async toggleSaveCareer(payload) {
    try {
      const headers = await getHeaders();
      const res = await fetch(`${API_BASE}/api/users/save-career`, {
        method: 'POST',
        headers,
        body: JSON.stringify(payload),
      });
      if (!res.ok) throw new Error('Failed to save career');
      return await res.json();
    } catch (err) {
      return { success: false, message: err.message };
    }
  },

  // Get Saved Careers for user (Cross-Device Sync)
  async getSavedCareers(userId) {
    if (!userId) return { success: true, data: [] };

    // 1. Try direct Supabase query only if client session is active for this user
    if (supabase) {
      try {
        const { data: { session } } = await supabase.auth.getSession();
        if (session?.user?.id === userId) {
          const { data, error } = await supabase
            .from('saved_careers')
            .select('*')
            .eq('user_id', userId)
            .order('saved_at', { ascending: false });

          if (!error && Array.isArray(data) && data.length > 0) {
            return { success: true, data };
          }
        }
      } catch (e) {
        // Fall back to backend API
      }
    }

    // 2. Query Render backend API (Uses service role key / verified token)
    try {
      const headers = await getHeaders();
      const res = await fetch(`${API_BASE}/api/users/saved-careers/${userId}`, { headers });
      if (!res.ok) throw new Error('Failed to fetch saved careers');
      const json = await res.json();
      return { success: true, data: json.data || [] };
    } catch (err) {
      return { success: false, data: [], message: err.message };
    }
  },

  // Get Assessment History for user (Cross-Device Sync)
  async getUserAssessments(userId) {
    if (!userId) return { success: true, data: [] };

    // 1. Try direct Supabase query only if client session is active for this user
    if (supabase) {
      try {
        const { data: { session } } = await supabase.auth.getSession();
        if (session?.user?.id === userId) {
          const { data, error } = await supabase
            .from('quiz_assessments')
            .select('*')
            .eq('user_id', userId)
            .order('completed_at', { ascending: false });

          if (!error && Array.isArray(data) && data.length > 0) {
            return { success: true, data };
          }
        }
      } catch (e) {
        // Fall back to backend API
      }
    }

    // 2. Query Render backend API
    try {
      const headers = await getHeaders();
      const res = await fetch(`${API_BASE}/api/assessment/history/${userId}`, { headers });
      if (!res.ok) throw new Error('Failed to fetch assessment history');
      const json = await res.json();
      return { success: true, data: json.data || [] };
    } catch (err) {
      return { success: false, data: [], message: err.message };
    }
  },

  // Profile Sync & Fetch
  async getProfile(userId) {
    if (!userId) return { success: false, data: null };
    try {
      const headers = await getHeaders();
      const res = await fetch(`${API_BASE}/api/users/profile/${userId}`, { headers });
      if (!res.ok) throw new Error('Failed to fetch profile');
      return await res.json();
    } catch (err) {
      return { success: false, data: null, message: err.message };
    }
  },

  async syncProfile(payload) {
    try {
      const headers = await getHeaders();
      const res = await fetch(`${API_BASE}/api/users/sync-profile`, {
        method: 'POST',
        headers,
        body: JSON.stringify(payload),
      });
      if (!res.ok) throw new Error('Failed to sync profile');
      return await res.json();
    } catch (err) {
      return { success: false, message: err.message };
    }
  },

  // Auth Proxy (Fallback if Supabase client is blocked in browser)
  async backendLogin(email, password) {
    if (!API_BASE) {
      throw new Error(
        'Backend URL is not configured in Vercel. Please add VITE_API_BASE_URL (your Render URL) in Vercel Settings > Environment Variables.'
      );
    }

    const res = await fetch(`${API_BASE}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password }),
    });

    const text = await res.text();
    let data;
    try {
      data = JSON.parse(text);
    } catch {
      throw new Error(
        `Backend server returned non-JSON response (${res.status}): ${text.slice(0, 80) || 'Not Found'}. Please ensure your backend is deployed and active on Render.`
      );
    }

    if (!res.ok) throw new Error(data.message || 'Login failed');
    return data.data;
  },

  async backendRegister(email, password, fullName, extra = {}) {
    if (!API_BASE) {
      throw new Error(
        'Backend URL is not configured in Vercel. Please add VITE_API_BASE_URL (your Render URL) in Vercel Settings > Environment Variables.'
      );
    }

    const res = await fetch(`${API_BASE}/api/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password, fullName, ...extra }),
    });

    const text = await res.text();
    let data;
    try {
      data = JSON.parse(text);
    } catch {
      throw new Error(
        `Backend server returned non-JSON response (${res.status}): ${text.slice(0, 80) || 'Not Found'}. Please ensure your backend is deployed and active on Render.`
      );
    }

    if (!res.ok) throw new Error(data.message || 'Registration failed');
    return data.data;
  },

  // Brevo OTP verification
  async sendOtp(email, fullName = '', purpose = 'registration') {
    const res = await fetch(`${API_BASE}/api/auth/send-otp`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, fullName, purpose }),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(data.message || 'Failed to dispatch verification code');
    return data;
  },

  async verifyOtp(email, otp, purpose = 'registration') {
    const res = await fetch(`${API_BASE}/api/auth/verify-otp`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, otp, purpose }),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(data.message || 'Invalid or expired verification code');
    return data;
  },

  async resetPassword(email, otp, newPassword) {
    const res = await fetch(`${API_BASE}/api/auth/reset-password`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, otp, newPassword }),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(data.message || 'Password reset failed');
    return data;
  }
};

// Intelligent Domain-Gated Contrastive Scoring Fallback (Matches Server Algorithm 1:1)
const CORE_TEMPERAMENT_KEYS = new Set(['logic', 'building', 'communication', 'leadership']);

function calculateLocalAssessment(scores) {
  const safeScores = {};
  Object.entries(scores || {}).forEach(([k, v]) => {
    const num = Number(v);
    if (!isNaN(num)) {
      safeScores[k.toLowerCase()] = Math.max(1, Math.min(10, num));
    }
  });

  const getVal = (key) => {
    const lower = key.toLowerCase();
    if (safeScores[lower] !== undefined) return safeScores[lower];
    if ((lower === 'law_judiciary' || lower === 'public_finance_govt') && safeScores['administration'] !== undefined) {
      return safeScores['administration'];
    }
    if (lower === 'neuro_psych' && safeScores['helping'] !== undefined) {
      return safeScores['helping'];
    }
    return 3; // Neutral baseline so untouched dimensions never pollute results
  };

  let peakIndustryInterest = 3;
  Object.entries(safeScores).forEach(([k, val]) => {
    if (!CORE_TEMPERAMENT_KEYS.has(k) && val > peakIndustryInterest) {
      peakIndustryInterest = val;
    }
  });

  const recommendations = careersData
    .map((career) => {
      const weights = career.weights || {};
      const entries = Object.entries(weights);

      if (entries.length === 0) {
        return { ...career, matchScore: 40 };
      }

      let earnedWeighted = 0;
      let maxWeighted = 0;
      const industryPairs = [];

      entries.forEach(([key, rawW]) => {
        const w = Number(rawW) || 1;
        const u = getVal(key);
        earnedWeighted += u * w;
        maxWeighted += 10 * w;
        if (!CORE_TEMPERAMENT_KEYS.has(key.toLowerCase())) {
          industryPairs.push({ key, w, u });
        }
      });

      const weightedBase = maxWeighted > 0 ? earnedWeighted / maxWeighted : 0.4;
      const anchors = industryPairs.length > 0 ? industryPairs : entries.map(([key, rawW]) => ({ key, w: Number(rawW) || 1, u: getVal(key) }));
      const topW = Math.max(...anchors.map((a) => a.w));
      const definingAnchors = anchors.filter((a) => a.w >= Math.max(9, topW - 1));

      let anchorWeightedSum = 0;
      let anchorWeightTotal = 0;
      let anchorTopRating = 1;

      definingAnchors.forEach((a) => {
        anchorWeightedSum += a.u * a.w;
        anchorWeightTotal += a.w;
        if (a.u > anchorTopRating) anchorTopRating = a.u;
      });

      const anchorAvg = anchorWeightTotal > 0 ? anchorWeightedSum / anchorWeightTotal : 5;
      const anchorTopNorm = Math.max(0, (anchorTopRating - 1) / 9);
      const anchorAvgNorm = Math.max(0, (anchorAvg - 1) / 9);
      const effectiveAnchor = anchorTopNorm * 0.65 + anchorAvgNorm * 0.35;

      const isMismatchedDomain =
        peakIndustryInterest >= 6 && anchorTopRating < peakIndustryInterest - 2.5 && anchorTopRating <= 5.5;
      const gateMultiplier = Math.pow(effectiveAnchor, isMismatchedDomain ? 2.5 : 1.25);

      const combined = weightedBase * 0.42 + effectiveAnchor * 0.58;
      const gatedScore = combined * (0.12 + 0.88 * gateMultiplier);
      const matchPercentage = Math.max(6, Math.min(99, Math.round(gatedScore * 100)));

      return {
        ...career,
        matchScore: matchPercentage,
        _anchorAvg: anchorAvg,
      };
    })
    .sort((a, b) => {
      if (b.matchScore !== a.matchScore) return b.matchScore - a.matchScore;
      return (b._anchorAvg || 0) - (a._anchorAvg || 0);
    });

  const strongMatches = recommendations.filter((c) => c.matchScore >= 38);
  const finalTop10 = (strongMatches.length >= 3 ? strongMatches : recommendations)
    .slice(0, 10)
    .map(({ _anchorAvg, ...cleanCareer }) => cleanCareer);

  const numericEntries = Object.entries(safeScores);
  const activeEntries = numericEntries.filter(([, v]) => v > 3);
  const poolForAvg = activeEntries.length > 0 ? activeEntries : numericEntries;

  const averageScore =
    poolForAvg.length > 0
      ? Number((poolForAvg.reduce((sum, [, val]) => sum + val, 0) / poolForAvg.length).toFixed(1))
      : 5;

  let dominantTrait = 'Balanced Explorer';
  if (numericEntries.length > 0) {
    const industryOnly = numericEntries.filter(([k]) => !CORE_TEMPERAMENT_KEYS.has(k));
    const searchPool = industryOnly.length > 0 ? industryOnly : numericEntries;
    dominantTrait = searchPool.reduce(
      (max, current) => (current[1] > max[1] ? current : max),
      searchPool[0]
    )[0];
  }

  return {
    success: true,
    data: {
      topCareers: finalTop10,
      dominantTrait,
      averageScore,
      completedAt: new Date().toISOString(),
    }
  };
}
