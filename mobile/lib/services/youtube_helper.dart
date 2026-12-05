import '../models/career.dart';

/// Resolved single-video metadata guaranteeing a direct clickable YouTube link.
class ResolvedVideo {
  const ResolvedVideo({
    required this.embedId,
    required this.watchUrl,
    required this.title,
    required this.channel,
    required this.query,
  });

  final String embedId;
  final String watchUrl;
  final String title;
  final String channel;
  final String query;
}

/// Shared YouTube URL & embed resolution helpers matching web client parity.
class YoutubeHelper {
  YoutubeHelper._();

  static const String fallbackVideoId = 'i_LwzRVP7bg';
  static final RegExp _idExact = RegExp(r'^[a-zA-Z0-9_-]{11}$');
  static final RegExp _idInline = RegExp(
    r'(?:v=|youtu\.be\/|embed\/|shorts\/|live\/)([a-zA-Z0-9_-]{11})',
  );

  /// Extracts an 11-character YouTube video ID from an ID, watch URL,
  /// youtu.be link, embed URL, or Shorts URL.
  static String? extractYoutubeId(String? input) {
    if (input == null) return null;
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    if (_idExact.hasMatch(trimmed)) return trimmed;

    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.hasAuthority) {
      final vParam = uri.queryParameters['v'];
      if (vParam != null && _idExact.hasMatch(vParam)) return vParam;

      final segments =
          uri.pathSegments.where((s) => s.isNotEmpty).toList(growable: false);
      if (segments.isNotEmpty) {
        final last = segments.last;
        if (uri.host.contains('youtu.be') && _idExact.hasMatch(last)) {
          return last;
        }
        if ((segments.first == 'embed' ||
                segments.first == 'shorts' ||
                segments.first == 'live') &&
            _idExact.hasMatch(last)) {
          return last;
        }
      }
    }

    final match = _idInline.firstMatch(trimmed);
    return match?.group(1);
  }

  static String getYoutubeWatchUrl(String? videoIdOrUrl, {String? fallbackUrl}) {
    final id = extractYoutubeId(videoIdOrUrl) ?? extractYoutubeId(fallbackUrl);
    if (id != null) return 'https://www.youtube.com/watch?v=$id';
    if (fallbackUrl != null && fallbackUrl.isNotEmpty) return fallbackUrl;
    return 'https://www.youtube.com';
  }

  static String getYoutubeEmbedUrl(
    String? videoIdOrUrl, {
    bool autoplay = false,
  }) {
    final id = extractYoutubeId(videoIdOrUrl) ?? fallbackVideoId;
    return 'https://www.youtube.com/embed/$id?autoplay=${autoplay ? 1 : 0}&rel=0&playsinline=1';
  }

  static String getYoutubeSearchUrl(String? query) {
    final q = (query == null || query.trim().isEmpty)
        ? 'career roadmap complete tutorial'
        : query.trim();
    return 'https://www.youtube.com/results?search_query=${Uri.encodeComponent(q)}';
  }

  static ResolvedVideo resolvePrimaryVideo({
    Career? career,
    String? explicitEmbedId,
    String? explicitUrl,
    String fallbackTitle = 'Career Video Guide',
  }) {
    final directId =
        extractYoutubeId(explicitEmbedId) ?? extractYoutubeId(explicitUrl);
    if (directId != null) {
      CareerVideo? matching;
      if (career != null) {
        for (final v in career.featuredVideos) {
          if ((extractYoutubeId(v.embedId) ?? extractYoutubeId(v.url)) ==
              directId) {
            matching = v;
            break;
          }
        }
      }
      return ResolvedVideo(
        embedId: directId,
        watchUrl: getYoutubeWatchUrl(directId, fallbackUrl: explicitUrl),
        title: matching?.title ?? career?.name ?? fallbackTitle,
        channel: matching?.channel ?? 'YouTube',
        query: matching?.query ??
            ((career != null && career.youtubeSearchQuery.isNotEmpty)
                ? career.youtubeSearchQuery
                : '$fallbackTitle complete tutorial'),
      );
    }

    if (career != null) {
      for (final v in career.featuredVideos) {
        final vid = extractYoutubeId(v.embedId) ?? extractYoutubeId(v.url);
        if (vid != null) {
          return ResolvedVideo(
            embedId: vid,
            watchUrl: getYoutubeWatchUrl(vid, fallbackUrl: v.url),
            title: v.title.isNotEmpty ? v.title : career.name,
            channel: v.channel.isNotEmpty ? v.channel : 'YouTube',
            query: (v.query != null && v.query!.isNotEmpty)
                ? v.query!
                : (career.youtubeSearchQuery.isNotEmpty
                    ? career.youtubeSearchQuery
                    : '${career.name} complete guide'),
          );
        }
      }
    }

    return ResolvedVideo(
      embedId: fallbackVideoId,
      watchUrl: getYoutubeWatchUrl(fallbackVideoId),
      title: career?.name ?? fallbackTitle,
      channel: 'freeCodeCamp.org',
      query: (career != null && career.youtubeSearchQuery.isNotEmpty)
          ? career.youtubeSearchQuery
          : '$fallbackTitle complete tutorial',
    );
  }
}
