import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../../data/mock/mock_data.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/day_selector.dart';
import '../../widgets/motion.dart';
import '../../widgets/style_kit.dart';
import 'class_detail.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onGoToTab});

  final ValueChanged<int> onGoToTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _studentName = 'Aarav Malhotra';
  static const _studentClass = 'Class 12';
  static const _studentBoard = 'CBSE';
  static const _weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

  late final DateTime _today;
  late final List<List<ClassListing>> _byDay;
  int _selectedDay = 0;

  @override
  void initState() {
    super.initState();
    _today = _seedToday();
    _byDay = _groupByDay(classes, _today);
  }

  /// Mock "today" — set to the first matching weekday in the mock data so
  /// the today/tomorrow labels line up with what's in `mock_data.dart`.
  /// Real app would just use `DateTime.now()`.
  DateTime _seedToday() {
    // Look at the first listing whose `when` starts with "Today" — pretend
    // that's the user's "now". Defaults to a stable mock date.
    final first = classes.firstWhere(
      (c) => c.when.startsWith('Today'),
      orElse: () => classes.first,
    );
    final match = RegExp(r'(\d+):(\d+) (AM|PM)').firstMatch(first.when);
    if (match == null) return DateTime(2026, 7, 13); // Mon
    var h = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final mer = match.group(3)!;
    if (mer == 'PM' && h != 12) h += 12;
    if (mer == 'AM' && h == 12) h = 0;
    // Pick a stable Monday for the mock "today".
    return DateTime(2026, 7, 13, h, m);
  }

  /// Bucket the 6 mock classes into 7 day buckets (today + 6).
  /// Classes with weekday labels (Sat, Sun) are routed to the matching
  /// future day; "Today" → day 0, "Tomorrow" → day 1; anything else
  /// (weekday names) is matched against the day name.
  List<List<ClassListing>> _groupByDay(
    List<ClassListing> source,
    DateTime today,
  ) {
    final byName = <String, int>{
      'MON': 0,
      'TUE': 1,
      'WED': 2,
      'THU': 3,
      'FRI': 4,
      'SAT': 5,
      'SUN': 6,
    };
    final buckets = List.generate(7, (_) => <ClassListing>[]);
    for (final c in source) {
      final prefix = c.when.split(', ').first.trim();
      int? dayOffset;
      if (prefix == 'Today') {
        dayOffset = 0;
      } else if (prefix == 'Tomorrow') {
        dayOffset = 1;
      } else {
        // Match weekday name, e.g. "Sat"
        final key = prefix.toUpperCase().substring(0, 3);
        final todayIdx = today.weekday - 1; // Mon=0
        final targetIdx = byName[key];
        if (targetIdx != null) {
          dayOffset = (targetIdx - todayIdx + 7) % 7;
          if (dayOffset == 0) dayOffset = 7; // never collapse onto "today"
        }
      }
      if (dayOffset != null && dayOffset >= 0 && dayOffset < 7) {
        buckets[dayOffset].add(c);
      }
    }
    return buckets;
  }

  @override
  Widget build(BuildContext context) {
    final dayChips = List.generate(7, (i) {
      final d = _today.add(Duration(days: i));
      return DayChipData(
        weekday: _weekdays[d.weekday - 1],
        day: d.day,
        eventCount: _byDay[i].length,
      );
    });
    final selectedListings = _byDay[_selectedDay];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Entrance(
              child: ScreenHeader(
                'Greetings,',
                // Same Fraunces italic as the "Every class adds a ridge" motto.
                titleStyle: AppTheme.motto(context, size: 36).copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BellButton(liveClasses: _liveClasses()),
                    const SizedBox(width: 4),
                    _BalancePill(onTap: () => widget.onGoToTab(3)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Entrance(
              index: 1,
              child: RetroIdCard(
                idLabel: 'PEERPREP STUDENT ID',
                name: _studentName,
                role: 'STUDENT  ·  ISSUED THIS TERM',
                detail: '$_studentClass  ·  $_studentBoard',
              ),
            ),
            const SizedBox(height: 16),
            const Entrance(index: 2, child: AiAgentCard()),
            const SizedBox(height: 20),
            const Entrance(index: 3, child: MottoRule()),
            const SizedBox(height: 16),
            Entrance(
              index: 4,
              child: DaySelector(
                days: dayChips,
                selectedIndex: _selectedDay,
                onSelect: (i) => setState(() => _selectedDay = i),
              ),
            ),
            const SizedBox(height: 20),
            Entrance(
              index: 5,
              child: RetroPanel(
                title: 'COMING UP',
                trailing: _dayLabelFor(_selectedDay).toUpperCase(),
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                // Slide + fade the schedule in whenever the day changes.
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0.05, 0),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: _UpcomingTimeline(
                    key: ValueKey(_selectedDay),
                    listings: selectedListings,
                    dayLabel: _dayLabelFor(_selectedDay),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _dayLabelFor(int offset) {
    switch (offset) {
      case 0:
        return 'Today';
      case 1:
        return 'Tomorrow';
      default:
        final d = _today.add(Duration(days: offset));
        return _weekdays[d.weekday - 1];
    }
  }

  List<ClassListing> _liveClasses() =>
      classes.where((c) => c.liveInMin != null).toList();
}

/// Coin balance button — violet coin + the credit amount, jumps to Wallet.
class _BalancePill extends StatelessWidget {
  const _BalancePill({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          border: Border.all(color: scheme.onSurface, width: 1.5),
          borderRadius: BorderRadius.circular(18), // very rounded pill
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.monetization_on_outlined,
              size: 17,
              color: scheme.violet,
            ),
            const SizedBox(width: 5),
            CountUp(
              creditBalance,
              style: AppTheme.data(context, size: 13, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.liveClasses});
  final List<ClassListing> liveClasses;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasLive = liveClasses.isNotEmpty;
    return GestureDetector(
      onTap: () => _openSheet(context),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.onSurface, width: 1.5),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              hasLive ? Icons.notifications : Icons.notifications_none,
              size: 18,
              color: hasLive ? scheme.primary : scheme.muted,
            ),
            if (hasLive)
              Positioned(
                top: 8,
                right: 8,
                child: PulseDot(color: const Color(0xFF5AC8FF), size: 6),
              ),
          ],
        ),
      ),
    );
  }

  void _openSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final scheme = Theme.of(sheetCtx).colorScheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: scheme.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'Going live soon',
                  style: AppTheme.editorial(sheetCtx, size: 22),
                ),
                const SizedBox(height: 4),
                Text(
                  liveClasses.isEmpty
                      ? 'Nothing on right now. We\'ll ping you when a class is about to start.'
                      : 'Tap to open — your seat is waiting.',
                  style: TextStyle(fontSize: 13, color: scheme.muted),
                ),
                const SizedBox(height: 16),
                if (liveClasses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No live classes',
                        style: TextStyle(color: scheme.muted),
                      ),
                    ),
                  )
                else
                  for (final c in liveClasses) ...[
                    _LiveClassRow(listing: c),
                    if (c != liveClasses.last) const Divider(height: 1),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LiveClassRow extends StatelessWidget {
  const _LiveClassRow({required this.listing});
  final ClassListing listing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ClassDetailScreen(listing: listing),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            PulseDot(color: scheme.highlight, size: 8),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${listing.tutor}  ·  ${listing.when}',
                    style: TextStyle(fontSize: 12, color: scheme.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'IN ${listing.liveInMin} MIN',
              style: AppTheme.label(
                context,
                size: 10,
                weight: FontWeight.w700,
                color: scheme.highlight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact entry point for the (future) personalised study agent — a
/// capsule-bodied mascot with a windowed face that glances around + a
/// typewriter prompt nudging you to ask PeerPrep AI. Light card with a
/// hard violet shadow; tapping flags "coming soon".
class AiAgentCard extends StatelessWidget {
  const AiAgentCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PeerPrep AI is coming soon')),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Narrower blue bar peeking out the bottom — not a full-width
            // shadow.
            Positioned(
              left: 18,
              right: 18,
              bottom: -5,
              height: 5,
              child: const ColoredBox(color: Color(0xFF0085F0)),
            ),
            Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border.all(color: scheme.onSurface, width: 1.5),
              ),
              child: Stack(
                children: [
                  // faint diagonal hatch texture
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _HatchPainter(
                        scheme.onSurface.withValues(alpha: 0.05),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Row(
                      children: [
                        const _StudyBuddy(size: 46),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 5,
                                    height: 5,
                                    color: const Color(0xFF5AC8FF),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'PEERPREP.AI',
                                    style: AppTheme.label(
                                      context,
                                      size: 8,
                                      weight: FontWeight.w700,
                                      color: scheme.muted,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    '// READY',
                                    style: AppTheme.label(
                                      context,
                                      size: 8,
                                      weight: FontWeight.w700,
                                      color: const Color(0xFF5AC8FF),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    '>',
                                    style: AppTheme.readout(
                                      context,
                                      size: 22,
                                      color: const Color(0xFF5AC8FF),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: _Typewriter(
                                      text: 'Ask PeerPrep AI...',
                                      style: AppTheme.readout(
                                        context,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  _Caret(color: scheme.primary),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Types [text] out one character at a time (dots and all), holds it, then
/// clears and retypes on a fixed [period] — a periodic prompt, not a
/// continuous ticker.
class _Typewriter extends StatefulWidget {
  const _Typewriter({required this.text, required this.style});
  final String text;
  final TextStyle style;

  @override
  State<_Typewriter> createState() => _TypewriterState();
}

class _TypewriterState extends State<_Typewriter> {
  static const _tick = Duration(milliseconds: 130);
  static const _period = Duration(seconds: 5); // retype interval
  Timer? _timer;
  int _step = 0;
  final int _cycle = _period.inMilliseconds ~/ _tick.inMilliseconds;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_tick, (_) {
      if (mounted) setState(() => _step = (_step + 1) % _cycle);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final full = widget.text;
    final shown = _step < full.length ? full.substring(0, _step) : full;
    return Text(
      shown,
      style: widget.style,
      maxLines: 1,
      overflow: TextOverflow.clip,
    );
  }
}

/// A capsule-bodied pixel-style study buddy — rounded rectangular body,
/// a windowed "face" containing the eyes, and two stub arms that tap
/// up and down. Bobs gently, blinks periodically, and its eyes drift
/// through a slow look-around cycle (left, right, up) independent of
/// the blink and step timing.
class _StudyBuddy extends StatefulWidget {
  const _StudyBuddy({this.size = 46});
  final double size;

  @override
  State<_StudyBuddy> createState() => _StudyBuddyState();
}

class _StudyBuddyState extends State<_StudyBuddy>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200), // one full gaze cycle
  )..repeat();

  // Gaze keyframes as (fraction of cycle, direction). Direction is in
  // roughly [-1, 1] on each axis; the painter clamps and scales it.
  static const _keyframes = <(double, Offset)>[
    (0.00, Offset.zero),
    (0.12, Offset.zero),
    (0.20, Offset(-1, 0)), // look left
    (0.32, Offset(-1, 0)),
    (0.40, Offset.zero),
    (0.52, Offset.zero),
    (0.60, Offset(1, 0)), // look right
    (0.72, Offset(1, 0)),
    (0.80, Offset.zero),
    (0.88, Offset(0, -1)), // look up
    (0.96, Offset(0, -1)),
    (1.00, Offset.zero),
  ];

  Offset _gazeAt(double t) {
    for (var i = 0; i < _keyframes.length - 1; i++) {
      final (t0, v0) = _keyframes[i];
      final (t1, v1) = _keyframes[i + 1];
      if (t >= t0 && t <= t1) {
        final localT = t1 == t0 ? 0.0 : (t - t0) / (t1 - t0);
        return Offset.lerp(v0, v1, Curves.easeInOut.transform(localT))!;
      }
    }
    return Offset.zero;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        final bob = sin(t * 2 * pi) * 1.8;
        // Brief blink, timed to not collide with a gaze hold.
        final blink = t > 0.965 && t < 0.99;
        // Two taps per cycle.
        final step = sin(t * 2 * pi * 2);
        return Transform.translate(
          offset: Offset(0, bob),
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _StudyBuddyPainter(
              body: const Color(0xFF0085F0),
              window: Colors.white,
              arm: const Color(0xFF5AC8FF),
              blink: blink,
              leftLift: step > 0 ? step * 0.5 : 0.0,
              rightLift: step < 0 ? -step * 0.5 : 0.0,
              gaze: _gazeAt(t),
            ),
          ),
        );
      },
    );
  }
}

class _StudyBuddyPainter extends CustomPainter {
  _StudyBuddyPainter({
    required this.body,
    required this.window,
    required this.arm,
    required this.blink,
    required this.leftLift,
    required this.rightLift,
    required this.gaze,
  });

  final Color body, window, arm;
  final bool blink;
  final double leftLift, rightLift;
  final Offset gaze;

  static const _pupil = Color(0xFF0D0D13);

  @override
  void paint(Canvas canvas, Size size) {
    // Base grid is 72 units wide/tall, matching the design proportions.
    final cell = size.width / 72;
    final p = Paint()..isAntiAlias = false;

    void rrect(double x, double y, double w, double h, double r, Color c) {
      p.color = c;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * cell, y * cell, w * cell, h * cell),
          Radius.circular(r * cell),
        ),
        p,
      );
    }

    // Body — rounded capsule.
    rrect(16, 6, 40, 60, 20, body);

    // Window.
    rrect(24, 24, 24, 16, 8, window);

    if (blink) {
      rrect(24, 30, 24, 6, 3, _pupil);
    } else {
      // Pupils drift within the window, clamped so they never touch its
      // rounded edge.
      const travel = 3.0;
      final dx = gaze.dx.clamp(-1.0, 1.0) * travel;
      final dy = gaze.dy.clamp(-1.0, 1.0) * travel * 0.6;
      rrect(30 + dx, 28 + dy, 5, 6, 2, _pupil);
      rrect(41 + dx, 28 + dy, 5, 6, 2, _pupil);
    }

    // Stub arms, tapping independently.
    rrect(10, 60 - leftLift, 10, 14, 4, arm);
    rrect(52, 60 - rightLift, 10, 14, 4, arm);
  }

  @override
  bool shouldRepaint(covariant _StudyBuddyPainter old) =>
      old.blink != blink ||
      old.leftLift != leftLift ||
      old.rightLift != rightLift ||
      old.gaze != gaze ||
      old.body != body ||
      old.window != window ||
      old.arm != arm;
}

/// Faint 45° diagonal hatch — the AI strip's texture.
class _HatchPainter extends CustomPainter {
  _HatchPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = -size.height; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HatchPainter old) => old.color != color;
}

/// A blinking block caret — the terminal cursor.
class _Caret extends StatefulWidget {
  const _Caret({required this.color});
  final Color color;

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(
        begin: 1.0,
        end: 0.0,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: Container(width: 8, height: 18, color: widget.color),
    );
  }
}

/// Hairline — italic motto — hairline. The quiet divider the design
/// system was missing.
class MottoRule extends StatelessWidget {
  const MottoRule({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: DottedRule()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'Every class adds a ridge.',
            style: AppTheme.motto(context, size: 13),
          ),
        ),
        const Expanded(child: DottedRule()),
      ],
    );
  }
}

