import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/career.dart';
import '../services/youtube_helper.dart';
import '../state/app_state.dart';
import 'chroma_pill_tab.dart';
import 'in_app_youtube_player.dart';
import 'link_launcher.dart';

/// Unified 3-tier in-app Learning Resource Center (matching FieldResourcesHub.jsx 1:1):
/// 1. Resilient In-App Video Player + Direct YouTube URL + Quick Video Topic Searches
/// 2. Top Course Platforms (with Coursera/Kaggle/GeeksforGeeks/NPTEL smart fallbacks)
/// 3. Official Guides & Encyclopedic Knowledge (with Wikipedia/roadmap.sh fallbacks)
class InAppVideoSheet extends StatefulWidget {
  const InAppVideoSheet({
    super.key,
    required this.title,
    this.embedId,
    this.url,
    this.searchQuery,
    this.career,
    this.initialTab = 'youtube',
  });

  final String title;
  final String? embedId;
  final String? url;
  final String? searchQuery;
  final Career? career;
  final String initialTab; // 'youtube' | 'courses' | 'knowledge'

  static Future<void> show(
    BuildContext context, {
    required String title,
    String? embedId,
    String? url,
    String? searchQuery,
    Career? career,
    String initialTab = 'youtube',
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => InAppVideoSheet(
        title: title,
        embedId: embedId,
        url: url,
        searchQuery: searchQuery,
        career: career,
        initialTab: initialTab,
      ),
    );
  }

  @override
  State<InAppVideoSheet> createState() => _InAppVideoSheetState();
}

