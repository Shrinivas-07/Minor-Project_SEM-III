/**
 * Shared YouTube URL & Embed Resolution Utilities
 * Always resolves a verified single-video ID/URL instead of expiring search-playlist iframes.
 */

export const FALLBACK_VIDEO_ID = 'i_LwzRVP7bg'; // Machine Learning for Everybody (freeCodeCamp)

/**
 * Extracts an 11-character YouTube video ID from an ID, watch URL, short link, or embed URL.
 */
export function extractYoutubeId(input) {
  if (!input || typeof input !== 'string') return null;
  const trimmed = input.trim();
  if (/^[a-zA-Z0-9_-]{11}$/.test(trimmed)) return trimmed;

  try {
    const u = new URL(trimmed);
    const vParam = u.searchParams.get('v');
    if (vParam && /^[a-zA-Z0-9_-]{11}$/.test(vParam)) return vParam;

    const segments = u.pathname.split('/').filter(Boolean);
    const last = segments[segments.length - 1];
    if (u.hostname.includes('youtu.be') && last && /^[a-zA-Z0-9_-]{11}$/.test(last)) {
      return last;
    }
    if ((segments[0] === 'embed' || segments[0] === 'shorts' || segments[0] === 'live') && last && /^[a-zA-Z0-9_-]{11}$/.test(last)) {
      return last;
    }
  } catch {
    const match = trimmed.match(/(?:v=|youtu\.be\/|embed\/|shorts\/)([a-zA-Z0-9_-]{11})/);
    if (match) return match[1];
  }
  return null;
}

export function getYoutubeWatchUrl(videoIdOrUrl, fallbackUrl = null) {
  const id = extractYoutubeId(videoIdOrUrl) || extractYoutubeId(fallbackUrl);
  if (id) return `https://www.youtube.com/watch?v=${id}`;
  return fallbackUrl || 'https://www.youtube.com';
}

export function getYoutubeEmbedUrl(videoIdOrUrl, { autoplay = false } = {}) {
  const id = extractYoutubeId(videoIdOrUrl) || FALLBACK_VIDEO_ID;
  return `https://www.youtube.com/embed/${id}?autoplay=${autoplay ? 1 : 0}&rel=0`;
}

export function getYoutubeSearchUrl(query) {
  return `https://www.youtube.com/results?search_query=${encodeURIComponent(query || 'career roadmap complete tutorial')}`;
}

/**
 * Resolves the primary verified video object for a career or explicit override.
 */
export function resolvePrimaryVideo(careerData = null, explicitEmbedId = null, explicitUrl = null, fallbackTitle = 'Career Video Guide') {
  const directId = extractYoutubeId(explicitEmbedId) || extractYoutubeId(explicitUrl);
  if (directId) {
    const matching = careerData?.featuredVideos?.find(
      (v) => extractYoutubeId(v?.embedId || v?.url) === directId
    );
    return {
      embedId: directId,
      url: getYoutubeWatchUrl(directId, explicitUrl),
      title: matching?.title || fallbackTitle,
      channel: matching?.channel || 'YouTube',
      query: matching?.query || careerData?.youtubeSearchQuery || `${fallbackTitle} complete tutorial`,
    };
  }

  const featured = Array.isArray(careerData?.featuredVideos) ? careerData.featuredVideos : [];
  for (const v of featured) {
    const vid = extractYoutubeId(v?.embedId) || extractYoutubeId(v?.url);
    if (vid) {
      return {
        embedId: vid,
        url: getYoutubeWatchUrl(vid, v.url),
        title: v.title || careerData?.name || fallbackTitle,
        channel: v.channel || 'YouTube',
        query: v.query || careerData?.youtubeSearchQuery || `${careerData?.name || fallbackTitle} complete guide`,
      };
    }
  }

  return {
    embedId: FALLBACK_VIDEO_ID,
    url: getYoutubeWatchUrl(FALLBACK_VIDEO_ID),
    title: fallbackTitle,
    channel: 'freeCodeCamp.org',
    query: careerData?.youtubeSearchQuery || `${fallbackTitle} complete tutorial`,
  };
}