/// "Coming up" — the selected day's classes as a connected retro schedule:
/// a continuous rail with square nodes on the left, time in mono, and a
/// bordered card per class. Flows in the page (scrolls with it); no absolute
/// positioning, so nothing overlaps or overflows.
class _UpcomingTimeline extends StatelessWidget {
  const _UpcomingTimeline({super.key, required this.listings, this.dayLabel});
  final List<ClassListing> listings;
  final String? dayLabel;

  static int _startMin(ClassListing c) {
    final t = c.when.split(', ').last; // '6:00 PM'
    final clock = t.split(' ').first;
    final mer = t.split(' ').last;
    final parts = clock.split(':');
    var h = int.parse(parts[0]);
    final m = parts.length > 1 ? int.parse(parts[1]) : 0;
    if (mer == 'PM' && h != 12) h += 12;
    if (mer == 'AM' && h == 12) h = 0;
    return h * 60 + m;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (listings.isEmpty) {
      return SizedBox(
        height: 160,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy_outlined, size: 26, color: scheme.muted),
            const SizedBox(height: 10),
            Text(
              dayLabel == null
                  ? 'NOTHING SCHEDULED'
                  : 'NOTHING ON ${dayLabel!.toUpperCase()}',
              style: AppTheme.label(context, size: 10.5),
            ),
          ],
        ),
      );
    }

    final sorted = [...listings]
      ..sort((a, b) => _startMin(a).compareTo(_startMin(b)));

    // Fixed viewport — ~3-4 classes visible, the rest scroll internally.
    return SizedBox(
      height: 248,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          children: [
            for (final (i, c) in sorted.indexed)
              _ScheduleRow(listing: c, last: i == sorted.length - 1),
          ],
        ),
      ),
    );
  }
}

