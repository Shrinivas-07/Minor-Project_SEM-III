import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/career.dart';
import '../services/youtube_helper.dart';
import '../state/app_state.dart';
import '../widgets/chroma_pill_tab.dart';
import '../widgets/clearpath_logo.dart';
import '../widgets/in_app_video_sheet.dart';
import 'auth_screen.dart';
import 'career_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _logicScore = 9;
  int _aiScore = 9;
  int _creativityScore = 7;
  int _pillarIndex = 0;

  static const List<
      ({
        String id,
        String label,
        IconData icon,
        String tag,
        String title,
        String desc,
        List<String> bullets,
      })> _pillars = [
    (
      id: 'assessment',
      label: '01 / 36-Trait Matrix',
      icon: Icons.tune_rounded,
      tag: 'COGNITIVE INTELLIGENCE',
      title: 'Beyond simplistic quizzes: a multi-variable aptitude matrix',
      desc:
          'ClearPath evaluates 36 distinct industry & cognitive vectors across Core Engineering, Govt/Defence/Law, Software & AI, Aviation, Medical, Finance, and Creative Arts — using contrastive domain gating.',
      bullets: [
        'Neutral 3/10 baseline so untouched traits never bias your Top 10',
        '10 one-click industry archetype exploration presets',
        'Industry-wise scoring engineered identically on server & device',
      ],
    ),
    (
      id: 'roadmaps',
      label: '02 / 4-Phase Roadmaps',
      icon: Icons.route_rounded,
      tag: 'EXECUTION BLUEPRINTS',
      title: 'Structured 4-phase semester plans with zero ambiguity',
      desc:
          'Every career pathway breaks your journey into sequential phases: Foundations, Core Mechanics, Applied Systems, and Industry Placement — with interactive persistent topic checkboxes.',
      bullets: [
        'In-app YouTube masterclasses with direct playable links',
        'Curated links to Coursera, MIT OCW, Harvard CS50, and NPTEL',
        'Notion-style milestone checklists with completion celebrations',
      ],
    ),
    (
      id: 'salaries',
      label: '03 / Compensation',
      icon: Icons.trending_up_rounded,
      tag: 'MARKET REALITY',
      title: 'Radical salary transparency: India LPA & Global USD benchmarks',
      desc:
          'Compare verified Indian LPA CTC packages alongside international USD baselines, hiring institutions, and growth trajectories across all 82 specializations.',
      bullets: [
        'AI & ML Engineer (India): ₹14 – ₹42 LPA',
        'Quantitative Researcher (India): ₹35 – ₹1.2 Cr PA',
        'Cloud & DevOps Architect (Global): \$110K – \$200K USD',
      ],
    ),
    (
      id: 'advisor',
      label: '04 / AI Advisor',
      icon: Icons.auto_awesome_rounded,
      tag: 'AI INTELLIGENCE',
      title: 'ClearPath AI Mentor: Real answers, zero generic boilerplate',
      desc:
          'Grounded on Indian entrance exams (JEE, NEET, UPSC, GATE, CAT, CLAT), degree pathways, and transition tactics for non-CS students.',
      bullets: [
        'Focus Career picker updates suggested questions dynamically',
        'Structured clean sections, tables, and project advice',
        'Resilient offline fallback engine even without connectivity',
      ],
    ),
  ];

  void _openCareer(BuildContext context, Career career) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CareerDetailScreen(careerId: career.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final previewMatches = state.heroPreview(
      logic: _logicScore,
      ai: _aiScore,
      creativity: _creativityScore,
    );
    final featuredCareers = state.careers.take(6).toList();
    final activePillar = _pillars[_pillarIndex];

    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      appBar: AppBar(
        titleSpacing: 16,
        title: const ClearPathLogo(badgeSize: 32, fontSize: 17),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: state.backendHealthy
                  ? AppTheme.emeraldSoft
                  : AppTheme.amberSoft,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: state.backendHealthy
                    ? AppTheme.emerald.withValues(alpha: 0.3)
                    : AppTheme.amber.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: state.backendHealthy
                        ? AppTheme.emerald
                        : AppTheme.amber,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  state.backendHealthy ? 'API Live' : 'Offline Sync',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: state.backendHealthy
                        ? AppTheme.emerald
                        : AppTheme.amber,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        physics: const BouncingScrollPhysics(),
        children: [
          // 1. EDITORIAL HERO HEADER
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.brandBlueSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.explore_rounded,
                        size: 13,
                        color: AppTheme.brandBlue,
                      ),
                      SizedBox(width: 6),
                      Text(
                        '36-TRAIT ENGINE • 82 PATHWAYS',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: AppTheme.brandBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Architecture for your academic & career trajectory.',
                  style: TextStyle(
                    fontSize: 26,
                    height: 1.12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                    color: AppTheme.inkPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Replace guesswork with verifiable career data. Run the 36-dimension psychometric engine, inspect 4-phase roadmaps, watch verified lectures, and consult the ClearPath AI Advisor.',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppTheme.inkSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => state.setTab(1),
                        icon: const Icon(Icons.bolt_rounded, size: 18),
                        label: const Text('Start Assessment'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.inkPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        if (state.careers.isEmpty) return;
                        final c = state.careers.first;
                        final vid = YoutubeHelper.resolvePrimaryVideo(career: c);
                        InAppVideoSheet.show(
                          context,
                          title: vid.title,
                          embedId: vid.embedId,
                          url: vid.watchUrl,
                          searchQuery: c.youtubeSearchQuery,
                          career: c,
                        );
                      },
                      icon: const Icon(
                        Icons.play_arrow_rounded,
                        size: 18,
                        color: AppTheme.brandBlue,
                      ),
                      label: const Text('Watch'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.inkPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        side: const BorderSide(color: AppTheme.borderSubtle),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Divider(height: 1),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    _MetricBox(value: '82+', label: 'Curated Pathways'),
                    _MetricBox(value: '36', label: 'Industry Dimensions'),
                    _MetricBox(value: '4-Phase', label: 'Semester Syllabi'),
                    _MetricBox(
                      value: '100%',
                      label: 'Open Access',
                      accent: AppTheme.brandBlue,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 2. LIVE INTERACTIVE APTITUDE SANDBOX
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
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INTERACTIVE SANDBOX',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Live Aptitude Match Engine',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.emeraldSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Real-time Computing',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.emerald,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SandboxSlider(
                  label: 'Mathematical & Algorithmic Logic',
                  value: _logicScore,
                  onChanged: (v) => setState(() => _logicScore = v),
                ),
                _SandboxSlider(
                  label: 'Technology, AI & Code Curiosity',
                  value: _aiScore,
                  onChanged: (v) => setState(() => _aiScore = v),
                ),
                _SandboxSlider(
                  label: 'Creative & Visual Design Eye',
                  value: _creativityScore,
                  onChanged: (v) => setState(() => _creativityScore = v),
                ),
                const Divider(height: 20),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TOP COMPUTED MATCHES',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: AppTheme.inkMuted,
                      ),
                    ),
                    Text(
                      'Drag sliders to recalculate',
                      style: TextStyle(fontSize: 10.5, color: AppTheme.inkMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final item in previewMatches)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => _openCareer(context, item.career),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.bgMuted,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.career.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.inkPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.career.averageSalaryInr} • ${item.career.shortGrowth}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppTheme.inkSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(color: AppTheme.borderSubtle),
                              ),
                              child: Text(
                                '${item.fitPercent}% Fit',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.brandBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => state.setTab(1),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.inkPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Complete Comprehensive 36-Trait Matrix →'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 3. SYSTEM ARCHITECTURE FOUR UNIFIED PILLARS
          const Text(
            'SYSTEM ARCHITECTURE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: AppTheme.brandBlue,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Four unified pillars of career engineering',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
              color: AppTheme.inkPrimary,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (var i = 0; i < _pillars.length; i++) ...[
                  ChromaPillTab(
                    label: _pillars[i].label,
                    icon: _pillars[i].icon,
                    selected: _pillarIndex == i,
                    onTap: () => setState(() => _pillarIndex = i),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Container(
              key: ValueKey(activePillar.id),
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activePillar.tag,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                      color: AppTheme.brandBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activePillar.title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    activePillar.desc,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.48,
                      color: AppTheme.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final b in activePillar.bullets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 15,
                            color: AppTheme.emerald,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              b,
                              style: const TextStyle(
                                fontSize: 12,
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
          ),

          const SizedBox(height: 20),

          // 4. AESOP EDITORIAL PHILOSOPHY QUOTE
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
              color: AppTheme.bgMuted,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: const Column(
              children: [
                Text(
                  'THE PHILOSOPHY OF CLEARPATH',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: AppTheme.inkMuted,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '"A career is not merely a sequence of compensation brackets; it is the deliberate application of your cognitive temperament to problems that matter."',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.inkPrimary,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'CLEARPATH ACADEMIC DIRECTORATE • OPEN GUIDANCE STANDARD',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: AppTheme.inkMuted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 5. EXPLORE CAREER SPOTLIGHTS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Featured Career Pathways',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
              TextButton(
                onPressed: () => state.setTab(2),
                child: const Text('View all 82+ →'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: featuredCareers.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final c = featuredCareers[idx];
                final meta = AppTheme.metaFor(c.category);
                final vid = YoutubeHelper.resolvePrimaryVideo(career: c);
                return SizedBox(
                  width: 240,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.bgSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(meta.icon, size: 15, color: meta.accentColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                meta.shortLabel,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: meta.accentColor,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => InAppVideoSheet.show(
                                context,
                                title: vid.title,
                                embedId: vid.embedId,
                                url: vid.watchUrl,
                                searchQuery: c.youtubeSearchQuery,
                                career: c,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: AppTheme.roseSoft,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 16,
                                  color: AppTheme.rose,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () => _openCareer(context, c),
                          child: Text(
                            c.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.inkPrimary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                c.averageSalaryInr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.inkMuted,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => _openCareer(context, c),
                              child: const Text(
                                'Roadmap →',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.brandBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 22),

          // 6. MATTE CHARCOAL FINAL CTA CARD
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppTheme.inkPrimary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.layers_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Map your academic career with absolute clarity.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Take the 36-Trait Industry Assessment in under 3 minutes to unlock your Top 10 domain-matched careers and 4-phase roadmaps.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => state.setTab(1),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.inkPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Start 36-Trait Matrix'),
                      ),
                    ),
                    if (!state.isAuthenticated) ...[
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AuthScreen(),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white30),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Create Account'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.value,
    required this.label,
    this.accent = AppTheme.inkPrimary,
  });

  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: accent,
              letterSpacing: -0.4,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _SandboxSlider extends StatelessWidget {
  const _SandboxSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.inkSecondary,
              ),
            ),
            Text(
              '$value/10',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppTheme.inkPrimary,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            activeTrackColor: AppTheme.brandBlue,
            inactiveTrackColor: AppTheme.bgMuted,
            thumbColor: AppTheme.inkPrimary,
          ),
          child: Slider(
            value: value.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }
}
