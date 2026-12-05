import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/trait.dart';
import '../models/user_profile.dart';
import '../services/career_scoring_engine.dart';
import '../state/app_state.dart';
import '../widgets/chroma_pill_tab.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/roadmap_sheet.dart';
import 'career_detail_screen.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final Map<String, double> _scores = {};
  final ConfettiBurstController _confetti = ConfettiBurstController();
  int _activeSectorIndex = 0;
  bool _submitting = false;
  AssessmentResult? _localResult;
  bool _showResults = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateScope.of(context);
    if (_scores.isEmpty) {
      final saved = state.lastAssessment;
      if (saved != null && saved.scores.isNotEmpty) {
        _scores.addAll(saved.scores);
        _localResult = saved;
      } else {
        _resetToNeutral(state);
      }
    }
  }

  void _resetToNeutral(AppState state) {
    final base = state.traitsBundle?.neutralBaselineScores ?? {};
    for (final k in CareerScoringEngine.all36TraitKeys) {
      _scores[k] = base[k] ?? 3.0;
    }
    base.forEach((k, v) => _scores[k] = v);
  }

  void _applyPreset(ArchetypePreset preset, AppState state) {
    setState(() {
      _resetToNeutral(state);
      preset.scores.forEach((k, v) => _scores[k] = v);
      _showResults = false;
    });
    _confetti.fire();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Loaded preset: ${preset.name}')),
    );
  }

  Future<void> _submit() async {
    final state = AppStateScope.of(context);
    setState(() => _submitting = true);
    try {
      final result = await state.submitAssessment(_scores);
      if (mounted) {
        setState(() {
          _localResult = result;
          _showResults = true;
        });
        _confetti.fire();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final bundle = state.traitsBundle;
    final categories = bundle?.traitCategories ?? const <TraitCategory>[];
    final presets = bundle?.archetypePresets ?? const <ArchetypePreset>[];

    if (categories.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final safeSectorIdx = _activeSectorIndex.clamp(0, categories.length - 1);
    final activeSector = categories[safeSectorIdx];
    final result = _localResult ?? state.lastAssessment;

    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      appBar: AppBar(
        title: const Text('36-Trait Matrix Engine'),
        actions: [
          if (result != null)
            TextButton.icon(
              onPressed: () => setState(() => _showResults = !_showResults),
              icon: Icon(
                _showResults ? Icons.tune_rounded : Icons.leaderboard_rounded,
                size: 17,
              ),
              label: Text(_showResults ? 'Edit Matrix' : 'Top 10'),
            ),
          IconButton(
            tooltip: 'Clear all to Neutral (3/10)',
            onPressed: () {
              setState(() {
                _resetToNeutral(state);
                _showResults = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All 36 dimensions reset to neutral (3/10)'),
                ),
              );
            },
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          _showResults && result != null
              ? _buildResultsView(context, state, result)
              : _buildAssessmentForm(
                  context,
                  state,
                  categories,
                  presets,
                  activeSector,
                ),
          Positioned.fill(child: ConfettiOverlay(controller: _confetti)),
        ],
      ),
    );
  }

  Widget _buildAssessmentForm(
    BuildContext context,
    AppState state,
    List<TraitCategory> categories,
    List<ArchetypePreset> presets,
    TraitCategory activeSector,
  ) {
    final allTraits = categories.expand((c) => c.traits).toList();
    final exploredCount =
        allTraits.where((t) => (_scores[t.key] ?? 3.0) != 3.0).length;
    final peakCount =
        allTraits.where((t) => (_scores[t.key] ?? 3.0) >= 7.0).length;
    final exploredValues = allTraits
        .where((t) => (_scores[t.key] ?? 3.0) != 3.0)
        .map((t) => _scores[t.key] ?? 3.0)
        .toList();
    final avgSignal = exploredValues.isEmpty
        ? '3.0'
        : (exploredValues.reduce((a, b) => a + b) / exploredValues.length)
            .toStringAsFixed(1);
    final progressPct = allTraits.isEmpty
        ? 0.08
        : (exploredCount / allTraits.length).clamp(0.08, 1.0);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            physics: const BouncingScrollPhysics(),
            children: [
              // Telemetry Pills & Animated Progress Track (Matching Web)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _TelemetryBadge(
                    icon: Icons.local_fire_department_rounded,
                    color: AppTheme.amber,
                    bg: AppTheme.amberSoft,
                    label: '$peakCount Peak Interests',
                  ),
                  _TelemetryBadge(
                    icon: Icons.bolt_rounded,
                    color: AppTheme.brandBlue,
                    bg: AppTheme.brandBlueSoft,
                    label: 'Avg Signal: $avgSignal/10',
                  ),
                  _TelemetryBadge(
                    icon: Icons.layers_rounded,
                    color: AppTheme.inkSecondary,
                    bg: AppTheme.bgMuted,
                    label:
                        'Sector ${_activeSectorIndex + 1}/${categories.length} • ${allTraits.length} Traits',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      activeSector.fullTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ),
                  Text(
                    '$exploredCount/${allTraits.length} Rated',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.brandBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progressPct,
                  minHeight: 7,
                  backgroundColor: AppTheme.bgMuted,
                  valueColor: const AlwaysStoppedAnimation(AppTheme.brandBlue),
                ),
              ),
              const SizedBox(height: 14),

              // 1-Click Industry Exploration Presets
              Text(
                '1-CLICK INDUSTRY PRESETS (${presets.length} SECTORS)',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppTheme.inkMuted,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 84,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: presets.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final preset = presets[idx];
                    return SizedBox(
                      width: 196,
                      child: InkWell(
                        onTap: () => _applyPreset(preset, state),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.brandBlueSoft,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  preset.sector,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.brandBlue,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                preset.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.inkPrimary,
                                ),
                              ),
                              Text(
                                preset.tagline,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppTheme.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              // 9 Sector Switcher Pills with Peak Interest Count Badges
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    for (var i = 0; i < categories.length; i++) ...[
                      ChromaPillTab(
                        label: '${i + 1}. ${categories[i].name}',
                        badgeText: () {
                          final hi = categories[i]
                              .traits
                              .where((t) => (_scores[t.key] ?? 3.0) >= 7.0)
                              .length;
                          return hi > 0 ? '★$hi' : '${categories[i].traits.length}';
                        }(),
                        selected: _activeSectorIndex == i,
                        onTap: () => setState(() => _activeSectorIndex = i),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Active Sector Description Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.brandBlueSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.brandBlue.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeSector.fullTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      activeSector.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 4 Dimensions inside active sector
              for (final trait in activeSector.traits) ...[
                _TraitRatingCard(
                  trait: trait,
                  value: (_scores[trait.key] ?? 3.0).round(),
                  onChanged: (v) {
                    setState(() => _scores[trait.key] = v.toDouble());
                  },
                ),
                const SizedBox(height: 10),
              ],

              Row(
                children: [
                  if (_activeSectorIndex > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => _activeSectorIndex--),
                        icon: const Icon(Icons.arrow_back_rounded, size: 16),
                        label: const Text('Prev Sector'),
                      ),
                    ),
                  if (_activeSectorIndex > 0 &&
                      _activeSectorIndex < categories.length - 1)
                    const SizedBox(width: 10),
                  if (_activeSectorIndex < categories.length - 1)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => _activeSectorIndex++),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label: Text('Next: ${categories[_activeSectorIndex + 1].name}'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),

        // Sticky Submit Footer
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppTheme.bgSurface,
            border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.insights_rounded),
                label: Text(
                  _submitting
                      ? 'Computing Top 10...'
                      : 'Show Top 10 Career Matches',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.inkPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsView(
    BuildContext context,
    AppState state,
    AssessmentResult result,
  ) {
    final dominantLabel = CareerScoringEngine.labelForTraitKey(
      result.dominantTrait,
      state.traitsBundle,
    );
    final top10 = result.topCareers.take(10).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      physics: const BouncingScrollPhysics(),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.inkPrimary,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TOP 10 MATCHED PATHWAYS',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your Top ${top10.length} Career Recommendations',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Primary Focus: $dominantLabel',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFBAE6FD),
                ),
              ),
              const SizedBox(height: 10),
              _DarkStatChip(
                label: 'Active Matrix Mean',
                value: '${result.averageScore}/10',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < top10.length; i++) ...[
          _MatchedCareerResultCard(
            rank: i + 1,
            match: top10[i],
            isSaved: state.isCareerSaved(top10[i].id),
            onToggleSave: () => state.toggleSaveById(
              top10[i].id,
              overrideScore: top10[i].matchScore,
            ),
            onOpenDetail: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CareerDetailScreen(careerId: top10[i].id),
                ),
              );
            },
            onOpenRoadmap: () {
              final c = state.repository.findCareerById(top10[i].id);
              if (c == null) return;
              RoadmapSheet.show(
                context,
                career: c,
                matchScore: top10[i].matchScore,
                onOpenFullGuide: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CareerDetailScreen(careerId: c.id),
                    ),
                  );
                },
              );
            },
            onAskAi: () => state.openAdvisorWithCareer(top10[i].id),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _TelemetryBadge extends StatelessWidget {
  const _TelemetryBadge({
    required this.icon,
    required this.color,
    required this.bg,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TraitRatingCard extends StatelessWidget {
  const _TraitRatingCard({
    required this.trait,
    required this.value,
    required this.onChanged,
  });

  final PsychometricTrait trait;
  final int value;
  final ValueChanged<int> onChanged;

  ({String label, Color color, Color bg}) _tierInfo() {
    if (value <= 2) {
      return (
        label: 'Low Interest',
        color: AppTheme.inkMuted,
        bg: AppTheme.bgMuted
      );
    }
    if (value == 3) {
      return (
        label: 'Neutral Baseline',
        color: AppTheme.inkMuted,
        bg: AppTheme.bgCanvas
      );
    }
    if (value <= 5) {
      return (label: 'Curious', color: AppTheme.amber, bg: AppTheme.amberSoft);
    }
    if (value <= 7) {
      return (
        label: 'Strong Interest',
        color: AppTheme.emerald,
        bg: AppTheme.emeraldSoft
      );
    }
    return (
      label: 'Core Passion',
      color: AppTheme.brandBlue,
      bg: AppTheme.brandBlueSoft
    );
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = value >= 7;
    final tier = _tierInfo();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlighted
              ? AppTheme.brandBlue.withValues(alpha: 0.45)
              : AppTheme.borderSubtle,
        ),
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
                  color: highlighted
                      ? AppTheme.brandBlue
                      : (value == 3 ? AppTheme.bgMuted : AppTheme.inkPrimary),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$value',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: value == 3 ? AppTheme.inkSecondary : Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  trait.label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.inkPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: tier.bg,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  tier.label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: tier.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            trait.description,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.inkSecondary,
            ),
          ),
          const SizedBox(height: 10),
          // 1..10 Quick-tap selector strip
          Row(
            children: [
              for (var n = 1; n <= 10; n++) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(n),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      height: 30,
                      margin: EdgeInsets.only(right: n < 10 ? 4 : 0),
                      decoration: BoxDecoration(
                        color: n == value
                            ? AppTheme.inkPrimary
                            : (n < value
                                ? AppTheme.brandBlueSoft
                                : AppTheme.bgMuted),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: n == value
                              ? AppTheme.inkPrimary
                              : AppTheme.borderSubtle,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$n',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: n == value
                              ? Colors.white
                              : (n < value
                                  ? AppTheme.brandBlue
                                  : AppTheme.inkMuted),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          // Continuous Range Slider (Matching Web)
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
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
      ),
    );
  }
}

class _DarkStatChip extends StatelessWidget {
  const _DarkStatChip({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _MatchedCareerResultCard extends StatelessWidget {
  const _MatchedCareerResultCard({
    required this.rank,
    required this.match,
    required this.isSaved,
    required this.onToggleSave,
    required this.onOpenDetail,
    required this.onOpenRoadmap,
    required this.onAskAi,
  });

  final int rank;
  final CareerMatch match;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onOpenDetail;
  final VoidCallback onOpenRoadmap;
  final VoidCallback onAskAi;

  @override
  Widget build(BuildContext context) {
    final tier = match.matchScore >= 75
        ? (
            label: 'Exact Interest Match',
            color: AppTheme.emerald,
            bg: AppTheme.emeraldSoft
          )
        : match.matchScore >= 50
            ? (
                label: 'Strong Adjacent Fit',
                color: AppTheme.brandBlue,
                bg: AppTheme.brandBlueSoft
              )
            : (
                label: 'Broader Option',
                color: AppTheme.inkMuted,
                bg: AppTheme.bgMuted
              );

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
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: rank == 1 ? AppTheme.brandBlue : AppTheme.inkPrimary,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '#$rank',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.brandBlueSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        match.category,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.brandBlue,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tier.bg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tier.label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: tier.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'FIT SCORE',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkMuted,
                    ),
                  ),
                  Text(
                    '${match.matchScore}%',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.brandBlue,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: onOpenDetail,
            child: Text(
              match.name,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: AppTheme.inkPrimary,
              ),
            ),
          ),
          if (match.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              match.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.inkSecondary,
              ),
            ),
          ],
          if (match.averageSalaryInr.isNotEmpty || match.skills.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (match.averageSalaryInr.isNotEmpty)
                  Chip(
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: AppTheme.emeraldSoft,
                    side: BorderSide.none,
                    label: Text(
                      match.averageSalaryInr,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.emerald,
                      ),
                    ),
                  ),
                for (final s in match.skills.take(4))
                  Chip(
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: AppTheme.bgMuted,
                    side: BorderSide.none,
                    label: Text(
                      s,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              IconButton.outlined(
                onPressed: onToggleSave,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 18,
                  color: isSaved ? AppTheme.brandBlue : AppTheme.inkMuted,
                ),
                tooltip: isSaved ? 'Saved' : 'Save career',
              ),
              const SizedBox(width: 6),
              OutlinedButton.icon(
                onPressed: onOpenRoadmap,
                icon: const Icon(Icons.layers_rounded, size: 15),
                label: const Text(
                  'Roadmap',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: FilledButton(
                  onPressed: onOpenDetail,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.inkPrimary,
                  ),
                  child: const Text(
                    'Full Guide →',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: onAskAi,
                icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                tooltip: 'Ask Advisor',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