/// One class in the schedule — time + rail node + bordered retro card.
class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.listing, required this.last});
  final ClassListing listing;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final live = listing.liveInMin != null;
    final time = listing.when.split(', ').last; // '6:00 PM'
    final clock = time.split(' ').first;
    final mer = time.split(' ').last;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Time column
          SizedBox(
            width: 46,
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(clock,
                      style: AppTheme.data(context,
                          size: 14,
                          weight: FontWeight.w700,
                          color: live ? scheme.primary : null)),
                  Text(mer, style: AppTheme.label(context, size: 8.5)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Rail: square node + continuous connector line.
          SizedBox(
            width: 13,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: live ? scheme.primary : scheme.surface,
                    border: Border.all(color: scheme.onSurface, width: 1.5),
                  ),
                ),
                // Last/only class keeps a short dangling stub; others run a
                // full connector down to the next node.
                if (last)
                  Container(width: 1.5, height: 16, color: scheme.onSurface)
                else
                  Expanded(
                    child: Container(width: 1.5, color: scheme.onSurface),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Class card
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 14),
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ClassDetailScreen(listing: listing))),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(11, 9, 10, 9),
                  decoration: BoxDecoration(
                      border:
                          Border.all(color: scheme.onSurface, width: 1.2)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(listing.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(listing.tutor,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 11.5, color: scheme.muted)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Right: live countdown (blue) or duration.
                      live
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                    width: 5,
                                    height: 5,
                                    color: scheme.primary),
                                const SizedBox(width: 5),
                                Text('IN ${listing.liveInMin} MIN',
                                    style: AppTheme.label(context,
                                        size: 9,
                                        weight: FontWeight.w700,
                                        color: scheme.primary)),
                              ],
                            )
                          : Text('${listing.minutes} MIN',
                              style: AppTheme.label(context, size: 9)),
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
