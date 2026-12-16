/**
 * User Profile & Bookmark Service
 */

const supabase = require('../config/supabase');
const { isValidUUID } = require('../utils/validators');
const { sanitizeProfile } = require('../utils/passwordHash');

class UserService {
  /**
   * Upsert or update a user profile
   */
  async syncProfile({ userId, email, fullName, stream, educationLevel, bio, targetYear, avatarUrl, college, location, phone, username }) {
    if (!userId) {
      throw new Error('userId is required to sync profile.');
    }

    if (!supabase || !isValidUUID(userId)) {
      return {
        id: userId,
        email,
        full_name: fullName,
        stream,
        education_level: educationLevel,
        bio,
        target_year: targetYear,
        avatar_url: avatarUrl,
        college,
        location,
        phone,
        username,
        isLocal: true,
      };
    }

    const payload = {
      id: userId,
      email,
      updated_at: new Date().toISOString(),
    };

    if (fullName !== undefined) payload.full_name = fullName;
    if (stream !== undefined) payload.stream = stream;
    if (educationLevel !== undefined) payload.education_level = educationLevel;
    if (bio !== undefined) payload.bio = bio;
    if (targetYear !== undefined) payload.target_year = targetYear;
    if (avatarUrl !== undefined) payload.avatar_url = avatarUrl;
    if (college !== undefined) payload.college = college;
    if (location !== undefined) payload.location = location;
    if (phone !== undefined) payload.phone = phone;
    if (username !== undefined) payload.username = username;

    // Retry automatically if Supabase schema lacks any optional column (e.g. college, username)
    let attemptPayload = { ...payload };
    for (let attempt = 0; attempt < 6; attempt++) {
      const { data, error } = await supabase
        .from('profiles')
        .upsert(attemptPayload, { onConflict: 'id' })
        .select()
        .single();

      if (!error) {
        return {
          ...sanitizeProfile(data),
          ...(college !== undefined && data?.college === undefined ? { college } : {}),
          ...(location !== undefined && data?.location === undefined ? { location } : {}),
        };
      }

      const msg = String(error.message || '');
      const match =
        msg.match(/Could not find the '([^']+)' column/i) ||
        msg.match(/column "([^"]+)" of relation "profiles" does not exist/i) ||
        msg.match(/column '([^']+)'/i);

      if (match && match[1] && Object.prototype.hasOwnProperty.call(attemptPayload, match[1])) {
        delete attemptPayload[match[1]];
        continue;
      }

      throw error;
    }

    throw new Error('Failed to sync profile after schema fallback.');
  }

  /**
   * Get user profile by userId
   */
  async getProfile(userId) {
    if (!userId) return null;

    if (!supabase || !isValidUUID(userId)) {
      return null;
    }

    const { data, error } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', userId)
      .maybeSingle();

    if (error) throw error;
    return sanitizeProfile(data);
  }

  /**
   * Toggle save/bookmark career
   */
  async toggleSaveCareer({ userId, careerId, careerName, category, matchScore = 0, notes = '' }) {
    if (!userId || !careerId) {
      throw new Error('userId and careerId are required.');
    }

    if (!supabase || !isValidUUID(userId)) {
      return { action: 'local_saved', careerId };
    }

    // Check if already bookmarked
    const { data: existing } = await supabase
      .from('saved_careers')
      .select('id')
      .eq('user_id', userId)
      .eq('career_id', careerId)
      .maybeSingle();

    if (existing) {
      await supabase.from('saved_careers').delete().eq('id', existing.id);
      return { action: 'removed', careerId };
    }

    const { data, error } = await supabase.from('saved_careers').insert({
      user_id: userId,
      career_id: careerId,
      career_name: careerName || careerId,
      category: category || 'General',
      match_score: matchScore,
      notes,
    }).select().single();

    if (error) throw error;
    return { action: 'saved', careerId, bookmark: data };
  }

  /**
   * Get all bookmarks for a user
   */
  async getSavedCareers(userId) {
    if (!userId || !supabase || !isValidUUID(userId)) {
      return [];
    }

    const { data, error } = await supabase
      .from('saved_careers')
      .select('*')
      .eq('user_id', userId)
      .order('saved_at', { ascending: false });

    if (error) throw error;
    return data || [];
  }
}

module.exports = new UserService();

