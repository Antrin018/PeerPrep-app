import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/mock/mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/retro_detail.dart';
import '../../widgets/style_kit.dart';

const _subjects = [
  'Mathematics',
  'Physics',
  'Chemistry',
  'Biology',
  'Computer Science',
  'English',
];
// Sunday → Saturday. Week logic below rolls earlier-than-today into next week.
const _days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

/// Retro "host a new class" — the tutor fills out a class spec sheet in the
/// same language as the class/tutor detail pages: BACK + file no, ink tag,
/// live editorial title, one framed RetroPanel of hard-ruled spec rows, and a
/// pinned bottom bar with the price beside an offset-shadow PUBLISH block.
class HostClassScreen extends StatefulWidget {
  const HostClassScreen({super.key});

  @override
  State<HostClassScreen> createState() => _HostClassScreenState();
}

class _HostClassScreenState extends State<HostClassScreen> {
  final _title = TextEditingController();
  final _price = TextEditingController(text: '120');
  late String _day = _days[_todayIdx];
  String _subject = 'Mathematics';
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);
  int _duration = 90;
  int _capacity = 30;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {})); // live headline + publish state
    _price.addListener(() => setState(() {})); // live price in the bottom bar
  }

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    super.dispose();
  }

  // Sun=0 … Sat=6 (DateTime: Mon=1 … Sun=7, so Sun%7==0).
  int get _todayIdx => DateTime.now().weekday % 7;
  int get _selIdx => _days.indexOf(_day);
  bool get _isToday => _selIdx == _todayIdx;
  bool get _nextWeek => _selIdx < _todayIdx;
  String get _weekTag =>
      _isToday ? 'TODAY' : (_nextWeek ? 'NEXT WEEK' : 'THIS WEEK');

  String get _timeLabel {
    final h = _time.hourOfPeriod == 0 ? 12 : _time.hourOfPeriod;
    final m = _time.minute.toString().padLeft(2, '0');
    final p = _time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $p';
  }

  String get _when {
    if (_isToday) return 'Today, $_timeLabel';
    if (_nextWeek) return '$_day next wk, $_timeLabel';
    return '$_day, $_timeLabel';
  }

  String get _priceText => _price.text.trim().isEmpty ? '0' : _price.text.trim();

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _publish() {
    final title = _title.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    if (title.isEmpty) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Give your class a title first.')));
      return;
    }
    myClasses.insert(0, (
      uuid: genClassId(),
      title: title,
      when: _when,
      booked: 0,
      capacity: _capacity,
      upcoming: true,
      summary: const <String>[],
    ));
    messenger.showSnackBar(
      SnackBar(content: Text('"$title" is live — students can book it now.')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasTitle = _title.text.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header — back + file no.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 20, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.arrow_back, size: 20),
                        const SizedBox(width: 6),
                        Text('BACK',
                            style: AppTheme.label(context,
                                size: 10.5,
                                weight: FontWeight.w700,
                                color: scheme.onSurface)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text('FILE —— DRAFT', style: AppTheme.label(context, size: 9.5)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Row(
                    children: [
                      _inkTag(context, 'NEW CLASS'),
                      const Spacer(),
                      // Violet lives only here — the one accent tag, top-right.
                      RetroFillTag(_subject.toUpperCase(), fill: scheme.violet),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Live editorial title — the class names itself as you type.
                  EditorialHeadline(
                      hasTitle ? _title.text.trim() : 'Untitled class',
                      size: 28,
                      color: hasTitle ? null : scheme.muted),
                  const SizedBox(height: 14),
                  DottedRule(color: scheme.onSurface),
                  const SizedBox(height: 24),

                  RetroPanel(
                    title: 'CLASS SPEC',
                    trailing: 'DRAFT',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _rule(scheme),
                        _cell(
                          context,
                          'CLASS TITLE',
                          _RetroFieldInline(
                            controller: _title,
                            hint: 'e.g. Calculus crash course — limits',
                          ),
                        ),
                        _rule(scheme),
                        _cell(
                          context,
                          'SUBJECT',
                          _ChipRow(
                            options: _subjects,
                            selected: _subject,
                            selectedColor: scheme.primary, // blue for all
                            onTap: (s) => setState(() => _subject = s),
                          ),
                        ),
                        _rule(scheme),
                        _cell(
                          context,
                          'DAY',
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ChipRow(
                                options: _days,
                                selected: _day,
                                selectedColor: scheme.primary, // blue for all
                                onTap: (d) => setState(() => _day = d),
                              ),
                              const SizedBox(height: 10),
                              _weekIndicator(scheme),
                            ],
                          ),
                        ),
                        _rule(scheme),
                        // Two-per-row spec cells, hard vertical divider between.
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _cell(
                                  context,
                                  'START TIME',
                                  _TapValue(
                                      value: _timeLabel,
                                      icon: Icons.schedule,
                                      onTap: _pickTime),
                                ),
                              ),
                              _vrule(scheme),
                              Expanded(
                                child: _cell(
                                  context,
                                  'DURATION · MIN',
                                  _MiniStepper(
                                    value: _duration,
                                    onChanged: (v) => setState(
                                        () => _duration = v.clamp(15, 240)),
                                    step: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _rule(scheme),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _cell(
                                  context,
                                  'CAPACITY · SEATS',
                                  _MiniStepper(
                                    value: _capacity,
                                    onChanged: (v) => setState(
                                        () => _capacity = v.clamp(5, 200)),
                                    step: 5,
                                  ),
                                ),
                              ),
                              _vrule(scheme),
                              Expanded(
                                child: _cell(
                                  context,
                                  'PRICE · CR',
                                  _RetroFieldInline(
                                    controller: _price,
                                    hint: '120',
                                    digitsOnly: true,
                                    style: AppTheme.data(context,
                                        size: 15, weight: FontWeight.w700),
                                  ),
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
            // Bottom bar — price apart from the hard-edged PUBLISH block.
            Container(
              decoration: BoxDecoration(
                  border: Border(
                      top: BorderSide(color: scheme.onSurface, width: 1.5))),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PRICE / SEAT',
                          style: AppTheme.label(context, size: 9)),
                      Text('$_priceText CR',
                          style: AppTheme.data(context,
                              size: 22, weight: FontWeight.w700)),
                    ],
                  ),
                  const Spacer(),
                  Opacity(
                    opacity: hasTitle ? 1 : 0.4,
                    child: _PublishBlock(
                        accent: scheme.primary, onTap: _publish),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rule(ColorScheme scheme) =>
      Container(height: 1.5, color: scheme.onSurface);
  Widget _vrule(ColorScheme scheme) =>
      Container(width: 1.5, color: scheme.onSurface);

  /// Blue week-context tag + a plain-language note, so a day that has already
  /// passed this week clearly reads as next week's.
  Widget _weekIndicator(ColorScheme scheme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          color: scheme.primary,
          child: Text(_weekTag,
              style: AppTheme.label(context,
                  size: 8.5, weight: FontWeight.w700, color: scheme.surface)),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            _isToday
                ? 'Starts today'
                : (_nextWeek
                    ? '$_day has passed this week — starts next $_day'
                    : 'Coming up this week'),
            style: TextStyle(fontSize: 11.5, color: scheme.muted),
          ),
        ),
      ],
    );
  }

  /// A spec cell — mono micro-label over its control, matching the bento grid.
  Widget _cell(BuildContext context, String label, Widget child) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTheme.label(context, size: 8)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _inkTag(BuildContext context, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      color: scheme.onSurface,
      child: Text(text,
          style: AppTheme.label(context,
              size: 9.5, weight: FontWeight.w700, color: scheme.surface)),
    );
  }
}

