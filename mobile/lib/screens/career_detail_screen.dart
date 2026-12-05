import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/career.dart';
import '../services/youtube_helper.dart';
import '../state/app_state.dart';
import '../widgets/chroma_pill_tab.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/in_app_video_sheet.dart';
import '../widgets/in_app_youtube_player.dart';
import '../widgets/link_launcher.dart';

class CareerDetailScreen extends StatefulWidget {
  const CareerDetailScreen({super.key, required this.careerId});

  final String careerId;

  @override
  State<CareerDetailScreen> createState() => _CareerDetailScreenState();
}

class _CareerDetailScreenState extends State<CareerDetailScreen> {
  String _activeTab = 'dossier'; // 'dossier' | 'roadmap' | 'resources'
  String? _selectedEmbedId;
  final ConfettiBurstController _confetti = ConfettiBurstController();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final career = state.repository.findCareerById(widget.careerId);

    if (career == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Career Not Found')),
        body: const Center(child: Text('Career record unavailable.')),
      );
    }

    final meta = AppTheme.metaFor(career.category);
    final isSaved = state.isCareerSaved(career.id);
    final matchScore = state.matchScoreForCareer(career.id);

    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      appBar: AppBar(
        title: Text(career.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Share Dossier',
            onPressed: () => LinkLauncher.copyText(
              context,
              '${career.name} (${career.category})\n'
              'India CTC: ${career.averageSalaryInr} • Global: ${career.averageSalaryUsd}\n'
              'Degree Path: ${career.degreePath}',
              label: 'Dossier summary copied!',
            ),
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            onPressed: () async {
              final nowSaved = await state.toggleSaveCareer(career);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      nowSaved
                          ? 'Saved ${career.name} to Workspace'
                          : 'Removed from saved pathways',
                    ),
                  ),
                );
              }
            },
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isSaved ? AppTheme.brandBlue : AppTheme.inkPrimary,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
            physics: const BouncingScrollPhysics(),
            children: [
              // Editorial Hero Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4.5,
                          ),
                          decoration: BoxDecoration(
                            color: meta.tintColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(meta.icon, size: 13, color: meta.accentColor),
                              const SizedBox(width: 5),
                              Text(
                                career.category,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: meta.accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.emeraldSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Growth: ${career.shortGrowth}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.emerald,
                            ),
                          ),
                        ),
                        if (matchScore != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.brandBlueSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$matchScore% Fit',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.brandBlue,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      career.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      career.tagline,
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      career.description,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                    if (career.workStyle.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: career.workStyle
                            .map(
                              (w) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgMuted,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppTheme.borderSubtle),
                                ),
                                child: Text(
                                  w,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.inkSecondary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 14),

                    // Compensation Benchmarks Dock
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.bgMuted,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'INDIA ANNUAL CTC',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  career.averageSalaryInr,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'GLOBAL BASELINE',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  career.averageSalaryUsd,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).popUntil((r) => r.isFirst);
                              state.openAdvisorWithCareer(career.id);
                            },
                            icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                            label: const Text('Consult AI Advisor'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.inkPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () =>
                              setState(() => _activeTab = 'roadmap'),
                          icon: const Icon(Icons.checklist_rounded, size: 17),
                          label: const Text('Roadmap'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            side: const BorderSide(color: AppTheme.borderSubtle),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (career.topEmployers.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      const Text(
                        'KEY HIRING INSTITUTIONS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: career.topEmployers
                            .map(
                              (e) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgMuted,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  e,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.inkPrimary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Editorial Tab Switcher (Smooth Pastel Chromatic Borders)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    ChromaPillTab(
                      label: 'Aesop Editorial Dossier',
                      icon: Icons.article_outlined,
                      selected: _activeTab == 'dossier',
                      onTap: () => setState(() => _activeTab = 'dossier'),
                    ),
                    const SizedBox(width: 8),
                    ChromaPillTab(
                      label: '4-Phase Milestone Roadmap',
                      icon: Icons.route_rounded,
                      badgeText: '${career.roadmap.length}',
                      selected: _activeTab == 'roadmap',
                      onTap: () => setState(() => _activeTab = 'roadmap'),
                    ),
                    const SizedBox(width: 8),
                    ChromaPillTab(
                      label: 'Curated Resources & Lectures',
                      icon: Icons.play_circle_outline_rounded,
                      badgeText:
                          '${career.featuredVideos.length + career.courses.length}',
                      selected: _activeTab == 'resources',
                      onTap: () => setState(() => _activeTab = 'resources'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              if (_activeTab == 'dossier') _buildDossierTab(career),
              if (_activeTab == 'roadmap') _buildRoadmapTab(state, career),
              if (_activeTab == 'resources') _buildResourcesTab(context, career),
            ],
          ),
          Positioned.fill(child: ConfettiOverlay(controller: _confetti)),
        ],
      ),
    );
  }

  Widget _buildDossierTab(Career career) {
    final editorial = career.editorial;
    final cognitiveModels = editorial?.resolvedCognitiveModels ??
        const [
          'First-principles reasoning under uncertainty',
          'Systems-level architectural decomposition',
          'Rigorous empirical verification discipline',
          'High tolerance for iterative ambiguity',
        ];
    final culturalImpact = editorial?.culturalImpact ??
        'To practice this craft is to quietly reconfigure the nervous system of modern civilization, translating abstract human desire into resilient, enduring reality.';
    final books = (editorial != null && editorial.mastersLibrary.isNotEmpty)
        ? editorial.mastersLibrary
        : [
            MasterBook(
              title: 'Deep Work: Rules for Focused Success',
              author: 'Cal Newport',
              desc:
                  'Mastering the ability to quickly learn hard things and produce elite outcomes.',
            ),
            MasterBook(
              title: 'Thinking in Systems',
              author: 'Donella Meadows',
              desc: 'Systems-level mental models and feedback loops.',
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Chapter I: The Daily Reality
        _InfoSectionCard(
          eyebrow: 'CHAPTER I • PHENOMENOLOGY OF PRACTICE',
          title: 'The Daily Reality',
          icon: Icons.menu_book_rounded,
          child: Text(
            editorial?.dailyReality?.isNotEmpty == true
                ? editorial!.dailyReality!
                : career.description,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.55,
              color: AppTheme.inkPrimary,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Chapter II: Cognitive Architecture
        _InfoSectionCard(
          eyebrow: 'CHAPTER II • MENTAL MODELS',
          title: 'Cognitive Architecture',
          icon: Icons.psychology_alt_rounded,
          child: Column(
            children: [
              for (var i = 0; i < cognitiveModels.length; i++)
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(
                    bottom: i < cognitiveModels.length - 1 ? 8 : 0,
                  ),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppTheme.bgMuted,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppTheme.borderSubtle),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          cognitiveModels[i],
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Chapter III: Civilizational Value
        _InfoSectionCard(
          eyebrow: 'CHAPTER III • ETHICAL VECTOR',
          title: 'Civilizational Value',
          icon: Icons.balance_rounded,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F4EE),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE7DFD0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.format_quote_rounded,
                  size: 20,
                  color: AppTheme.inkMuted,
                ),
                const SizedBox(height: 4),
                Text(
                  '"$culturalImpact"',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                    color: AppTheme.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Chapter IV: The Master's Library
        _InfoSectionCard(
          eyebrow: 'CHAPTER IV • CANON & LITERATURE',
          title: "The Master's Library",
          icon: Icons.library_books_rounded,
          child: Column(
            children: [
              for (var i = 0; i < books.length; i++)
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: i < books.length - 1 ? 10 : 0),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.bgMuted,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'VOL. ${i + 1}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        books[i].title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                      if (books[i].author.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'By ${books[i].author}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                      if (books[i].desc.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          books[i].desc,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.inkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (career.degreePath.isNotEmpty)
          _InfoSectionCard(
            eyebrow: 'ACADEMIC PATHWAY',
            title: 'Degrees & Entrance Track',
            icon: Icons.school_rounded,
            child: Text(
              career.degreePath,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: AppTheme.inkPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

        if (career.skills.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoSectionCard(
            eyebrow: 'COMPETENCIES',
            title: 'Core Domain Skills',
            icon: Icons.psychology_rounded,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: career.skills
                  .map(
                    (s) => Chip(
                      backgroundColor: AppTheme.bgMuted,
                      side: const BorderSide(color: AppTheme.borderSubtle),
                      label: Text(
                        s,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRoadmapTab(AppState state, Career career) {
    final completed = state.completedTopicsForCareer(career.id);
    final totalTopics = career.roadmap.fold<int>(
      0,
      (sum, phase) => sum + phase.topics.length,
    );
    final pct =
        totalTopics > 0 ? ((completed.length / totalTopics) * 100).round() : 0;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.bgSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Academic & Technical Roadmap',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  Text(
                    '$pct% (${completed.length}/$totalTopics)',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.emerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: totalTopics > 0 ? completed.length / totalTopics : 0,
                  minHeight: 8,
                  backgroundColor: AppTheme.bgMuted,
                  valueColor: const AlwaysStoppedAnimation(AppTheme.inkPrimary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < career.roadmap.length; i++) ...[
          _RoadmapPhaseCard(
            index: i + 1,
            phase: career.roadmap[i],
            completedTopics: completed,
            onToggleTopic: (topic) async {
              final next = await state.toggleRoadmapTopic(career.id, topic);
              if (totalTopics > 0 && next.length == totalTopics) {
                _confetti.fire();
              }
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildResourcesTab(BuildContext context, Career career) {
    final currentVideo = YoutubeHelper.resolvePrimaryVideo(
      career: career,
      explicitEmbedId: _selectedEmbedId,
    );
    final quickQueries = [
      (
        label: 'Complete 2026 Curriculum',
        q: '${career.name} roadmap 2026 complete course'
      ),
      (
        label: 'Foundational Lectures',
        q: '${career.name} full tutorial for beginners'
      ),
      (
        label: 'Production Case Studies',
        q: '${career.name} real world architecture tutorial'
      ),
      (
        label: 'Senior Practitioner Review',
        q: '${career.name} day in the life senior career'
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. INLINE IN-APP YOUTUBE PLAYER & VIDEO STUDIO
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.bgSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VISUAL MASTERCLASSES',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: AppTheme.rose,
                          ),
                        ),
                        Text(
                          'In-App YouTube Studio & Lectures',
                          style: TextStyle(
                            fontSize: 15,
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
                      YoutubeHelper.getYoutubeSearchUrl(
                        career.youtubeSearchQuery.isNotEmpty
                            ? career.youtubeSearchQuery
                            : career.name,
                      ),
                    ),
                    icon: const Icon(Icons.search_rounded, size: 15),
                    label: const Text('Search YT'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InAppYoutubePlayer(
                videoId: currentVideo.embedId,
                title: currentVideo.title,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.bgMuted,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentVideo.title,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      currentVideo.watchUrl,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: AppTheme.brandBlue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => LinkLauncher.copyText(
                            context,
                            currentVideo.watchUrl,
                            label: 'Copied YouTube link',
                          ),
                          icon: const Icon(Icons.copy_rounded, size: 15),
                          label: const Text('Copy Link'),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => LinkLauncher.openUrl(
                              context,
                              currentVideo.watchUrl,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.rose,
                            ),
                            icon: const Icon(Icons.open_in_new_rounded, size: 15),
                            label: const Text('Open on YouTube'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton.outlined(
                          tooltip: 'Expand Studio Hub',
                          onPressed: () => InAppVideoSheet.show(
                            context,
                            title: currentVideo.title,
                            embedId: currentVideo.embedId,
                            url: currentVideo.watchUrl,
                            searchQuery: career.youtubeSearchQuery,
                            career: career,
                          ),
                          icon: const Icon(Icons.open_in_full_rounded, size: 17),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (career.featuredVideos.length > 1) ...[
                const SizedBox(height: 12),
                const Text(
                  'SWITCH VERIFIED TUTORIAL VIDEO',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: AppTheme.inkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: career.featuredVideos.map((vid) {
                    final id = YoutubeHelper.extractYoutubeId(vid.embedId) ??
                        YoutubeHelper.extractYoutubeId(vid.url);
                    final active = id == currentVideo.embedId;
                    return ChoiceChip(
                      label: Text(
                        vid.title,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: active,
                      onSelected: (_) {
                        if (id != null) setState(() => _selectedEmbedId = id);
                      },
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'SEARCH MORE LECTURES DIRECTLY ON YOUTUBE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  color: AppTheme.inkMuted,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: quickQueries
                    .map(
                      (q) => ActionChip(
                        label: Text(
                          q.label,
                          style: const TextStyle(fontSize: 11),
                        ),
                        avatar: const Icon(
                          Icons.open_in_new_rounded,
                          size: 13,
                          color: AppTheme.rose,
                        ),
                        onPressed: () => LinkLauncher.openUrl(
                          context,
                          YoutubeHelper.getYoutubeSearchUrl(q.q),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (career.courses.isNotEmpty)
          _InfoSectionCard(
            eyebrow: 'SYLLABI & CURRICULA',
            title: 'Verified Courseware & Portals',
            icon: Icons.school_rounded,
            child: Column(
              children: [
                for (final c in career.courses)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      c.name,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${c.platform} • ${c.provider}${c.freeOption ? ' • Free Audit' : ''}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      onPressed: () => LinkLauncher.openUrl(context, c.url),
                    ),
                  ),
              ],
            ),
          ),

        if (career.knowledge.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoSectionCard(
            eyebrow: 'GOVERNANCE & CANON',
            title: 'Official Guides & Portals',
            icon: Icons.public_rounded,
            child: Column(
              children: [
                for (final g in career.knowledge)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      g.title,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${g.type} • ${g.desc}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      onPressed: () => LinkLauncher.openUrl(context, g.url),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoSectionCard extends StatelessWidget {
  const _InfoSectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.eyebrow,
  });

  final String title;
  final String? eyebrow;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            Text(
              eyebrow!,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
                color: AppTheme.inkMuted,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Row(
            children: [
              Icon(icon, size: 17, color: AppTheme.brandBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.inkPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _RoadmapPhaseCard extends StatelessWidget {
  const _RoadmapPhaseCard({
    required this.index,
    required this.phase,
    required this.completedTopics,
    required this.onToggleTopic,
  });

  final int index;
  final CareerRoadmapPhase phase;
  final List<String> completedTopics;
  final ValueChanged<String> onToggleTopic;

  @override
  Widget build(BuildContext context) {
    final doneCount =
        phase.topics.where((t) => completedTopics.contains(t)).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: doneCount == phase.topics.length && phase.topics.isNotEmpty
                      ? AppTheme.emeraldSoft
                      : AppTheme.bgMuted,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$index',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color:
                        doneCount == phase.topics.length && phase.topics.isNotEmpty
                            ? AppTheme.emerald
                            : AppTheme.inkPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      phase.phase,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    if (phase.duration.isNotEmpty)
                      Text(
                        phase.duration,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                '$doneCount/${phase.topics.length} done',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final topic in phase.topics)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: InkWell(
                onTap: () => onToggleTopic(topic),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: completedTopics.contains(topic)
                        ? AppTheme.emeraldSoft
                        : AppTheme.bgMuted,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: completedTopics.contains(topic)
                          ? AppTheme.emerald.withValues(alpha: 0.35)
                          : AppTheme.borderSubtle,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        completedTopics.contains(topic)
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 18,
                        color: completedTopics.contains(topic)
                            ? AppTheme.emerald
                            : AppTheme.inkMuted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          topic,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.inkPrimary,
                            decoration: completedTopics.contains(topic)
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
