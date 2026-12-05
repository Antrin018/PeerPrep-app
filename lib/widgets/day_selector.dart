import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A horizontally-scrollable row of 7 day keys (today + 6 following days).
/// Retro machine keys: sharp corners, hard border; the selected key inverts
/// like a pressed toggle.
class DaySelector extends StatelessWidget {
  const DaySelector({
    super.key,
    required this.days,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<DayChipData> days;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 74,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) => _DayKey(
          data: days[i],
          selected: i == selectedIndex,
          onTap: () => onSelect(i),
        ),
      ),
    );
  }
}

class _DayKey extends StatelessWidget {
  const _DayKey({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final DayChipData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.surface : scheme.onSurface;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        width: 58,
        decoration: BoxDecoration(
          color: selected ? scheme.onSurface : Colors.transparent,
          border: Border.all(
              color: selected ? scheme.onSurface : scheme.border, width: 1.5),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                data.weekday.toUpperCase(),
                style: AppTheme.label(context,
                    size: 9,
                    weight: FontWeight.w700,
                    color: selected ? fg.withValues(alpha: 0.75) : scheme.muted),
              ),
              const SizedBox(height: 3),
              Text(
                '${data.day}',
                style: AppTheme.data(context,
                    size: 19, weight: FontWeight.w700, color: fg),
              ),
              const SizedBox(height: 3),
              if (data.eventCount > 0)
                Container(
                  width: 5,
                  height: 5,
                  color: selected ? scheme.surface : scheme.violet,
                )
              else
                const SizedBox(height: 5),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plain data for a single day chip.
class DayChipData {
  const DayChipData({
    required this.weekday,
    required this.day,
    required this.eventCount,
  });

  final String weekday;
  final int day;
  final int eventCount;
}
