import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/career.dart';

/// Editorial career card with sector styling, match badge, save, compare,
/// video lecture preview, and roadmap drawer actions matching web CareersPage.jsx.
class CareerCard extends StatelessWidget {
  const CareerCard({
    super.key,
    required this.career,
    required this.onTap,
    required this.isSaved,
    required this.onToggleSave,
    this.matchScore,
    this.isCompared = false,
    this.onToggleCompare,
    this.onWatchVideo,
    this.onOpenRoadmap,
  });

  final Career career;
  final VoidCallback onTap;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final int? matchScore;
  final bool isCompared;
  final VoidCallback? onToggleCompare;
  final VoidCallback? onWatchVideo;
  final VoidCallback? onOpenRoadmap;

  @override
  Widget build(BuildContext context) {
    final meta = AppTheme.metaFor(career.category);

    return Material(
      color: AppTheme.bgSurface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isCompared ? AppTheme.brandBlue : AppTheme.borderSubtle,
              width: isCompared ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: category pill + match score + growth badge
              Row(
                children: [
                  Flexible(
                    child: Container(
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
                          Flexible(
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
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (matchScore != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.emeraldSoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.emerald.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        '$matchScore% Fit',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.emerald,
                        ),
                      ),
                    ),
                  const Spacer(),
                  if (onWatchVideo != null)
                    IconButton(
                      onPressed: onWatchVideo,
                      tooltip: 'Watch Tutorial In App',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.play_circle_fill_rounded,
                        size: 20,
                        color: AppTheme.rose,
                      ),
                    ),
                  if (onOpenRoadmap != null)
                    IconButton(
                      onPressed: onOpenRoadmap,
                      tooltip: 'Open Roadmap Modal',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.layers_rounded,
                        size: 19,
                        color: AppTheme.inkSecondary,
                      ),
                    ),
                  if (onToggleCompare != null)
                    IconButton(
                      onPressed: onToggleCompare,
                      tooltip: 'Compare Career',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.balance_rounded,
                        size: 19,
                        color: isCompared
                            ? AppTheme.brandBlue
                            : AppTheme.inkMuted,
                      ),
                    ),
                  IconButton(
                    onPressed: onToggleSave,
                    tooltip: isSaved ? 'Remove Bookmark' : 'Bookmark Career',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 20,
                      color: isSaved ? AppTheme.brandBlue : AppTheme.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Title & Description / Tagline
              Text(
                career.name,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                career.tagline.isNotEmpty ? career.tagline : career.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: AppTheme.inkSecondary,
                ),
              ),
              const SizedBox(height: 12),

              // Compensation & Growth bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.bgMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.currency_rupee_rounded,
                      size: 14,
                      color: AppTheme.inkPrimary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        career.averageSalaryInr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.inkPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 14,
                      color: AppTheme.emerald,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        career.shortGrowth,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.emerald,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (career.skills.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: career.skills.take(4).map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Text(
                        skill,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.inkSecondary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
