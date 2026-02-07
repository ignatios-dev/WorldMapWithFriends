import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/helpers.dart';
import '../../providers/gamification_provider.dart';

class XpProgressBar extends ConsumerWidget {
  final bool showLabel;
  final double height;

  const XpProgressBar({
    super.key,
    this.showLabel = true,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(userStatsProvider);

    if (stats == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${Helpers.formatNumber(stats.xp)} XP',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.xpBar,
                      ),
                ),
                if (stats.level < 10)
                  Text(
                    '${Helpers.formatNumber(stats.xpToNextLevel)} to next level',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
              ],
            ),
          ),
        Stack(
          children: [
            Container(
              height: height,
              decoration: BoxDecoration(
                color: AppColors.xpBarBackground,
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              height: height,
              width: double.infinity,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: stats.progress.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.xpBar,
                        AppColors.xpBar.withValues(alpha: 0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class XpProgressBarSimple extends StatelessWidget {
  final int xp;
  final int maxXp;
  final double height;

  const XpProgressBarSimple({
    super.key,
    required this.xp,
    required this.maxXp,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxXp > 0 ? (xp / maxXp).clamp(0.0, 1.0) : 0.0;

    return Stack(
      children: [
        Container(
          height: height,
          decoration: BoxDecoration(
            color: AppColors.xpBarBackground,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: progress,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: AppColors.xpBar,
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
        ),
      ],
    );
  }
}
