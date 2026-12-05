import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/career.dart';
import '../models/resource_item.dart';
import '../services/youtube_helper.dart';
import '../state/app_state.dart';
import '../widgets/chroma_pill_tab.dart';
import '../widgets/in_app_video_sheet.dart';
import '../widgets/link_launcher.dart';
import '../widgets/roadmap_sheet.dart';
import 'career_detail_screen.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedType = 'All'; // All | video | roadmap | course | guide
  bool _byCareerView = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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
    final categories = state.repository.orderedCategories;
    final query = _searchCtrl.text.trim().toLowerCase();

    final careersInScope = state.careers.where((c) {
      if (_selectedCategory != 'All' && c.category != _selectedCategory) {
        return false;
      }
      if (query.isNotEmpty) {
        final primaryVideo = YoutubeHelper.resolvePrimaryVideo(career: c);
        final hay =
            '${c.name} ${c.category} ${c.tagline} ${c.skills.join(' ')} '
                    '${primaryVideo.title} ${primaryVideo.watchUrl} '
                    '${c.courses.map((e) => '${e.name} ${e.platform}').join(' ')} '
                    '${c.knowledge.map((e) => e.title).join(' ')}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    final flatFiltered = state.allResources.where((r) {
      if (_selectedCategory != 'All' && r.category != _selectedCategory) {
        return false;
      }
      if (_selectedType != 'All' && r.kind.name != _selectedType) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay =
            '${r.title} ${r.careerName ?? ''} ${r.category} ${r.description} ${r.url}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    final searchTarget = query.isNotEmpty
        ? '${_searchCtrl.text.trim()} complete roadmap course tutorial'
        : (_selectedCategory != 'All'
            ? '$_selectedCategory career roadmap tutorial full course'
            : 'high demand career roadmaps software engineering upsc finance courses');

    final showGroupedMatrix = _selectedType == 'All' && _byCareerView;

    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      appBar: AppBar(
        title: const Text('Resources & Roadmaps'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () => LinkLauncher.openUrl(
                context,
                YoutubeHelper.getYoutubeSearchUrl(searchTarget),
              ),
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.roseSoft,
                foregroundColor: AppTheme.rose,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.search_rounded, size: 15),
              label: const Text(
                'Search YT',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppTheme.bgSurface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText:
                              'Search career, YouTube link, course, guide...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                          suffixIcon: query.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {});
                                  },
                                  icon:
                                      const Icon(Icons.close_rounded, size: 18),
                                )
                              : null,
                        ),
                      ),
                    ),
                    if (_selectedType == 'All') ...[
                      const SizedBox(width: 8),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: true,
                            icon: Icon(Icons.view_agenda_outlined, size: 18),
                          ),
                          ButtonSegment(
                            value: false,
                            icon: Icon(Icons.grid_view_rounded, size: 18),
                          ),
                        ],
                        selected: {_byCareerView},
                        onSelectionChanged: (s) =>
                            setState(() => _byCareerView = s.first),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                // Industry Selector Bar (Matching Career Page)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      for (final cat in categories) ...[
                        ChromaPillTab(
                          label: AppTheme.metaFor(cat).shortLabel,
                          icon: AppTheme.metaFor(cat).icon,
                          badgeText: cat == 'All'
                              ? '${state.careers.length}'
                              : '${state.careers.where((c) => c.category == cat).length}',
                          selected: _selectedCategory == cat,
                          onTap: () => setState(() => _selectedCategory = cat),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Resource Type Filter Pills with Live Category Counts
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      for (final t in const [
                        ('All', 'All Resources'),
                        ('video', 'Videos'),
                        ('roadmap', 'Roadmaps'),
                        ('course', 'Courses'),
                        ('guide', 'Guides'),
                      ]) ...[
                        ChromaPillTab(
                          label: t.$2,
                          badgeText: '${state.allResources.where((r) {
                            final catOk = _selectedCategory == 'All' || r.category == _selectedCategory;
                            return catOk && (t.$1 == 'All' || r.kind.name == t.$1);
                          }).length}',
                          selected: _selectedType == t.$1,
                          onTap: () => setState(() => _selectedType = t.$1),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: showGroupedMatrix
                ? _buildCareerMatrixList(context, careersInScope)
                : _buildFlatResourceList(context, flatFiltered),
          ),
        ],
      ),
    );
  }

  Widget _buildCareerMatrixList(BuildContext context, List<Career> careers) {
    if (careers.isEmpty) {
      return const Center(child: Text('No career resources match your filter.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      physics: const BouncingScrollPhysics(),
      itemCount: careers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, idx) {
        final career = careers[idx];
        final video = YoutubeHelper.resolvePrimaryVideo(career: career);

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
                  Expanded(
                    child: InkWell(
                      onTap: () => _openCareer(context, career),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            career.category.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: AppTheme.metaFor(career.category)
                                  .accentColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            career.name,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openCareer(context, career),
                    child: const Text('Full Dossier →'),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 1. Video Block + Exact Pasted YouTube Watch Link
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.roseSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.rose.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.play_circle_filled_rounded,
                          color: AppTheme.rose,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            video.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.inkPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      video.watchUrl,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: AppTheme.brandBlue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: () => InAppVideoSheet.show(
                            context,
                            title: video.title,
                            embedId: video.embedId,
                            url: video.watchUrl,
                            searchQuery: career.youtubeSearchQuery,
                            career: career,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.rose,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 16),
                          label: const Text(
                            'Watch in App',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => LinkLauncher.copyText(
                            context,
                            video.watchUrl,
                            label: 'Copied YouTube URL',
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.copy_rounded, size: 14),
                          label: const Text(
                            'Copy',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton.outlined(
                          tooltip: 'Open on YouTube',
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              LinkLauncher.openUrl(context, video.watchUrl),
                          icon: const Icon(
                            Icons.open_in_new_rounded,
                            size: 16,
                            color: AppTheme.rose,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // 2. Roadmap Button Opening RoadmapSheet Modal (Matching Web)
              Material(
                color: AppTheme.bgMuted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  leading: const Icon(
                    Icons.route_rounded,
                    color: AppTheme.brandBlue,
                    size: 18,
                  ),
                  title: Text(
                    '${career.roadmap.length}-Phase Syllabus Roadmap',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                  onTap: () => RoadmapSheet.show(
                    context,
                    career: career,
                    onOpenFullGuide: () => _openCareer(context, career),
                  ),
                ),
              ),

              if (career.courses.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: career.courses.map((course) {
                    return ActionChip(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppTheme.borderSubtle),
                      avatar: const Icon(
                        Icons.school_outlined,
                        size: 15,
                        color: AppTheme.brandBlue,
                      ),
                      label: Text(
                        '${course.name} (${course.platform})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => LinkLauncher.openUrl(context, course.url),
                    );
                  }).toList(),
                ),
              ],

              if (career.knowledge.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: career.knowledge.map((guide) {
                    return ActionChip(
                      backgroundColor: AppTheme.emeraldSoft,
                      side: BorderSide(
                        color: AppTheme.emerald.withValues(alpha: 0.25),
                      ),
                      avatar: const Icon(
                        Icons.public_rounded,
                        size: 15,
                        color: AppTheme.emerald,
                      ),
                      label: Text(
                        guide.title,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.emerald,
                        ),
                      ),
                      onPressed: () => LinkLauncher.openUrl(context, guide.url),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 8),
              const Divider(height: 1),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${career.courses.length} courses • ${career.knowledge.length} guides • ${career.roadmap.length} phases',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.inkMuted,
                    ),
                  ),
                  TextButton(
                    onPressed: () => InAppVideoSheet.show(
                      context,
                      title: career.name,
                      embedId: video.embedId,
                      url: video.watchUrl,
                      searchQuery: career.youtubeSearchQuery,
                      career: career,
                      initialTab: 'courses',
                    ),
                    child: const Text(
                      'View All Courses & Guides',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFlatResourceList(
    BuildContext context,
    List<ResourceItem> items,
  ) {
    if (items.isEmpty) {
      return const Center(child: Text('No resources found for this filter.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final item = items[idx];
        final icon = switch (item.kind) {
          ResourceKind.video => Icons.play_circle_filled_rounded,
          ResourceKind.roadmap => Icons.route_rounded,
          ResourceKind.course => Icons.school_rounded,
          ResourceKind.guide => Icons.public_rounded,
        };
        final color = switch (item.kind) {
          ResourceKind.video => AppTheme.rose,
          ResourceKind.roadmap => AppTheme.brandBlue,
          ResourceKind.course => AppTheme.violet,
          ResourceKind.guide => AppTheme.emerald,
        };

        return Material(
          color: AppTheme.bgSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppTheme.borderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            onTap: () {
              if (item.kind == ResourceKind.video) {
                InAppVideoSheet.show(
                  context,
                  title: item.title,
                  embedId: item.embedId,
                  url: item.url,
                  searchQuery: item.career?.youtubeSearchQuery,
                  career: item.career,
                );
              } else if (item.kind == ResourceKind.roadmap &&
                  item.career != null) {
                RoadmapSheet.show(
                  context,
                  career: item.career!,
                  onOpenFullGuide: () => _openCareer(context, item.career!),
                );
              } else {
                LinkLauncher.openUrl(context, item.url);
              }
            },
            leading: Icon(icon, color: color),
            title: Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${item.careerName ?? item.category} • ${item.duration ?? item.kind.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        );
      },
    );
  }
}