class _InAppVideoSheetState extends State<InAppVideoSheet> {
  late ResolvedVideo _currentVideo;
  late String _activeTab;
  late List<CareerVideo> _verifiedVideos;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _verifiedVideos = _buildVerifiedVideos();
    _currentVideo = YoutubeHelper.resolvePrimaryVideo(
      career: widget.career,
      explicitEmbedId: widget.embedId,
      explicitUrl: widget.url,
      fallbackTitle: widget.title,
    );
  }

  List<CareerVideo> _buildVerifiedVideos() {
    final seen = <String>{};
    final list = <CareerVideo>[];
    final primary = YoutubeHelper.resolvePrimaryVideo(
      career: widget.career,
      explicitEmbedId: widget.embedId,
      explicitUrl: widget.url,
      fallbackTitle: widget.title,
    );
    seen.add(primary.embedId);
    list.add(
      CareerVideo(
        title: primary.title,
        embedId: primary.embedId,
        url: primary.watchUrl,
        channel: primary.channel,
        query: primary.query,
      ),
    );
    for (final item in widget.career?.featuredVideos ?? const <CareerVideo>[]) {
      final id =
          YoutubeHelper.extractYoutubeId(item.embedId) ??
          YoutubeHelper.extractYoutubeId(item.url);
      if (id != null && seen.add(id)) {
        list.add(
          CareerVideo(
            title: item.title,
            embedId: id,
            url: YoutubeHelper.getYoutubeWatchUrl(id, fallbackUrl: item.url),
            channel: item.channel,
            query: item.query,
          ),
        );
      }
    }
    return list;
  }

  List<CareerCourse> _resolvedCourses() {
    final existing = widget.career?.courses ?? const <CareerCourse>[];
    if (existing.isNotEmpty) return existing;
    final cleanTitle = Uri.encodeComponent(widget.title);
    return [
      CareerCourse(
        name: '${widget.title} Professional Certificate',
        platform: 'Coursera',
        url: 'https://www.coursera.org/search?query=$cleanTitle',
        provider: 'Top Universities',
        freeOption: true,
      ),
      CareerCourse(
        name: 'Practical Hands-on Projects & Micro-Courses',
        platform: 'freeCodeCamp / Kaggle',
        url: 'https://www.freecodecamp.org/',
        provider: 'Community Learning',
        freeOption: true,
      ),
      CareerCourse(
        name: 'Comprehensive Subject Guides & Practice',
        platform: 'GeeksforGeeks',
        url: 'https://www.geeksforgeeks.org/',
        provider: 'GeeksforGeeks',
        freeOption: true,
      ),
      CareerCourse(
        name: 'Academic Video Lectures',
        platform: 'NPTEL / Swayam (Govt of India)',
        url: 'https://swayam.gov.in/',
        provider: 'IITs & IISc',
        freeOption: true,
      ),
    ];
  }

  List<CareerKnowledge> _resolvedKnowledge() {
    final existing = widget.career?.knowledge ?? const <CareerKnowledge>[];
    if (existing.isNotEmpty) return existing;
    final cleanTitle = Uri.encodeComponent(widget.title);
    return [
      CareerKnowledge(
        title: 'Wikipedia: ${widget.title}',
        url: 'https://en.wikipedia.org/wiki/Special:Search?search=$cleanTitle',
        type: 'Encyclopedia',
        desc:
            'Detailed encyclopedic overview of history, theories, and industry standards.',
      ),
      CareerKnowledge(
        title: 'Interactive Developer & Career Roadmap',
        url: 'https://roadmap.sh',
        type: 'Visual Guide',
        desc:
            'Step-by-step role guides, prerequisites, and modern competency benchmarks.',
      ),
      CareerKnowledge(
        title: 'Investopedia / Regulatory Insights',
        url: 'https://www.investopedia.com',
        type: 'Industry Standards',
        desc:
            'Industry terminology, market compensation benchmarks, and career progression rules.',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final mediaH = MediaQuery.of(context).size.height;
    final career = widget.career;
    final subjectTitle = career?.name ?? widget.title;
    final searchQuery = widget.searchQuery ??
        (career?.youtubeSearchQuery.isNotEmpty == true
            ? career!.youtubeSearchQuery
            : _currentVideo.query);
    final courses = _resolvedCourses();
    final knowledge = _resolvedKnowledge();

    return Container(
      height: mediaH * 0.90,
      decoration: const BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 4.5,
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            decoration: BoxDecoration(
              color: AppTheme.borderSubtle,
              borderRadius: BorderRadius.circular(999),
            ),
          ),

          // Header + Top-Right Search on YouTube + Close
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 12, 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.inkPrimary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.video_library_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        career != null
                            ? 'LEARNING RESOURCE CENTER • ${career.category.toUpperCase()}'
                            : 'LEARNING RESOURCE CENTER',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                      Text(
                        _currentVideo.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => LinkLauncher.openUrl(
                    context,
                    YoutubeHelper.getYoutubeSearchUrl(searchQuery),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.roseSoft,
                    foregroundColor: AppTheme.rose,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.search_rounded, size: 15),
                  label: const Text(
                    'Search YT',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),

          // 3 Resource Hub Tabs (Video, Courses, Knowledge)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  ChromaPillTab(
                    label: '1. In-App Video Player',
                    icon: Icons.play_circle_outline_rounded,
                    selected: _activeTab == 'youtube',
                    onTap: () => setState(() => _activeTab = 'youtube'),
                  ),
                  const SizedBox(width: 8),
                  ChromaPillTab(
                    label: '2. Course Platforms',
                    icon: Icons.school_outlined,
                    badgeText: '${courses.length}',
                    selected: _activeTab == 'courses',
                    onTap: () => setState(() => _activeTab = 'courses'),
                  ),
                  const SizedBox(width: 8),
                  ChromaPillTab(
                    label: '3. Guides & Knowledge',
                    icon: Icons.public_rounded,
                    badgeText: '${knowledge.length}',
                    selected: _activeTab == 'knowledge',
                    onTap: () => setState(() => _activeTab = 'knowledge'),
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: _activeTab == 'youtube'
                ? _buildVideoTab(subjectTitle)
                : _activeTab == 'courses'
                    ? _buildCoursesTab(courses)
                    : _buildKnowledgeTab(knowledge),
          ),

          // Bottom Footer Bar with Ask Career Advisor CTA
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(
              color: AppTheme.bgSurface,
              border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ClearPath Resource Directory',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      state.openAdvisorWithCareer(career?.id);
                    },
                    icon: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: AppTheme.brandBlue,
                    ),
                    label: const Text(
                      'Need guidance? Ask Career Advisor',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brandBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoTab(String subjectTitle) {
    final quickSearches = [
      (label: 'Complete Roadmap', q: '$subjectTitle roadmap 2026 complete guide'),
      (
        label: 'Beginner Crash Course',
        q: '$subjectTitle full tutorial for beginners'
      ),
      (
        label: 'Projects & Portfolio',
        q: '$subjectTitle real world portfolio projects'
      ),
      (
        label: 'Salary & Day in Life',
        q: '$subjectTitle day in the life salary review'
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        InAppYoutubePlayer(
          videoId: _currentVideo.embedId,
          title: _currentVideo.title,
        ),
        const SizedBox(height: 12),

        // Exact Direct YouTube Link Box
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.bgMuted,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.roseSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'DIRECT YOUTUBE LINK',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.rose,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Channel: ${_currentVideo.channel}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SelectableText(
                _currentVideo.watchUrl,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: AppTheme.brandBlue,
                  decoration: TextDecoration.underline,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => LinkLauncher.copyText(
                      context,
                      _currentVideo.watchUrl,
                      label: 'YouTube link copied!',
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 15),
                    label: const Text('Copy Link'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.inkPrimary,
                      side: const BorderSide(color: AppTheme.borderSubtle),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          LinkLauncher.openUrl(context, _currentVideo.watchUrl),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Open on YouTube'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.rose,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        if (_verifiedVideos.length > 1) ...[
          const SizedBox(height: 16),
          const Text(
            'SWITCH VERIFIED VIDEO TUTORIAL',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AppTheme.inkMuted,
            ),
          ),
          const SizedBox(height: 8),
          for (final vid in _verifiedVideos)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: (YoutubeHelper.extractYoutubeId(vid.embedId) ??
                            YoutubeHelper.extractYoutubeId(vid.url)) ==
                        _currentVideo.embedId
                    ? AppTheme.roseSoft
                    : AppTheme.bgMuted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: (YoutubeHelper.extractYoutubeId(vid.embedId) ??
                                YoutubeHelper.extractYoutubeId(vid.url)) ==
                            _currentVideo.embedId
                        ? AppTheme.rose.withValues(alpha: 0.35)
                        : AppTheme.borderSubtle,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () {
                    setState(() {
                      _currentVideo = YoutubeHelper.resolvePrimaryVideo(
                        career: widget.career,
                        explicitEmbedId: vid.embedId,
                        explicitUrl: vid.url,
                        fallbackTitle: vid.title,
                      );
                    });
                  },
                  leading: const Icon(
                    Icons.play_circle_filled_rounded,
                    color: AppTheme.rose,
                  ),
                  title: Text(
                    vid.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    vid.channel,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                ),
              ),
            ),
        ],

        const SizedBox(height: 14),
        const Text(
          'EXPLORE MORE ON YOUTUBE',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: AppTheme.inkMuted,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: quickSearches.map((item) {
            return ActionChip(
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppTheme.borderSubtle),
              avatar: const Icon(
                Icons.open_in_new_rounded,
                size: 14,
                color: AppTheme.rose,
              ),
              label: Text(
                item.label,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
              onPressed: () => LinkLauncher.openUrl(
                context,
                YoutubeHelper.getYoutubeSearchUrl(item.q),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCoursesTab(List<CareerCourse> courses) {
    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        Container(
          padding: const EdgeInsets.all(13),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppTheme.brandBlueSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.brandBlue.withValues(alpha: 0.25),
            ),
          ),
          child: const Row(
            children: [
              Expanded(
                child: Text(
                  'Curated Multi-Platform Course Catalog from top universities & platforms.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.inkPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final course in courses) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.bgMuted,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.brandBlueSoft,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        course.platform,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.brandBlue,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (course.freeOption)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.emeraldSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Free Option',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.emerald,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  course.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.inkPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Provider: ${course.provider}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.inkSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () => LinkLauncher.openUrl(context, course.url),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.brandBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: const Text('Start Course'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildKnowledgeTab(List<CareerKnowledge> items) {
    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        Container(
          padding: const EdgeInsets.all(13),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppTheme.emeraldSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.emerald.withValues(alpha: 0.25)),
          ),
          child: const Text(
            'Encyclopedic & Regulatory Reference: Read official overviews and licensing standards.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.inkPrimary,
            ),
          ),
        ),
        for (final item in items)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.bgMuted,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.emeraldSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.type.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.emerald,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.inkPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.desc,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.inkSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: () => LinkLauncher.openUrl(context, item.url),
                    icon: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: const Text('Read Documentation'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
