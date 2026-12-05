import 'package:flutter/material.dart';
import '../../data/mock/mock_data.dart';
import '../../models/models.dart';
import '../../widgets/class_card.dart';
import '../../widgets/motion.dart';
import '../../widgets/style_kit.dart';

/// Classes grouped by day, each day wrapped in its own retro panel with a
/// fixed-height scroll region (max ~4 classes shown, the rest scroll).
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  String _day(ClassListing c) => c.when.startsWith('Today')
      ? 'Today'
      : c.when.startsWith('Tomorrow')
          ? 'Tomorrow'
          : 'This week';

  @override
  Widget build(BuildContext context) {
    final groups = {
      for (final day in ['Today', 'Tomorrow', 'This week'])
        day: classes.where((c) => _day(c) == day).toList(),
    }..removeWhere((_, v) => v.isEmpty);

    var i = 0;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Entrance(
                child: ScreenHeader('Classes.', eyebrow: 'Live learning')),
            for (final MapEntry(key: day, value: list) in groups.entries)
              Entrance(
                index: ++i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: RetroPanel(
                    title: day.toUpperCase(),
                    trailing:
                        '${list.length} ${list.length == 1 ? 'CLASS' : 'CLASSES'}',
                    // Today gets the sky-blue indicator; others stay mono.
                    trailingColor: day == 'Today' ? const Color(0xFF5AC8FF) : null,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _DayClasses(list: list),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The rows for one day. Flows naturally up to 4 classes; beyond that it
/// caps to a fixed viewport and scrolls internally.
class _DayClasses extends StatelessWidget {
  const _DayClasses({required this.list});
  final List<ClassListing> list;

  @override
  Widget build(BuildContext context) {
    final rows = Column(
      children: [
        for (final (j, c) in list.indexed) ...[
          if (j > 0) const Divider(height: 1),
          ClassRow(listing: c),
        ],
      ],
    );
    if (list.length <= 4) return rows;
    return SizedBox(
      height: 310,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: rows,
      ),
    );
  }
}
