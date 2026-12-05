import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../models/user_profile.dart';
import '../services/career_scoring_engine.dart';
import '../state/app_state.dart';
import '../widgets/chroma_pill_tab.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/link_launcher.dart';
import 'auth_screen.dart';
import 'career_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ConfettiBurstController _confetti = ConfettiBurstController();
  late final TextEditingController _scratchCtrl;
  bool _scratchInit = false;

  String _activeTab = 'workspace'; // 'workspace' | 'assessment' | 'security'
  String _viewMode = 'board'; // 'board' | 'table' | 'gallery'

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_scratchInit) {
      _scratchInit = true;
      _scratchCtrl = TextEditingController(
        text: AppStateScope.of(context).scratchpad,
      );
    }
  }

  @override
  void dispose() {
    _scratchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddMilestoneDialog(AppState state) async {
    final ctrl = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Academic Milestone'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'e.g. Build ML pipeline / Complete Mock Test',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (added != null && added.trim().isNotEmpty) {
      await state.addMilestone(added);
    }
  }

  Future<void> _showEditProfileDialog(AppState state) async {
    final user = state.user;
    if (user == null) return;

    final nameCtrl = TextEditingController(text: user.fullName);
    final bioCtrl = TextEditingController(text: user.bio);
    final collegeCtrl = TextEditingController(text: user.college);
    final yearCtrl = TextEditingController(
      text: user.targetYear.isNotEmpty ? user.targetYear : '2027',
    );
    final locationCtrl = TextEditingController(text: user.location);
    var selectedAvatar = user.avatarUrl.isNotEmpty
        ? user.avatarUrl
        : AppConfig.avatarPresets.first.url;

    final allDegrees =
        state.degreeCategories.expand((c) => c.degrees).toList();
    var selectedStream = allDegrees.contains(user.stream)
        ? user.stream
        : (allDegrees.isNotEmpty ? allDegrees.first : user.stream);

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            18,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Scholar Profile',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Select a portrait avatar and update your academic credentials.',
                  style: TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 58,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppConfig.avatarPresets.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, idx) {
                      final preset = AppConfig.avatarPresets[idx];
                      final selected = selectedAvatar == preset.url;
                      return GestureDetector(
                        onTap: () =>
                            setModalState(() => selectedAvatar = preset.url),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? AppTheme.brandBlue
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: AppTheme.bgMuted,
                            backgroundImage: NetworkImage(preset.url),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bioCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Scholar Bio & Aspirations',
                  ),
                ),
                const SizedBox(height: 10),
                if (allDegrees.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: selectedStream,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Current Academic Program',
                    ),
                    items: allDegrees
                        .map(
                          (d) => DropdownMenuItem(
                            value: d,
                            child: Text(d, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedStream = v);
                    },
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: collegeCtrl,
                        decoration:
                            const InputDecoration(labelText: 'College / School'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 110,
                      child: TextField(
                        controller: yearCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Cohort'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Location / Timezone'),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.inkPrimary,
                      ),
                      child: const Text('Save Changes'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      await state.updateProfile(
        user.copyWith(
          fullName: nameCtrl.text.trim(),
          stream: selectedStream,
          college: collegeCtrl.text.trim(),
          targetYear: yearCtrl.text.trim(),
          bio: bioCtrl.text.trim(),
          avatarUrl: selectedAvatar,
          location: locationCtrl.text.trim(),
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile synced with ClearPath cloud')),
        );
      }
    }
  }

  void _openCareer(BuildContext context, String careerId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CareerDetailScreen(careerId: careerId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.user;
    final doneCount = state.milestones.where((m) => m.done).length;
    final milestonePct = state.milestones.isEmpty
        ? 0
        : ((doneCount / state.milestones.length) * 100).round();

    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      appBar: AppBar(
        title: const Text('Scholar Workspace'),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Share Command Center',
              onPressed: () => LinkLauncher.copyText(
                context,
                'ClearPath Workspace • ${user.fullName} • '
                '${state.savedCareers.length} Saved Careers • $milestonePct% Readiness',
                label: 'Workspace summary copied!',
              ),
              icon: const Icon(Icons.share_outlined),
            ),
          if (user != null)
            IconButton(
              tooltip: 'Edit Profile',
              onPressed: () => _showEditProfileDialog(state),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
            physics: const BouncingScrollPhysics(),
            children: [
              // 1. NOTION PROFILE CARD OR GUEST BANNER
              _buildHeaderCard(context, state, user, milestonePct),

              const SizedBox(height: 14),

              // 2. NOTION TAB BAR (Workspace | 36-Trait Diagnostic | Security)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    ChromaPillTab(
                      label: 'Workspace (${state.savedCareers.length})',
                      icon: Icons.bookmark_outline_rounded,
                      selected: _activeTab == 'workspace',
                      onTap: () => setState(() => _activeTab = 'workspace'),
                    ),
                    const SizedBox(width: 8),
                    ChromaPillTab(
                      label: '36-Trait Diagnostic',
                      icon: Icons.layers_outlined,
                      selected: _activeTab == 'assessment',
                      onTap: () => setState(() => _activeTab = 'assessment'),
                    ),
                    const SizedBox(width: 8),
                    ChromaPillTab(
                      label: 'Credentials & Security',
                      icon: Icons.shield_outlined,
                      selected: _activeTab == 'security',
                      onTap: () => setState(() => _activeTab = 'security'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              if (_activeTab == 'workspace')
                _buildWorkspaceTab(context, state, milestonePct),
              if (_activeTab == 'assessment')
                _buildDiagnosticTab(context, state),
              if (_activeTab == 'security') _buildSecurityTab(context, state, user),
            ],
          ),
          Positioned.fill(child: ConfettiOverlay(controller: _confetti)),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    AppState state,
    UserProfile? user,
    int milestonePct,
  ) {
    if (user == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.inkPrimary,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'GUEST COMMAND CENTER',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Sign in to sync saved careers, psychometric diagnostics & roadmaps across cloud',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.inkPrimary,
              ),
              icon: const Icon(Icons.login_rounded),
              label: const Text('Sign In / Create Account'),
            ),
          ],
        ),
      );
    }

    final username = user.email.split('@').first;
    final avatarUrl = user.avatarUrl.isNotEmpty
        ? user.avatarUrl
        : AppConfig.avatarPresets.first.url;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            decoration: const BoxDecoration(
              color: AppTheme.inkPrimary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(23)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            size: 13,
                            color: Color(0xFF34D399),
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Verified Scholar',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: state.logout,
                      style: TextButton.styleFrom(foregroundColor: Colors.white70),
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    InkWell(
                      onTap: () => _showEditProfileDialog(state),
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.brandBlue,
                        backgroundImage: NetworkImage(avatarUrl),
                        onBackgroundImageError: (_, _) {},
                        child: Text(
                          user.fullName.isNotEmpty
                              ? user.fullName[0].toUpperCase()
                              : 'S',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName.isNotEmpty
                                ? user.fullName
                                : 'Academic Scholar',
                            style: const TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '@$username • ${user.location}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 3-Column Notion Summary Strip
                Row(
                  children: [
                    _MiniKpiCard(
                      label: 'Tracked Tracks',
                      value: '${state.savedCareers.length}',
                      color: AppTheme.brandBlue,
                      onTap: () => setState(() => _activeTab = 'workspace'),
                    ),
                    const SizedBox(width: 10),
                    _MiniKpiCard(
                      label: 'Cognitive Q',
                      value: state.lastAssessment != null
                          ? '${state.lastAssessment!.averageScore}/10'
                          : 'Pending',
                      color: AppTheme.inkPrimary,
                      onTap: () => setState(() => _activeTab = 'assessment'),
                    ),
                    const SizedBox(width: 10),
                    _MiniKpiCard(
                      label: 'Velocity',
                      value: '$milestonePct%',
                      color: AppTheme.emerald,
                      onTap: () => setState(() => _activeTab = 'workspace'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  user.bio.isNotEmpty
                      ? user.bio
                      : 'Tap Edit to add your academic pursuits, research interests, and target cohort.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    fontStyle:
                        user.bio.isNotEmpty ? FontStyle.normal : FontStyle.italic,
                    color: user.bio.isNotEmpty
                        ? AppTheme.inkSecondary
                        : AppTheme.inkMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (user.stream.isNotEmpty)
                      _AcademicChip(
                        icon: Icons.school_outlined,
                        label: user.stream,
                      ),
                    if (user.college.isNotEmpty)
                      _AcademicChip(
                        icon: Icons.apartment_rounded,
                        label: user.college,
                      ),
                    if (user.targetYear.isNotEmpty)
                      _AcademicChip(
                        icon: Icons.calendar_today_rounded,
                        label: 'Cohort of ${user.targetYear}',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkspaceTab(
    BuildContext context,
    AppState state,
    int milestonePct,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Readiness Checklist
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
                    'Academic Readiness Checklist',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showAddMilestoneDialog(state),
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    tooltip: 'Add Academic Milestone',
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: milestonePct / 100.0,
                  minHeight: 7,
                  backgroundColor: AppTheme.bgMuted,
                  valueColor: const AlwaysStoppedAnimation(AppTheme.emerald),
                ),
              ),
              const SizedBox(height: 10),
              for (final m in state.milestones)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Checkbox(
                    value: m.done,
                    activeColor: AppTheme.inkPrimary,
                    onChanged: (_) async {
                      final allDone = await state.toggleMilestone(m.id);
                      if (allDone) _confetti.fire();
                    },
                  ),
                  title: Text(
                    m.text,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      decoration: m.done
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 17),
                    onPressed: () => state.removeMilestone(m.id),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Autosaved Study Scratchpad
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
              const Row(
                children: [
                  Icon(Icons.edit_note_rounded, color: AppTheme.brandBlue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Personal Study Scratchpad',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '• Autosaved',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10.5,
                      color: AppTheme.emerald,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _scratchCtrl,
                maxLines: 5,
                onChanged: state.updateScratchpad,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                decoration: const InputDecoration(
                  hintText:
                      'Capture target colleges, admission dates, books, or interview notes...',
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Vocational Database Header + Board/Gallery/Table Switcher
        Row(
          children: [
            const Expanded(
              child: Text(
                'Shortlisted Career Database',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
            ),
            if (state.savedCareers.isNotEmpty)
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'board', label: Text('Board')),
                  ButtonSegment(value: 'gallery', label: Text('Cards')),
                  ButtonSegment(value: 'table', label: Text('Table')),
                ],
                selected: {_viewMode},
                onSelectionChanged: (s) => setState(() => _viewMode = s.first),
              )
            else
              TextButton(
                onPressed: () => state.setTab(2),
                child: const Text('+ Add Careers'),
              ),
          ],
        ),
        const SizedBox(height: 10),

        if (state.savedCareers.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Column(
              children: [
                const Text(
                  'Your Vocational Database is Empty',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Bookmark career tracks from Career Atlas or your Diagnostic matches to organize your pipeline stages here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => state.setTab(2),
                  child: const Text('Browse 82 Master Careers'),
                ),
              ],
            ),
          )
        else if (_viewMode == 'table')
          _buildSavedTable(context, state)
        else
          _buildSavedCardsOrBoard(context, state),
      ],
    );
  }

  Widget _buildSavedCardsOrBoard(BuildContext context, AppState state) {
    return Column(
      children: [
        for (final saved in state.savedCareers) ...[
          () {
            final full = state.repository.findCareerById(saved.careerId);
            final stageKey = state.stageForCareer(saved.careerId);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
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
                      Expanded(
                        child: InkWell(
                          onTap: () => _openCareer(context, saved.careerId),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                saved.category,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.brandBlue,
                                ),
                              ),
                              Text(
                                full?.name ?? saved.careerName,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.inkPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (saved.matchScore > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.emeraldSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${saved.matchScore}% Fit',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.emerald,
                            ),
                          ),
                        ),
                      IconButton(
                        onPressed: () =>
                            state.openAdvisorWithCareer(saved.careerId),
                        icon: const Icon(
                          Icons.auto_awesome_rounded,
                          size: 18,
                          color: AppTheme.brandBlue,
                        ),
                        tooltip: 'Ask AI Advisor',
                      ),
                      IconButton(
                        onPressed: () => state.toggleSaveById(saved.careerId),
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: AppTheme.inkMuted,
                        ),
                        tooltip: 'Remove',
                      ),
                    ],
                  ),
                  if (full != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${full.averageSalaryInr} • ${full.shortGrowth}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  ],
                  if (_viewMode == 'board') ...[
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: AppConfig.kanbanStages.map((stage) {
                          final active = stageKey == stage.key;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(
                                '${stage.emoji} ${stage.label}',
                                style: const TextStyle(fontSize: 11),
                              ),
                              selected: active,
                              onSelected: (_) =>
                                  state.setCareerStage(saved.careerId, stage.key),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }(),
        ],
      ],
    );
  }

  Widget _buildSavedTable(BuildContext context, AppState state) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppTheme.bgMuted),
          columns: const [
            DataColumn(label: Text('Track')),
            DataColumn(label: Text('Stage')),
            DataColumn(label: Text('India CTC')),
            DataColumn(label: Text('Actions')),
          ],
          rows: state.savedCareers.map((saved) {
            final full = state.repository.findCareerById(saved.careerId);
            final stageKey = state.stageForCareer(saved.careerId);
            final stageObj = AppConfig.kanbanStages.firstWhere(
              (s) => s.key == stageKey,
              orElse: () => AppConfig.kanbanStages.last,
            );
            return DataRow(
              cells: [
                DataCell(
                  InkWell(
                    onTap: () => _openCareer(context, saved.careerId),
                    child: Text(
                      full?.name ?? saved.careerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.brandBlue,
                      ),
                    ),
                  ),
                ),
                DataCell(Text('${stageObj.emoji} ${stageObj.label}')),
                DataCell(Text(full?.averageSalaryInr ?? 'Competitive')),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                        onPressed: () =>
                            state.openAdvisorWithCareer(saved.careerId),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () => state.toggleSaveById(saved.careerId),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDiagnosticTab(BuildContext context, AppState state) {
    final result = state.lastAssessment;
    if (result == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.bgSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: Column(
          children: [
            const Icon(Icons.tune_rounded, size: 32, color: AppTheme.inkMuted),
            const SizedBox(height: 10),
            const Text(
              'No Assessment Recorded Yet',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Complete the 36-trait industry assessment to discover your Top 10 career matches.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => state.setTab(1),
              child: const Text('Launch 36-Trait Assessment'),
            ),
          ],
        ),
      );
    }

    final dominantLabel = CareerScoringEngine.labelForTraitKey(
      result.dominantTrait,
      state.traitsBundle,
    );

    return Column(
      children: [
        Container(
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
              const Text(
                '36-TRAIT PSYCHOMETRIC COMPLETED',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: AppTheme.emerald,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Dominant Signal: $dominantLabel',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Cognitive Quotient: ${result.averageScore} / 10',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.brandBlue,
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => state.setTab(1),
                child: const Text('Re-calibrate Assessment'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < result.topCareers.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppTheme.bgMuted,
                child: Text(
                  '#${i + 1}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.inkPrimary,
                  ),
                ),
              ),
              title: Text(
                result.topCareers[i].name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              subtitle: Text(
                result.topCareers[i].category,
                style: const TextStyle(fontSize: 11.5),
              ),
              trailing: Text(
                '${result.topCareers[i].matchScore}% Match',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.emerald,
                ),
              ),
              onTap: () => _openCareer(context, result.topCareers[i].id),
            ),
          ),
      ],
    );
  }

  Widget _buildSecurityTab(
    BuildContext context,
    AppState state,
    UserProfile? user,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.shield_rounded, color: AppTheme.inkPrimary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Verified Account Credentials & Encryption',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SecurityTile(
            title: 'Registered Email',
            subtitle: user?.email ?? 'Guest Session (Not signed in)',
            badge: user != null ? 'OTP Verified (Brevo)' : 'Sign In Required',
            badgeColor: user != null ? AppTheme.emerald : AppTheme.amber,
          ),
          const SizedBox(height: 10),
          _SecurityTile(
            title: 'Password & Security',
            subtitle: '•••••••••••• • Encrypted Storage',
            badge: 'Reset',
            badgeColor: AppTheme.brandBlue,
            onTapBadge: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
            ),
          ),
          const SizedBox(height: 10),
          const _SecurityTile(
            title: 'Account Sync Status',
            subtitle: 'ClearPath Cloud API • https://sahichayan.onrender.com',
            badge: 'Active',
            badgeColor: AppTheme.emerald,
          ),
        ],
      ),
    );
  }
}

class _AcademicChip extends StatelessWidget {
  const _AcademicChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.bgMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppTheme.inkSecondary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.inkPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniKpiCard extends StatelessWidget {
  const _MiniKpiCard({
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: AppTheme.bgMuted,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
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
        ),
      ),
    );
  }
}

class _SecurityTile extends StatelessWidget {
  const _SecurityTile({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
    this.onTapBadge,
  });

  final String title;
  final String subtitle;
  final String badge;
  final Color badgeColor;
  final VoidCallback? onTapBadge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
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
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onTapBadge,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: badgeColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
