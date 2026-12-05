import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/mock/mock_data.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/print_mark.dart';
import '../../widgets/retro_detail.dart';
import '../../widgets/style_kit.dart';
import '../booked.dart';

/// Tutor directory — a fixed retro search + subject-filter toolbar above a
/// self-scrolling "select a tutor" card grid. Each card is a subject-tinted
/// badge with a hard offset shadow; the fingerprint marks a verified tutor.
class TutorsScreen extends StatefulWidget {
  const TutorsScreen({super.key});

  @override
  State<TutorsScreen> createState() => _TutorsScreenState();
}

class _TutorsScreenState extends State<TutorsScreen> {
  final _search = TextEditingController();
  String _query = '';
  String? _filter; // null = All

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<String> get _subjects {
    final out = <String>['All'];
    for (final t in tutors) {
      if (!out.contains(t.subject)) out.add(t.subject);
    }
    return out;
  }

  List<Tutor> get _filtered {
    final q = _query.trim().toLowerCase();
    return tutors.where((t) {
      final byQuery = q.isEmpty ||
          t.name.toLowerCase().contains(q) ||
          t.subject.toLowerCase().contains(q) ||
          t.tagline.toLowerCase().contains(q);
      final bySubject = _filter == null || t.subject == _filter;
      return byQuery && bySubject;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filtered = _filtered;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: ScreenHeader('Tutors.', eyebrow: 'Learn from peers'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _searchBar(scheme),
            ),
            const SizedBox(height: 12),
            // Subject filter — horizontally scrollable retro toggles.
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _subjects.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final s = _subjects[i];
                  final selected =
                      (s == 'All' && _filter == null) || _filter == s;
                  return _FilterChip(
                    label: s,
                    selected: selected,
                    onTap: () =>
                        setState(() => _filter = s == 'All' ? null : s),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text('NO TUTORS FOUND',
                          style: AppTheme.label(context, size: 11)))
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 232,
                      ),
                      itemBuilder: (context, i) => _TutorCard(tutor: filtered[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchBar(ColorScheme scheme) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration:
          BoxDecoration(border: Border.all(color: scheme.onSurface, width: 1.5)),
      child: Row(
        children: [
          Icon(Icons.search, size: 18, color: scheme.muted),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
              cursorColor: scheme.primary,
              style: AppTheme.data(context, size: 13.5, weight: FontWeight.w600),
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: 'SEARCH TUTORS',
                hintStyle: AppTheme.label(context, size: 10.5),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() {
                _search.clear();
                _query = '';
              }),
              child: Icon(Icons.close, size: 16, color: scheme.muted),
            ),
        ],
      ),
    );
  }
}

/// Square retro filter toggle — selected inverts to solid ink.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? scheme.onSurface : Colors.transparent,
          border: Border.all(color: scheme.onSurface, width: 1.5),
        ),
        child: Text(label.toUpperCase(),
            style: AppTheme.label(context,
                size: 9,
                weight: FontWeight.w700,
                color: selected ? scheme.surface : scheme.onSurface)),
      ),
    );
  }
}

