import 'package:flutter/material.dart';
import '../../data/mock/mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/motion.dart';
import '../../widgets/style_kit.dart';
import 'host_class.dart';

const _brightBlue = Color(0xFF5AC8FF);

/// Tutor's classes — retro ledger panels split into upcoming / completed.
class MyClassesScreen extends StatefulWidget {
  const MyClassesScreen({super.key});

  @override
  State<MyClassesScreen> createState() => _MyClassesScreenState();
}

class _MyClassesScreenState extends State<MyClassesScreen> {
  // Each panel scrolls on its own — max ~4 rows visible, rest scroll into view.
  final _upCtrl = ScrollController();
  final _doneCtrl = ScrollController();

  @override
  void dispose() {
    _upCtrl.dispose();
    _doneCtrl.dispose();
    super.dispose();
  }

  Future<void> _hostClass() async {
    await Navigator.of(context).push(
        MaterialPageRoute<bool>(builder: (_) => const HostClassScreen()));
    if (mounted) setState(() {}); // reflect a newly published class
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final upcoming = myClasses.where((c) => c.upcoming).toList();
    final completed = myClasses.where((c) => !c.upcoming).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Entrance(
                child: ScreenHeader('My classes.', eyebrow: 'You teach')),
            Entrance(
              index: 1,
              child: RetroPanel(
                title: 'UPCOMING',
                trailing: '${upcoming.length} SCHEDULED',
                trailingColor: _brightBlue,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 336),
                  child: Scrollbar(
                    controller: _upCtrl,
                    child: SingleChildScrollView(
                      controller: _upCtrl,
                      child: Column(
                        children: [
                          for (final (i, c) in upcoming.indexed) ...[
                            if (i > 0) const Divider(height: 1),
                            _classRow(context, scheme, c, showProgress: true),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Entrance(
              index: 2,
              child: RetroPanel(
                title: 'COMPLETED',
                trailing: '${completed.length} DONE',
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 268),
                  child: Scrollbar(
                    controller: _doneCtrl,
                    child: SingleChildScrollView(
                      controller: _doneCtrl,
                      child: Column(
                        children: [
                          for (final (i, c) in completed.indexed) ...[
                            if (i > 0) const Divider(height: 1),
                            _classRow(context, scheme, c, showProgress: false),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Entrance(
              index: 3,
              child: RetroButton(
                'Host a new class',
                shadowColor: scheme.primary,
                onTap: _hostClass,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _classRow(
    BuildContext context,
    ColorScheme scheme,
    ({
      String uuid,
      String title,
      String when,
      int booked,
      int capacity,
      bool upcoming,
      List<String> summary
    }) c, {
    required bool showProgress,
  }) {
    return InkWell(
      onTap: () => showDialog<void>(
          context: context, builder: (_) => _ClassRecordDialog(c: c)),
      child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14.5, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 10),
              Text(c.when.toUpperCase(),
                  style: AppTheme.data(context,
                      size: 11, weight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('${c.booked}/${c.capacity} BOOKED',
                  style: AppTheme.label(context, size: 8.5)),
              const Spacer(),
              Text('${(100 * c.booked / c.capacity).round()}%',
                  style: AppTheme.data(context,
                      size: 10.5,
                      weight: FontWeight.w700,
                      color: showProgress ? scheme.primary : scheme.muted)),
            ],
          ),
          if (showProgress) ...[
            const SizedBox(height: 8),
            // Sharp seat-fill bar.
            Container(
              height: 8,
              decoration: BoxDecoration(
                  border: Border.all(color: scheme.onSurface, width: 1.2)),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: c.booked / c.capacity,
                child: ColoredBox(color: scheme.primary),
              ),
            ),
          ],
        ],
      ),
      ),
    );
  }
}

/// Tapping a class opens one of two popups: [_upcoming] — a clean live info
/// card (seat bar + Edit/Close); [_record] — a filed retro record (dot-matrix,
/// dotted-leader ledger lines, a FILED stamp, stacked-paper shadow).
class _ClassRecordDialog extends StatelessWidget {
  const _ClassRecordDialog({required this.c});

  final ({
    String uuid,
    String title,
    String when,
    int booked,
    int capacity,
    bool upcoming,
    List<String> summary
  }) c;

  @override
  Widget build(BuildContext context) =>
      c.upcoming ? _upcoming(context) : _record(context);

  // ── Upcoming: clean live info card ──
  Widget _upcoming(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pct = (100 * c.booked / c.capacity).round();
    final seatsLeft = c.capacity - c.booked;
    return Dialog(
      backgroundColor: scheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: scheme.onSurface, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _strip(context, 'UPCOMING CLASS', 'SCHEDULED', trailingColor: _brightBlue),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.title,
                    style:
                        const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 7),
                _idLine(context, scheme),
                const SizedBox(height: 12),
                DottedRule(color: scheme.onSurface),
                const SizedBox(height: 14),
                _kv(context, 'WHEN', c.when.toUpperCase()),
                const SizedBox(height: 10),
                _kv(context, 'SEATS BOOKED', '${c.booked}/${c.capacity}'),
                const SizedBox(height: 10),
                _kv(context, 'FILL', '$pct%', color: scheme.primary),
                const SizedBox(height: 14),
                _seatBar(context, scheme),
                const SizedBox(height: 8),
                Text('$seatsLeft SEATS LEFT',
                    style: AppTheme.label(context,
                        size: 9.5,
                        weight: FontWeight.w700,
                        color: scheme.primary)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: RetroButton('Edit',
                          filled: false,
                          height: 46,
                          onTap: () {
                        final nav = Navigator.of(context);
                        nav.pop();
                        nav.push(MaterialPageRoute<bool>(
                            builder: (_) => const HostClassScreen()));
                      }),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: RetroButton('Close',
                          height: 46,
                          shadowColor: scheme.primary,
                          onTap: () => Navigator.of(context).pop()),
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

  // ── Completed: a filed retro record ──
  Widget _record(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pct = (100 * c.booked / c.capacity).round();
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      child: Container(
        decoration: BoxDecoration(
            color: scheme.surface,
            border: Border.all(color: scheme.onSurface, width: 1.5)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _strip(context, 'CLASS RECORD', 'COMPLETED'),
            // Dot-matrix ledger body — Stack sizes to the min-height column.
            Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                      painter: DotGridPainter(
                          scheme.onSurface.withValues(alpha: 0.10))),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ARCHIVED RECORD',
                          style: AppTheme.label(context, size: 8)),
                      const SizedBox(height: 8),
                      Text(c.title,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 16),
                      _ledger(context, 'DATE', c.when.toUpperCase()),
                      _ledger(context, 'ATTENDED', '${c.booked}/${c.capacity}'),
                      _ledger(context, 'FILL RATE', '$pct%'),
                      const SizedBox(height: 14),
                      _idLine(context, scheme),
                      const SizedBox(height: 14),
                      _completedStamp(context, scheme),
                      const SizedBox(height: 18),
                      _summaryBox(context, scheme),
                      const SizedBox(height: 16),
                      RetroButton('Close',
                          height: 46,
                          shadowColor: scheme.primary,
                          onTap: () => Navigator.of(context).pop()),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Segmented seat-fill bar — lit blue cells for booked seats, empty bordered
  /// cells for open seats. Same language as the withdraw "processing" bar.
  Widget _seatBar(BuildContext context, ColorScheme scheme) {
    const cells = 16;
    final target = (c.booked / c.capacity * cells).round();
    // Cells fill in left-to-right when the popup opens.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) {
        final lit = v.round();
        return SizedBox(
          height: 16,
          child: Row(
            children: [
              for (var i = 0; i < cells; i++) ...[
                if (i > 0) const SizedBox(width: 3),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: i < lit ? scheme.primary : Colors.transparent,
                      border: Border.all(color: scheme.onSurface, width: 1.2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// CLASS ID line — the class's uuid, shown in both popups.
  Widget _idLine(BuildContext context, ColorScheme scheme) {
    return Row(
      children: [
        Text('CLASS ID', style: AppTheme.label(context, size: 8)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(c.uuid,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.data(context,
                  size: 10.5, weight: FontWeight.w600, color: scheme.muted)),
        ),
      ],
    );
  }

  /// Ink title strip shared by both popups.
  Widget _strip(BuildContext context, String label, String trailing,
      {Color? trailingColor}) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.onSurface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Text(label,
              style: AppTheme.label(context,
                  size: 10, weight: FontWeight.w700, color: scheme.surface)),
          const Spacer(),
          Text(trailing,
              style: AppTheme.label(context,
                  size: 9.5,
                  weight: FontWeight.w700,
                  color: trailingColor ?? scheme.surface)),
        ],
      ),
    );
  }

  /// Plain label ↔ value row (upcoming card).
  Widget _kv(BuildContext context, String label, String value, {Color? color}) {
    return Row(
      children: [
        Text(label, style: AppTheme.label(context, size: 9)),
        const Spacer(),
        Text(value,
            style: AppTheme.data(context,
                size: 13, weight: FontWeight.w700, color: color)),
      ],
    );
  }

  /// Receipt-style dotted-leader row (the record's ledger voice).
  Widget _ledger(BuildContext context, String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: AppTheme.label(context, size: 9)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: DottedRule(color: scheme.muted.withValues(alpha: 0.5)),
            ),
          ),
          Text(value,
              style: AppTheme.data(context, size: 12.5, weight: FontWeight.w700)),
        ],
      ),
    );
  }

  /// Horizontal completed badge — inked black seal, white text, white
  /// fingerprint mark. No border, no shadow.
  Widget _completedStamp(BuildContext context, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      color: scheme.onSurface,
      child: Row(
        children: [
          Icon(Icons.fingerprint, size: 30, color: scheme.surface),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('COMPLETED',
                    style: AppTheme.data(context,
                        size: 15,
                        weight: FontWeight.w700,
                        letterSpacing: 3,
                        color: scheme.surface)),
                const SizedBox(height: 2),
                Text('SESSION CLOSED · VERIFIED',
                    style: AppTheme.label(context,
                        size: 7.5,
                        color: scheme.surface.withValues(alpha: 0.55))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Post-session record — a bordered, internally-scrollable notes box.
  Widget _summaryBox(BuildContext context, ColorScheme scheme) {
    return Container(
      decoration:
          BoxDecoration(border: Border.all(color: scheme.onSurface, width: 1.5)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mini ink strip label.
          Container(
            color: scheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              children: [
                Text('SESSION SUMMARY',
                    style: AppTheme.label(context,
                        size: 8.5,
                        weight: FontWeight.w700,
                        color: scheme.surface)),
                const Spacer(),
                Text('${c.summary.length} NOTES',
                    style: AppTheme.label(context,
                        size: 8, color: scheme.surface)),
              ],
            ),
          ),
          // Clean paper inset; scrolls on its own.
          SizedBox(
            height: 210,
            child: ColoredBox(
              color: scheme.surface,
              child: Scrollbar(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  itemCount: c.summary.length,
                  separatorBuilder: (_, _) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: DottedRule(
                        color: scheme.muted.withValues(alpha: 0.45)),
                  ),
                  itemBuilder: (context, i) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((i + 1).toString().padLeft(2, '0'),
                          style: AppTheme.data(context,
                              size: 10.5,
                              weight: FontWeight.w700,
                              color: scheme.primary)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(c.summary[i],
                            style: TextStyle(
                                fontSize: 12.5,
                                height: 1.45,
                                color: scheme.onSurface)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