/// Borderless text field — the enclosing spec cell provides the frame.
class _RetroFieldInline extends StatelessWidget {
  const _RetroFieldInline({
    required this.controller,
    this.hint,
    this.digitsOnly = false,
    this.style,
  });
  final TextEditingController controller;
  final String? hint;
  final bool digitsOnly;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      keyboardType: digitsOnly ? TextInputType.number : TextInputType.text,
      inputFormatters:
          digitsOnly ? [FilteringTextInputFormatter.digitsOnly] : null,
      style: style ??
          const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
      cursorColor: scheme.primary,
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        hintText: hint,
        hintStyle: TextStyle(
            color: scheme.muted, fontSize: 14, fontWeight: FontWeight.w400),
      ),
    );
  }
}

/// Tappable mono value + icon (e.g. the time picker) — borderless for a cell.
class _TapValue extends StatelessWidget {
  const _TapValue(
      {required this.value, required this.icon, required this.onTap});
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          Text(value,
              style: AppTheme.data(context, size: 15, weight: FontWeight.w700)),
          const Spacer(),
          Icon(icon, size: 17, color: scheme.muted),
        ],
      ),
    );
  }
}

/// Compact − value + stepper sized to sit inside a half-width spec cell.
class _MiniStepper extends StatelessWidget {
  const _MiniStepper({
    required this.value,
    required this.onChanged,
    required this.step,
  });
  final int value;
  final ValueChanged<int> onChanged;
  final int step;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _btn(scheme, Icons.remove, () => onChanged(value - step)),
        Expanded(
          child: Text('$value',
              textAlign: TextAlign.center,
              style: AppTheme.data(context, size: 15, weight: FontWeight.w700)),
        ),
        _btn(scheme, Icons.add, () => onChanged(value + step)),
      ],
    );
  }

  Widget _btn(ColorScheme scheme, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            border: Border.all(color: scheme.onSurface, width: 1.5)),
        child: Icon(icon, size: 16, color: scheme.onSurface),
      ),
    );
  }
}

/// A wrap of sharp selectable chips; the selected one fills with [selectedColor]
/// (blue by default), matching chips used across the app.
class _ChipRow extends StatelessWidget {
  const _ChipRow({
    required this.options,
    required this.selected,
    required this.onTap,
    required this.selectedColor,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onTap;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final o in options)
          GestureDetector(
            onTap: () => onTap(o),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: o == selected ? selectedColor : Colors.transparent,
                border: Border.all(color: scheme.onSurface, width: 1.5),
              ),
              child: Text(o.toUpperCase(),
                  style: AppTheme.label(context,
                      size: 9.5,
                      weight: FontWeight.w700,
                      color: o == selected ? scheme.surface : scheme.onSurface)),
            ),
          ),
      ],
    );
  }
}

/// Hard-edged PUBLISH block with an accent offset shadow — mirrors the detail
/// pages' CTA.
class _PublishBlock extends StatelessWidget {
  const _PublishBlock({required this.accent, required this.onTap});
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 4, bottom: 4),
        decoration: BoxDecoration(
            boxShadow: [BoxShadow(color: accent, offset: const Offset(4, 4))]),
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 26),
          alignment: Alignment.center,
          color: scheme.onSurface,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('PUBLISH',
                  style: AppTheme.data(context,
                      size: 14,
                      weight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: scheme.surface)),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward, size: 17, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
