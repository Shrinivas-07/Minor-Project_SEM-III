import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/career.dart';
import '../services/youtube_helper.dart';
import '../state/app_state.dart';
import '../widgets/career_card.dart';
import '../widgets/career_compare_sheet.dart';
import '../widgets/chroma_pill_tab.dart';
import '../widgets/in_app_video_sheet.dart';
import '../widgets/roadmap_sheet.dart';
import 'career_detail_screen.dart';

class CareersScreen extends StatefulWidget {
  const CareersScreen({super.key});

  @override
  State<CareersScreen> createState() => _CareersScreenState();
}

class _CareersScreenState extends State<CareersScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  String _salaryFilter = 'all'; // all | 10plus | 20plus | 35plus | usd100k
  String _workStyleFilter = 'all';
  bool _gridView = true;
  final List<Career> _comparePair = [];

  static const List<({String value, String label})> _salaryOptions = [
    (value: 'all', label: 'Any Compensation'),
    (value: '10plus', label: 'Entry > ₹10 LPA'),
    (value: '20plus', label: 'Mid-Senior > ₹20 LPA'),
    (value: '35plus', label: 'Top Tier > ₹35 LPA'),
    (value: 'usd100k', label: 'Global > \$100K USD'),
  ];

  static const List<({String value, String label})> _styleOptions = [
    (value: 'all', label: 'All Sectors & Styles'),
    (value: 'Government-Sector', label: 'Government, PSU & UPSC'),
    (value: 'Private-Sector', label: 'Private Corporate & Tech'),
    (value: 'Core-Engineering', label: 'Core Engineering & Mfg'),
    (value: 'Healthcare', label: 'Healthcare & Clinical'),
    (value: 'Remote-Friendly', label: 'Remote-Friendly'),
    (value: 'High-Growth', label: 'High-Growth'),
    (value: 'Global-Mobility', label: 'Global Mobility'),
    (value: 'Research-Heavy', label: 'Research & R&D'),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toggleCompare(Career career) {
    setState(() {
      final exists = _comparePair.any((c) => c.id == career.id);
      if (exists) {
        _comparePair.removeWhere((c) => c.id == career.id);
      } else {
        if (_comparePair.length >= 2) {
          _comparePair.removeAt(0);
        }
        _comparePair.add(career);
      }
    });
  }

  void _openDetail(BuildContext context, Career career) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CareerDetailScreen(careerId: career.id),
      ),
    );
  }

  void _resetAll() {
    setState(() {
      _searchCtrl.clear();
      _selectedCategory = 'All';
      _salaryFilter = 'all';
      _workStyleFilter = 'all';
    });
  }

  bool _matchesSalary(Career c) {
    switch (_salaryFilter) {
      case '10plus':
        return c.averageSalaryInr.contains('₹') &&
            !c.averageSalaryInr.startsWith('₹6') &&
            !c.averageSalaryInr.startsWith('₹7');
      case '20plus':
        return c.averageSalaryInr.contains('₹20') ||
            c.averageSalaryInr.contains('₹35') ||
            c.averageSalaryInr.contains('Crore');
      case '35plus':
        return c.averageSalaryInr.contains('₹35') ||
            c.averageSalaryInr.contains('Crore');
      case 'usd100k':
        return c.averageSalaryUsd.contains('\$1') ||
            c.averageSalaryUsd.contains('\$2');
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final categories = state.repository.orderedCategories;
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = state.careers.where((c) {
      if (_selectedCategory != 'All' && c.category != _selectedCategory) {
        return false;
      }
      if (!_matchesSalary(c)) return false;
      if (_workStyleFilter != 'all' && !c.workStyle.contains(_workStyleFilter)) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay =
            '${c.name} ${c.category} ${c.tagline} ${c.description} ${c.skills.join(' ')} ${c.degreePath}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    final hasFilters = query.isNotEmpty ||
        _selectedCategory != 'All' ||
        _salaryFilter != 'all' ||
        _workStyleFilter != 'all';

    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      appBar: AppBar(
        title: Text('Career Atlas (${filtered.length}/${state.careers.length})'),
        actions: [
          if (hasFilters)
            TextButton.icon(
              onPressed: _resetAll,
              icon: const Icon(Icons.close_rounded, size: 16),
              label: const Text('Reset'),
            ),
          IconButton(
            tooltip: _gridView ? 'Switch to Table View' : 'Switch to Card View',
            onPressed: () => setState(() => _gridView = !_gridView),
            icon: Icon(
              _gridView ? Icons.table_rows_outlined : Icons.grid_view_rounded,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search + Salary & WorkStyle Filters + Pastel Sector Carousel
          Container(
            color: AppTheme.bgSurface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search titles, skills (Python, CAD, IP), degrees...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                // Salary + Sector/Work Style Selectors (Matching Web Floating Capsule)
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _salaryFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          prefixIcon: Icon(Icons.currency_rupee_rounded, size: 16),
                        ),
                        items: _salaryOptions
                            .map(
                              (o) => DropdownMenuItem(
                                value: o.value,
                                child: Text(
                                  o.label,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _salaryFilter = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _workStyleFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          prefixIcon: Icon(Icons.auto_awesome_rounded, size: 15),
                        ),
                        items: _styleOptions
                            .map(
                              (o) => DropdownMenuItem(
                                value: o.value,
                                child: Text(
                                  o.label,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _workStyleFilter = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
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
              ],
            ),
          ),

          // Sticky Compare Banner
          if (_comparePair.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppTheme.inkPrimary,
              child: Row(
                children: [
                  const Icon(
                    Icons.compare_arrows_rounded,
                    size: 18,
                    color: Color(0xFFBAE6FD),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _comparePair.length == 1
                          ? 'Compare (${_comparePair.length}/2): ${_comparePair.first.name}'
                          : '${_comparePair[0].name} vs ${_comparePair[1].name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (_comparePair.length == 2)
                    FilledButton(
                      onPressed: () => CareerCompareSheet.show(
                        context,
                        first: _comparePair[0],
                        second: _comparePair[1],
                        onOpenCareer: (c) => _openDetail(context, c),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.brandBlue,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        minimumSize: const Size(0, 32),
                      ),
                      child: const Text(
                        'Compare Side-by-Side',
                        style: TextStyle(fontSize: 11.5),
                      ),
                    ),
                  IconButton(
                    onPressed: () => setState(() => _comparePair.clear()),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

          const Divider(height: 1),

          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'No matching careers found.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: _resetAll,
                          child: const Text('Reset All Filters'),
                        ),
                      ],
                    ),
                  )
                : _gridView
                    ? ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                        physics: const BouncingScrollPhysics(),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, idx) {
                          final career = filtered[idx];
                          return CareerCard(
                            career: career,
                            matchScore: state.matchScoreForCareer(career.id),
                            isSaved: state.isCareerSaved(career.id),
                            isCompared:
                                _comparePair.any((c) => c.id == career.id),
                            onTap: () => _openDetail(context, career),
                            onToggleSave: () => state.toggleSaveCareer(career),
                            onToggleCompare: () => _toggleCompare(career),
                            onWatchVideo: () {
                              final vid =
                                  YoutubeHelper.resolvePrimaryVideo(career: career);
                              InAppVideoSheet.show(
                                context,
                                title: vid.title,
                                embedId: vid.embedId,
                                url: vid.watchUrl,
                                searchQuery: career.youtubeSearchQuery,
                                career: career,
                              );
                            },
                            onOpenRoadmap: () => RoadmapSheet.show(
                              context,
                              career: career,
                              onOpenFullGuide: () => _openDetail(context, career),
                            ),
                          );
                        },
                      )
                    : _buildDenseTableView(context, state, filtered),
          ),
        ],
      ),
    );
  }

  Widget _buildDenseTableView(
    BuildContext context,
    AppState state,
    List<Career> filtered,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      physics: const BouncingScrollPhysics(),
      children: [
        SingleChildScrollView(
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
                DataColumn(label: Text('Specialization')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('India CTC')),
                DataColumn(label: Text('Global USD')),
                DataColumn(label: Text('Growth')),
                DataColumn(label: Text('Actions')),
              ],
              rows: filtered.map((career) {
                final saved = state.isCareerSaved(career.id);
                return DataRow(
                  cells: [
                    DataCell(
                      InkWell(
                        onTap: () => _openDetail(context, career),
                        child: Text(
                          career.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.brandBlue,
                          ),
                        ),
                      ),
                    ),
                    DataCell(Text(AppTheme.metaFor(career.category).shortLabel)),
                    DataCell(Text(career.averageSalaryInr)),
                    DataCell(Text(career.averageSalaryUsd)),
                    DataCell(Text(career.shortGrowth)),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              final vid =
                                  YoutubeHelper.resolvePrimaryVideo(career: career);
                              InAppVideoSheet.show(
                                context,
                                title: vid.title,
                                embedId: vid.embedId,
                                url: vid.watchUrl,
                                searchQuery: career.youtubeSearchQuery,
                                career: career,
                              );
                            },
                            icon: const Icon(
                              Icons.play_circle_fill_rounded,
                              color: AppTheme.rose,
                              size: 19,
                            ),
                          ),
                          IconButton(
                            onPressed: () => state.toggleSaveCareer(career),
                            icon: Icon(
                              saved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 19,
                              color: saved ? AppTheme.brandBlue : AppTheme.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
