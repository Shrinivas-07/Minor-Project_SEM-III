import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/career.dart';
import '../services/youtube_helper.dart';
import '../state/app_state.dart';
import 'in_app_video_sheet.dart';
import 'link_launcher.dart';

/// Quick in-app Roadmap & Courses bottom sheet matching web RoadmapModal.jsx 1:1.
class RoadmapSheet extends StatelessWidget {
  const RoadmapSheet({
    super.key,
    required this.career,
    required this.onOpenFullGuide,
    this.matchScore,
  });

  final Career career;
  final VoidCallback onOpenFullGuide;
  final int? matchScore;

  static Future<void> show(
    BuildContext context, {
    required Career career,
    required VoidCallback onOpenFullGuide,
    int? matchScore,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RoadmapSheet(
        career: career,
        onOpenFullGuide: onOpenFullGuide,
        matchScore: matchScore,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final score = matchScore ?? state.matchScoreForCareer(career.id);

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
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

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 10, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.brandBlueSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              career.category,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.brandBlue,
                              ),
                            ),
                          ),
                          if (score != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.emeraldSoft,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$score% Match Fit',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.emerald,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        career.name,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.4,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                      if (career.tagline.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          career.tagline,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              children: [
                // 1. Overview & Market Compensation
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppTheme.bgMuted,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ROLE OVERVIEW',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        career.description,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'India Package',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: AppTheme.inkMuted,
                                  ),
                                ),
                                Text(
                                  career.averageSalaryInr,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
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
                                  'Global Baseline',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: AppTheme.inkMuted,
                                  ),
                                ),
                                Text(
                                  career.averageSalaryUsd,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (career.topEmployers.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Key Employers: ${career.topEmployers.take(4).join(', ')}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.inkSecondary,
                          ),
                        ),
                      ],
                      if (career.editorial?.dailyReality?.isNotEmpty == true) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF8F5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.borderSubtle),
                          ),
                          child: Text(
                            '"${career.editorial!.dailyReality!}"',
                            style: const TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: AppTheme.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 2. Structured 4-Phase Roadmap Timeline
                const Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: AppTheme.brandBlue,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Structured Educational & Preparation Roadmap',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.inkPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < career.roadmap.length; i++)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppTheme.inkPrimary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                career.roadmap[i].phase,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.inkPrimary,
                                ),
                              ),
                            ),
                            if (career.roadmap[i].duration.isNotEmpty)
                              Text(
                                career.roadmap[i].duration,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.inkMuted,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final topic in career.roadmap[i].topics)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 15,
                                  color: AppTheme.emerald,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    topic,
                                    style: const TextStyle(
                                      fontSize: 12.5,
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

                // 3. Recommended Courses
                if (career.courses.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Recommended Courses & Certifications',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final course in career.courses)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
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
                                  course.name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${course.platform} • ${course.provider}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.inkSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                LinkLauncher.openUrl(context, course.url),
                            child: const Text('Open'),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),

          // Footer Actions
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(
              color: AppTheme.bgSurface,
              border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      final vid = YoutubeHelper.resolvePrimaryVideo(career: career);
                      Navigator.of(context).pop();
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
                      Icons.play_arrow_rounded,
                      size: 17,
                      color: AppTheme.rose,
                    ),
                    label: const Text('Watch'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.inkPrimary,
                      side: const BorderSide(color: AppTheme.borderSubtle),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onOpenFullGuide();
                    },
                    child: const Text('Full Guide'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        state.openAdvisorWithCareer(career.id);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.inkPrimary,
                      ),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 15),
                      label: const Text('Ask AI'),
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
}