/// A single retro tutor card — the photo fills the whole block; a scrim
/// overlay carries the details (subject, name, rating). Hard offset shadow
/// in the subject accent; the fingerprint marks a verified tutor.
class _TutorCard extends StatelessWidget {
  const _TutorCard({required this.tutor});
  final Tutor tutor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = tutor;
    final accent = AppTheme.subjectColor(scheme, t.subject);

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => TutorDetailScreen(tutor: t))),
      child: Container(
        margin: const EdgeInsets.only(right: 4, bottom: 4),
        decoration: BoxDecoration(
            boxShadow: [BoxShadow(color: accent, offset: const Offset(4, 4))]),
        child: Container(
          decoration:
              BoxDecoration(border: Border.all(color: scheme.onSurface, width: 1.5)),
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Full-bleed photo.
                Image.network(
                  t.avatar,
                  fit: BoxFit.cover,
                  loadingBuilder: (_, child, progress) =>
                      progress == null ? child : ColoredBox(color: scheme.card),
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: scheme.card,
                    child: Icon(Icons.person, size: 40, color: scheme.muted),
                  ),
                ),
                // Top scrim so the id/fingerprint read on the photo.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.45),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                // Details on a solid inverted band — an accent top edge
                // separates it from the photo.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
                    decoration: BoxDecoration(
                      color: scheme.onSurface,
                      border: Border(
                          top: BorderSide(color: accent, width: 2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.subject.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.label(context,
                                size: 8,
                                weight: FontWeight.w700,
                                color: accent)),
                        const SizedBox(height: 2),
                        Text(t.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: scheme.surface)),
                      ],
                    ),
                  ),
                ),
                // Top row — id + verified fingerprint (kept as before).
                Positioned(
                  top: 8,
                  left: 10,
                  right: 10,
                  child: Row(
                    children: [
                      Text('★ ${t.rating}',
                          style: AppTheme.data(context,
                              size: 12,
                              weight: FontWeight.w700,
                              color: Colors.white)),
                      const Spacer(),
                      // Fingerprint only on verified tutors.
                      if (t.verified)
                        Tooltip(
                          message: 'Verified by PeerPrep',
                          child: Icon(Icons.fingerprint,
                              size: 18, color: accent),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TutorDetailScreen extends StatelessWidget {
  const TutorDetailScreen({super.key, required this.tutor});

  final Tutor tutor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = tutor;
    final accent = AppTheme.subjectColor(scheme, t.subject);

    return RetroDetailPage(
      fileLabel: 'TUTOR FILE ${printNo(seedFrom(t.name))}',
      // Verified / not-verified badge in the ink tag.
      leftTag: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        color: scheme.onSurface,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FingerprintMark(
                verified: t.verified, size: 14, color: scheme.surface),
            const SizedBox(width: 5),
            Text(t.verified ? 'VERIFIED' : 'NOT VERIFIED',
                style: AppTheme.label(context,
                    size: 9.5, weight: FontWeight.w700, color: scheme.surface)),
          ],
        ),
      ),
      accent: accent,
      rightTag: RetroFillTag('★ ${t.rating}', fill: accent),
      title: t.name,
      // Avatar moves up beside the name.
      titleAside: CircleAvatar(
        radius: 28,
        backgroundColor: scheme.card,
        backgroundImage: NetworkImage(t.avatar),
      ),
      // The quote sits below the dotted rule, centered — acts as the byline.
      byline: Center(
        child: Text('“${t.quote}”',
            textAlign: TextAlign.center,
            style: AppTheme.motto(context, size: 15)
                .copyWith(color: scheme.onSurface)),
      ),
      panelTitle: 'TUTOR PROFILE',
      description:
          "A peer tutor who's been exactly where you are. Sessions are 1:1 "
          'and live, shaped around what you\'re stuck on — with notes and a '
          'recording after every one.',
      specs: [
        (label: 'RATING', value: '★ ${t.rating}', color: null, full: false),
        (label: 'SESSIONS', value: '${t.sessions}', color: null, full: false),
        (
          label: 'TEACHES',
          value: t.subjects.map((s) => s.toUpperCase()).join('  ·  '),
          color: null,
          full: true,
        ),
        (label: '1:1 RATE', value: '${t.rate} CR/HR', color: null, full: false),
        (
          label: 'PREFERRED TIME',
          value: t.preferredTime.toUpperCase(),
          color: null,
          full: false
        ),
      ],
      priceLabel: '1:1 rate',
      priceValue: '${t.rate} CR/HR',
      ctaLabel: 'Book 1:1',
      onCta: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => BookSessionScreen(tutor: t))),
      // Education roadmap lives inside the profile panel.
      panelExtra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('EDUCATION',
              style: AppTheme.label(context, weight: FontWeight.w700)),
          const SizedBox(height: 12),
          _Roadmap(steps: t.education),
        ],
      ),
      extra: [
        const SizedBox(height: 24),
        Text('RECENT REVIEWS',
            style: AppTheme.label(context, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        const _Review(
            quote: '“Explained in 40 minutes what school couldn\'t in a month.”',
            who: 'Ishaan · 2 days ago'),
        const Divider(),
        const _Review(
            quote: '“Patient, structured, worth every credit.”',
            who: 'Meera · 1 week ago'),
      ],
    );
  }
}

