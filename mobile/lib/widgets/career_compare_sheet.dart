import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/career.dart';

/// Side-by-side comparison bottom sheet for evaluating two selected careers.
class CareerCompareSheet extends StatelessWidget {
  const CareerCompareSheet({
    super.key,
    required this.first,
    required this.second,
    required this.onOpenCareer,
  });

  final Career first;
  final Career second;
  final ValueChanged<Career> onOpenCareer;

  static Future<void> show(
    BuildContext context, {
    required Career first,
    required Career second,
    required ValueChanged<Career> onOpenCareer,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CareerCompareSheet(
        first: first,
        second: second,
        onOpenCareer: onOpenCareer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.84,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 12, 12),
            child: Row(
              children: [
                const Icon(
                  Icons.compare_arrows_rounded,
                  color: AppTheme.brandBlue,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Career Comparison Matrix',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkPrimary,
                    ),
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
                Row(
                  children: [
                    Expanded(child: _headerPill(context, first, AppTheme.brandBlue)),
                    const SizedBox(width: 10),
                    Expanded(child: _headerPill(context, second, AppTheme.violet)),
                  ],
                ),
                const SizedBox(height: 16),
                _compareRow('Industry Sector', first.category, second.category),
                _compareRow(
                  'India CTC Range',
                  first.averageSalaryInr,
                  second.averageSalaryInr,
                ),
                _compareRow(
                  'Global Baseline',
                  first.averageSalaryUsd,
                  second.averageSalaryUsd,
                ),
                _compareRow(
                  'Market Trajectory',
                  first.growthRate,
                  second.growthRate,
                ),
                _compareRow(
                  'Education & Exams',
                  first.degreePath.isNotEmpty ? first.degreePath : 'Multiple Routes',
                  second.degreePath.isNotEmpty ? second.degreePath : 'Multiple Routes',
                ),
                _compareRow(
                  'Core Skills',
                  first.skills.take(4).join(', '),
                  second.skills.take(4).join(', '),
                ),
                _compareRow(
                  'Top Employers',
                  first.topEmployers.take(4).join(', '),
                  second.topEmployers.take(4).join(', '),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerPill(BuildContext context, Career career, Color accent) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        onOpenCareer(career);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              career.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap to open dossier →',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compareRow(String label, String val1, String val2) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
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
              label.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: AppTheme.inkMuted,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    val1,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 28,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  color: AppTheme.borderSubtle,
                ),
                Expanded(
                  child: Text(
                    val2,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
