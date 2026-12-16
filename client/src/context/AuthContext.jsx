import React, { createContext, useContext, useState, useEffect } from 'react';
import { supabase, isSupabaseConfigured } from '../services/supabase';
import { api } from '../services/api';

const AuthContext = createContext();

// Synchronous hydration from localStorage on page load (prevents logout flicker on refresh)
function getInitialUser() {
  try {
    const saved = localStorage.getItem('clearpath_active_user') || localStorage.getItem('sahichayan_active_user');
    return saved ? JSON.parse(saved) : null;
  } catch {
    return null;
  }
}

function getInitialProfile() {
  try {
    const saved = localStorage.getItem('clearpath_active_profile') || localStorage.getItem('sahichayan_active_profile');
    return saved ? JSON.parse(saved) : null;
  } catch {
    return null;
  }
}

export function AuthProvider({ children }) {
  const [user, setUser] = useState(getInitialUser);
  const [profile, setProfile] = useState(getInitialProfile);
  const [loading, setLoading] = useState(false);

  // Centralized session persistence helper
  const persistSession = (userData, profileData = null, token = null) => {
    if (!userData) {
      localStorage.removeItem('clearpath_active_user');
      localStorage.removeItem('clearpath_active_profile');
      localStorage.removeItem('clearpath_auth_token');
      localStorage.removeItem('sahichayan_active_user');
      localStorage.removeItem('sahichayan_active_profile');
      localStorage.removeItem('sahichayan_auth_token');
      setUser(null);
      setProfile(null);
      return;
    }

    const rawProfile = profileData || userData;
    const { password: _omitted, ...safeProfile } = rawProfile || {};
    setUser(userData);
    setProfile(safeProfile);

    try {
      localStorage.setItem('clearpath_active_user', JSON.stringify(userData));
      localStorage.setItem('clearpath_active_profile', JSON.stringify(safeProfile));
      if (token) {
        localStorage.setItem('clearpath_auth_token', token);
      }
    } catch (err) {
      console.warn('Could not write auth to localStorage:', err);
    }
  };

  useEffect(() => {
    // Hydrate profile from Supabase or backend API on mount/refresh without clobbering saved local edits
    if (isSupabaseConfigured && supabase) {
      supabase.auth.getSession().then(({ data: { session } }) => {
        if (session?.user) {
          const u = session.user;
          const token = session.access_token;
          fetchProfile(u.id, u).then((p) => {
            const localExisting = getInitialProfile();
            const merged = p || (localExisting?.id === u.id ? localExisting : null) || u;
            persistSession(u, merged, token);
          });
        }
      });

      const { data: { subscription } } = supabase.auth.onAuthStateChange((event, session) => {
        if (event === 'SIGNED_OUT') {
          persistSession(null);
        } else if (session?.user) {
          fetchProfile(session.user.id, session.user).then((p) => {
            const localExisting = getInitialProfile();
            const merged = p || (localExisting?.id === session.user.id ? localExisting : null) || session.user;
            persistSession(session.user, merged, session.access_token);
          });
        }
      });

      return () => subscription.unsubscribe();
    } else if (user?.id) {
      fetchProfile(user.id);
    }
  }, []);

  const fetchProfile = async (userId, authUser = null) => {
    if (!userId) return null;
    const localExisting = getInitialProfile();
    const sameUserLocal = localExisting?.id === userId ? localExisting : null;
    const meta = authUser?.user_metadata || {};
    let remoteProfile = null;

    try {
      if (supabase) {
        const { data } = await supabase.from('profiles').select('*').eq('id', userId).maybeSingle();
        if (data) remoteProfile = data;
      }
    } catch (err) {
      console.warn('Profile fetch notice:', err.message);
    }

    if (!remoteProfile) {
      try {
        const res = await api.getProfile(userId);
        if (res?.success && res?.data) {
          remoteProfile = res.data;
        }
      } catch (err) {
        console.warn('Backend profile fetch notice:', err.message);
      }
    }

    if (remoteProfile || Object.keys(meta).length > 0) {
      const { password: _omitted, ...safeRemote } = remoteProfile || {};
      const cleanRemote = Object.fromEntries(
        Object.entries(safeRemote).filter(([, v]) => v !== null && v !== undefined && v !== '')
      );
      const cleanMeta = Object.fromEntries(
        Object.entries({
          full_name: meta.full_name,
          stream: meta.stream,
          education_level: meta.education_level,
          bio: meta.bio,
          target_year: meta.target_year,
          college: meta.college,
          location: meta.location,
          avatar_url: meta.avatar_url,
        }).filter(([, v]) => v !== null && v !== undefined && v !== '')
      );
      const merged = {
        ...(sameUserLocal || {}),
        ...cleanMeta,
        ...cleanRemote,
        // Prefer user_metadata avatar_url/bio/location/target_year/college when profiles lacks them or holds stale default
        ...(cleanMeta.college && !cleanRemote.college ? { college: cleanMeta.college } : {}),
        ...(cleanMeta.location && !cleanRemote.location ? { location: cleanMeta.location } : {}),
        ...(cleanMeta.avatar_url && (!cleanRemote.avatar_url || String(cleanRemote.avatar_url).includes('api.dicebear.com'))
          ? { avatar_url: cleanMeta.avatar_url }
          : {}),
      };
      setProfile(merged);
      try {
        localStorage.setItem('clearpath_active_profile', JSON.stringify(merged));
      } catch {}
      return merged;
    }

    return sameUserLocal;
  };

  // Sign in with email/password
  const signIn = async (email, password) => {
    try {
      const result = await api.backendLogin(email, password);
      if (result?.user) {
        if (result.session?.access_token && result.session?.refresh_token && supabase) {
          try {
            await supabase.auth.setSession({
              access_token: result.session.access_token,
              refresh_token: result.session.refresh_token,
            });
          } catch (e) {}
        }
        persistSession(result.user, result.profile || result.user, result.session?.access_token);
        return result;
      }
    } catch (backendErr) {
      if (isSupabaseConfigured && supabase) {
        const { data, error } = await supabase.auth.signInWithPassword({ email, password });
        if (error) throw error;
        if (data?.user) {
          const p = await fetchProfile(data.user.id);
          persistSession(data.user, p || data.user, data.session?.access_token);
        }
        return data;
      }
      throw new Error(backendErr.message || 'Login failed.');
    }
  };

  // Sign up with Brevo OTP verification & profile creation
  const signUp = async (email, password, fullName, extra = {}) => {
    try {
      const result = await api.backendRegister(email, password, fullName, extra);
      if (result?.user) {
        if (result.session?.access_token && result.session?.refresh_token && supabase) {
          try {
            await supabase.auth.setSession({
              access_token: result.session.access_token,
              refresh_token: result.session.refresh_token,
            });
          } catch (e) {}
        }
        const newProfile = result.profile || {
          id: result.user.id,
          email: result.user.email,
          full_name: fullName,
          stream: extra.stream || 'Computer Science & Technology',
          education_level: extra.educationLevel || 'Undergraduate',
          college: extra.college || '',
          target_year: extra.targetYear || '2027',
          bio: extra.bio || '',
        };
        persistSession(result.user, newProfile, result.session?.access_token);
        return result;
      }
    } catch (backendErr) {
      if (isSupabaseConfigured && supabase) {
        const { data, error } = await supabase.auth.signUp({
          email,
          password,
          options: {
            data: { full_name: fullName }
          }
        });
        if (error) throw error;
        if (data?.user) {
          try {
            await supabase.from('profiles').upsert({
              id: data.user.id,
              email: data.user.email,
              full_name: fullName,
              stream: extra.stream || 'Computer Science & Technology',
              education_level: extra.educationLevel || 'Undergraduate',
              college: extra.college || '',
              target_year: extra.targetYear || '2027',
              bio: extra.bio || '',
            });
          } catch (e) {}

          const newProfile = {
            id: data.user.id,
            email: data.user.email,
            full_name: fullName,
            stream: extra.stream || 'Computer Science & Technology',
            education_level: extra.educationLevel || 'Undergraduate',
            college: extra.college || '',
            target_year: extra.targetYear || '2027',
            bio: extra.bio || '',
          };
          persistSession(data.user, newProfile, data.session?.access_token);
        }
        return data;
      }
      throw new Error(backendErr.message || 'Registration failed.');
    }
  };

  // Dispatch 6-digit Brevo OTP to user's email
  const sendOtp = async (email, fullName = '', purpose = 'registration') => {
    return await api.sendOtp(email, fullName, purpose);
  };

  // Verify Brevo OTP
  const verifyOtp = async (email, otp, purpose = 'registration') => {
    return await api.verifyOtp(email, otp, purpose);
  };

  // Reset password with verified Brevo OTP (supports both positional args and object payload)
  const resetPassword = async (emailOrPayload, otp, newPassword) => {
    if (emailOrPayload && typeof emailOrPayload === 'object') {
      return await api.resetPassword(
        emailOrPayload.email,
        emailOrPayload.otp,
        emailOrPayload.newPassword
      );
    }
    return await api.resetPassword(emailOrPayload, otp, newPassword);
  };

  // Update user profile (Bio, Pursuing Degree, College, Target Year, Location, Avatar)
  const updateProfile = async (updates) => {
    if (!user?.id) throw new Error('You must be logged in to update your profile.');

    const updatedProfile = {
      ...profile,
      ...updates,
      id: user.id,
      userId: user.id,
      email: user.email,
    };
    delete updatedProfile.password;

    // Update local state immediately
    setProfile(updatedProfile);
    try {
      localStorage.setItem('clearpath_active_profile', JSON.stringify(updatedProfile));
    } catch {}

    // 1. Persist directly to Supabase Auth user_metadata & public.profiles (works even if Render backend is stale)
    if (isSupabaseConfigured && supabase) {
      try {
        await supabase.auth.updateUser({
          data: {
            full_name: updatedProfile.full_name,
            stream: updatedProfile.stream,
            education_level: updatedProfile.education_level,
            bio: updatedProfile.bio,
            target_year: updatedProfile.target_year,
            college: updatedProfile.college,
            location: updatedProfile.location,
            avatar_url: updatedProfile.avatar_url,
          },
        });
      } catch (metaErr) {
        console.warn('Auth metadata update notice:', metaErr.message);
      }

      try {
        const directPayload = {
          id: user.id,
          email: user.email,
          full_name: updatedProfile.full_name,
          stream: updatedProfile.stream,
          education_level: updatedProfile.education_level,
          bio: updatedProfile.bio,
          target_year: updatedProfile.target_year,
          college: updatedProfile.college,
          location: updatedProfile.location,
          avatar_url: updatedProfile.avatar_url,
          updated_at: new Date().toISOString(),
        };
        for (let attempt = 0; attempt < 5; attempt++) {
          const { error: upsertErr } = await supabase
            .from('profiles')
            .upsert(directPayload, { onConflict: 'id' });
          if (!upsertErr) break;
          const msg = String(upsertErr.message || '');
          const match =
            msg.match(/Could not find the '([^']+)' column/i) ||
            msg.match(/column "([^"]+)" of relation "profiles" does not exist/i) ||
            msg.match(/column '([^']+)'/i);
          if (match && match[1] && Object.prototype.hasOwnProperty.call(directPayload, match[1])) {
            delete directPayload[match[1]];
            continue;
          }
          break;
        }
      } catch (directErr) {
        console.warn('Direct Supabase profile sync notice:', directErr.message);
      }
    }

    // 2. Also sync via backend API
    try {
      const syncRes = await api.syncProfile({
        userId: user.id,
        email: user.email,
        fullName: updates.full_name !== undefined ? updates.full_name : profile?.full_name,
        stream: updates.stream !== undefined ? updates.stream : profile?.stream,
        educationLevel: updates.education_level !== undefined ? updates.education_level : profile?.education_level,
        bio: updates.bio !== undefined ? updates.bio : profile?.bio,
        targetYear: updates.target_year !== undefined ? updates.target_year : profile?.target_year,
        college: updates.college !== undefined ? updates.college : profile?.college,
        location: updates.location !== undefined ? updates.location : profile?.location,
        phone: updates.phone !== undefined ? updates.phone : profile?.phone,
        avatarUrl: updates.avatar_url !== undefined ? updates.avatar_url : profile?.avatar_url,
      });

      if (syncRes?.success && syncRes?.data) {
        const cleanServerData = Object.fromEntries(
          Object.entries(syncRes.data).filter(([k, v]) => k !== 'password' && v !== null && v !== undefined)
        );
        const merged = { ...cleanServerData, ...updatedProfile };
        setProfile(merged);
        try {
          localStorage.setItem('clearpath_active_profile', JSON.stringify(merged));
        } catch {}
        return merged;
      }
    } catch (err) {
      console.warn('Profile sync warning:', err.message);
    }

    return updatedProfile;
  };

  const signOut = async () => {
    if (supabase && isSupabaseConfigured) {
      try {
        await supabase.auth.signOut();
      } catch (e) {}
    }
    persistSession(null);
    try {
      localStorage.removeItem('clearpath_saved_careers');
      localStorage.removeItem('clearpath_results');
      localStorage.removeItem('clearpath_scores');
      localStorage.removeItem('sahichayan_saved_careers');
      localStorage.removeItem('sahichayan_results');
      localStorage.removeItem('sahichayan_scores');
    } catch (e) {}
  };

  return (
    <AuthContext.Provider
      value={{
        user,
        profile,
        loading,
        signIn,
        signUp,
        signOut,
        sendOtp,
        verifyOtp,
        resetPassword,
        updateProfile,
        isSupabaseConfigured
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export const useAuth = () => useContext(AuthContext);