/// Fingerprint icon — a diagonal slash across it when not verified.
class _FingerprintMark extends StatelessWidget {
  const _FingerprintMark(
      {required this.verified, required this.size, required this.color});
  final bool verified;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fp = Icon(Icons.fingerprint, size: size, color: color);
    if (verified) return fp;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          fp,
          Transform.rotate(
            angle: -0.7,
            child: Container(width: size * 1.15, height: 1.8, color: color),
          ),
        ],
      ),
    );
  }
}

/// Education as a retro roadmap — square nodes on a connected rail.
class _Roadmap extends StatelessWidget {
  const _Roadmap({required this.steps});
  final List<({String period, String detail})> steps;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final (i, s) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Rail: node + connector. Newest (last) node is sky-blue.
                SizedBox(
                  width: 12,
                  child: Column(
                    children: [
                      Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          // ponytail: one-off bright sky blue for the newest
                          // node; promote to the theme if reused.
                          color: i == steps.length - 1
                              ? const Color(0xFF5AC8FF)
                              : scheme.surface,
                          border:
                              Border.all(color: scheme.onSurface, width: 1.5),
                        ),
                      ),
                      if (i != steps.length - 1)
                        Expanded(
                          child: Container(
                              width: 1.5, color: scheme.onSurface),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        bottom: i == steps.length - 1 ? 0 : 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.period,
                            style: AppTheme.label(context, size: 9)),
                        const SizedBox(height: 2),
                        Text(s.detail,
                            style: AppTheme.data(context,
                                size: 13, weight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({required this.quote, required this.who});

  final String quote, who;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(quote,
              style: AppTheme.motto(context, size: 15)
                  .copyWith(color: scheme.onSurface)),
          const SizedBox(height: 4),
          Text(who, style: TextStyle(fontSize: 12, color: scheme.muted)),
        ],
      ),
    );
  }
}

/// 1:1 booking form — kept simple; confirms into the editorial stamp screen.
class BookSessionScreen extends StatefulWidget {
  const BookSessionScreen({super.key, required this.tutor});

  final Tutor tutor;

  @override
  State<BookSessionScreen> createState() => _BookSessionScreenState();
}

class _BookSessionScreenState extends State<BookSessionScreen> {
  static const _wd = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  static const _mon = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', //
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
  ];

  late DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 17, minute: 0);
  final _duration = TextEditingController(text: '60');

  /// Effective minutes — floored at the 10-min minimum.
  int get _minutes {
    final v = int.tryParse(_duration.text) ?? 0;
    return v < 10 ? 10 : v;
  }

  @override
  void dispose() {
    _duration.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime d) => '${_wd[d.weekday - 1]} ${d.day} ${_mon[d.month - 1]}';
  String _fmtTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final ap = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:${t.minute.toString().padLeft(2, '0')} $ap';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 90)),
      builder: _retroPicker,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
        context: context, initialTime: _time, builder: _retroPicker);
    if (picked != null) setState(() => _time = picked);
  }

  /// Sharp, monochrome theme for the native date/time pickers.
  Widget _retroPicker(BuildContext context, Widget? child) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
        side: BorderSide(color: scheme.onSurface, width: 1.5));
    return Theme(
      data: Theme.of(context).copyWith(
        // selection = ink, so the picker reads black-and-white.
        colorScheme:
            scheme.copyWith(primary: scheme.onSurface, onPrimary: scheme.surface),
        datePickerTheme: DatePickerThemeData(shape: shape),
        timePickerTheme: TimePickerThemeData(shape: shape),
        dialogTheme: DialogThemeData(shape: shape),
      ),
      child: child!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = widget.tutor;
    final accent = AppTheme.subjectColor(scheme, t.subject);
    final cost = (t.rate * _minutes / 60).round();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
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
                  Text('1:1 SESSION',
                      style: AppTheme.label(context, size: 9.5)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  // Ink banner nameplate.
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
                    color: scheme.onSurface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Book a 1:1 with ${t.name}',
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.data(context,
                                size: 18,
                                weight: FontWeight.w700,
                                color: scheme.surface)),
                        const SizedBox(height: 10),
                        Text.rich(
                          textAlign: TextAlign.center,
                          TextSpan(
                            style: AppTheme.data(context,
                                size: 11,
                                weight: FontWeight.w700,
                                color: scheme.surface),
                            children: [
                              TextSpan(text: t.subject.toUpperCase()),
                              const TextSpan(text: '   ·   '),
                              TextSpan(
                                  text: '${t.rate} CR/HR',
                                  style: const TextStyle(
                                      color: Color(0xFF5AC8FF))),
                              const TextSpan(text: '   ·   '),
                              TextSpan(text: '★ ${t.rating}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _fieldSelector('DATE', _fmtDate(_date),
                      Icons.calendar_today_outlined, _pickDate),
                  const SizedBox(height: 18),
                  _fieldSelector('TIME', _fmtTime(_time),
                      Icons.schedule_outlined, _pickTime),
                  const SizedBox(height: 18),
                  _durationField(),
                  const SizedBox(height: 22),
                  Text('WHAT DO YOU NEED HELP WITH?',
                      style: AppTheme.label(context)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                        border: Border.all(
                            color: scheme.onSurface, width: 1.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: const TextField(
                      maxLines: 3,
                      decoration: InputDecoration(
                        isCollapsed: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                        hintText: 'Topic, chapter, specific doubts…',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Bottom bar — total apart from confirm.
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
                      Text('TOTAL',
                          style: AppTheme.label(context, size: 9)),
                      Text('$cost CR',
                          style: AppTheme.data(context,
                              size: 22, weight: FontWeight.w700)),
                    ],
                  ),
                  const Spacer(),
                  _confirmButton(scheme, accent, cost),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _confirmButton(ColorScheme scheme, Color accent, int cost) {
    return GestureDetector(
      onTap: () async {
        final ok = await showRetroConfirm(
          context,
          title: 'Confirm session',
          message:
              'Book a 1:1 with ${widget.tutor.name} on ${_fmtDate(_date)} at ${_fmtTime(_time)}?\n$cost CR will be deducted from your wallet.',
          confirmLabel: 'Confirm',
          accent: accent,
        );
        if (ok && mounted) {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => BookedScreen(
                    headline: 'Session\nconfirmed.',
                    title: '1:1 with ${widget.tutor.name}',
                    detail:
                        '${_fmtDate(_date)}, ${_fmtTime(_time)} · $_minutes min',
                    cost: cost,
                  )));
        }
      },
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
              Text('CONFIRM',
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

  /// A tappable retro field — label above, value + icon in a bordered box.
  Widget _fieldSelector(
      String label, String value, IconData icon, VoidCallback onTap) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.label(context)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
                border: Border.all(color: scheme.onSurface, width: 1.5)),
            child: Row(
              children: [
                Text(value,
                    style: AppTheme.data(context,
                        size: 14, weight: FontWeight.w700)),
                const Spacer(),
                Icon(icon, size: 18, color: scheme.muted),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Duration as a numeric field — floored at 10 min (see [_minutes]).
  Widget _durationField() {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('DURATION', style: AppTheme.label(context)),
            const Spacer(),
            Text('MIN. 10 MIN',
                style: AppTheme.label(context, size: 8, color: scheme.muted)),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
              border: Border.all(color: scheme.onSurface, width: 1.5)),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _duration,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  onChanged: (_) => setState(() {}),
                  style: AppTheme.data(context, size: 14, weight: FontWeight.w700),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: '60',
                  ),
                ),
              ),
              Text('MIN', style: AppTheme.label(context, size: 11)),
            ],
          ),
        ),
      ],
    );
  }

}
