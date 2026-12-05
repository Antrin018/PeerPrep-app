import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/motion.dart';
import '../widgets/print_mark.dart';
import '../widgets/style_kit.dart';
import 'student/shell.dart';
import 'tutor/shell.dart';

const _blue = Color(0xFF0085F0); // shadow / accent blue

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _page = PageController();
  int _step = 0;
  bool _isTutor = false;

  final _grade = <String>{};
  final _board = <String>{};
  final _subjects = <String>{};
  final _goals = <String>{};
  final _times = <String>{};
  double _budget = 150;
  double _experience = 2;

  static const _steps = 6;

  void _go(int step) {
    setState(() => _step = step);
    _page.animateToPage(step,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic);
  }

  void _finish() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => _isTutor ? const TutorShell() : const StudentShell()));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onQuestionStep = _step > 0 && _step < _steps - 1;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 52,
        leadingWidth: 92,
        leading: onQuestionStep
            ? Padding(
                padding: const EdgeInsets.only(left: 14),
                child: GestureDetector(
                  onTap: () => _go(_step - 1),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_back, size: 18),
                      const SizedBox(width: 5),
                      Text('BACK',
                          style: AppTheme.label(context,
                              size: 10.5, weight: FontWeight.w700)),
                    ],
                  ),
                ),
              )
            : null,
        title: onQuestionStep ? _progress(scheme) : null,
        centerTitle: true,
        actions: [
          if (onQuestionStep)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: () => _go(_steps - 1),
                child: Center(
                  child: Text('SKIP',
                      style: AppTheme.label(context,
                          size: 10.5, weight: FontWeight.w700)),
                ),
              ),
            ),
        ],
      ),
      body: PageView(
        controller: _page,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _welcome(scheme),
          _roleStep(scheme),
          _aboutStep(scheme),
          _subjectsStep(scheme),
          _preferencesStep(scheme),
          _done(scheme),
        ],
      ),
    );
  }

  /// Segmented step progress — filled squares for completed question steps.
  Widget _progress(ColorScheme scheme) {
    const q = _steps - 2; // 4 question steps
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= q; i++) ...[
          if (i > 1) const SizedBox(width: 5),
          Container(
            width: 20,
            height: 8,
            decoration: BoxDecoration(
              color: i <= _step ? scheme.onSurface : Colors.transparent,
              border: Border.all(color: scheme.onSurface, width: 1.5),
            ),
          ),
        ],
      ],
    );
  }

  // ── Step 0: welcome ──
  Widget _welcome(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Entrance(
            child: Row(
              children: [
                Text('PEERPREP',
                    style: AppTheme.label(context,
                        size: 12, weight: FontWeight.w700)),
                const Spacer(),
                Text('v1.0', style: AppTheme.label(context, size: 10)),
              ],
            ),
          ),
          Expanded(
            child: Entrance(
              index: 1,
              child: Center(
                child: SpecimenFrame(
                  padding: const EdgeInsets.fromLTRB(34, 30, 34, 26),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.fingerprint,
                          size: 150, color: scheme.onSurface),
                      const SizedBox(height: 14),
                      Text('SPECIMEN · NO TWO ALIKE',
                          style: AppTheme.label(context, size: 9.5)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Entrance(
              index: 2,
              child:
                  EditorialHeadline('Learning has\na fingerprint.', size: 42)),
          const SizedBox(height: 16),
          Entrance(
            index: 3,
            child: Text(
                'No two learners take the same path. Learn live from peers who just aced it — pay per class in credits, 1 credit = 1 rupee.',
                style:
                    TextStyle(fontSize: 15.5, height: 1.5, color: scheme.muted)),
          ),
          const SizedBox(height: 24),
          Entrance(index: 4, child: _blockButton('Get started', () => _go(1))),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ── Step 1: role ──
  Widget _roleStep(ColorScheme scheme) {
    Widget roleCard(String title, String body, IconData icon, bool tutor) {
      final selected = _isTutor == tutor;
      return GestureDetector(
        onTap: () => setState(() => _isTutor = tutor),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 15, 14, 15),
          decoration: BoxDecoration(
            color: selected ? _blue.withValues(alpha: 0.06) : null,
            border: Border.all(
                color: selected ? _blue : scheme.onSurface,
                width: selected ? 2 : 1.5),
          ),
          child: Row(
            children: [
              Icon(icon, size: 26, color: selected ? _blue : scheme.muted),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(body,
                        style: TextStyle(fontSize: 12.5, color: scheme.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: selected ? _blue : Colors.transparent,
                  border: Border.all(
                      color: selected ? _blue : scheme.onSurface, width: 1.5),
                ),
                child: selected
                    ? Icon(Icons.check, size: 13, color: scheme.surface)
                    : null,
              ),
            ],
          ),
        ),
      );
    }

    return _questionScaffold(
      title: 'How will you use PeerPrep?',
      next: 2,
      child: Column(
        children: [
          roleCard('Student', 'Attend live classes and book 1:1 sessions',
              Icons.school_outlined, false),
          const SizedBox(height: 12),
          roleCard('Tutor', 'Host classes, take sessions, earn credits',
              Icons.co_present_outlined, true),
        ],
      ),
    );
  }

  // ── Step 2: about you ──
  Widget _aboutStep(ColorScheme scheme) {
    return _questionScaffold(
      title: _isTutor ? 'Your teaching background' : 'Where are you now?',
      next: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _chipGroup(
              _isTutor ? 'You teach' : 'Grade / level',
              _isTutor
                  ? const [
                      'Class 9–10',
                      'Class 11–12',
                      'JEE',
                      'NEET',
                      'College'
                    ]
                  : const [
                      'Class 9',
                      'Class 10',
                      'Class 11',
                      'Class 12',
                      'College'
                    ],
              _grade),
          const SizedBox(height: 26),
          if (_isTutor)
            _sliderField('Years of experience', _experience, 0, 10, 10,
                '${_experience.round()} YR', (v) => _experience = v)
          else
            _chipGroup('Board / curriculum',
                const ['CBSE', 'ICSE', 'State board', 'IB', 'IGCSE'], _board),
        ],
      ),
    );
  }

  // ── Step 3: subjects & goals ──
  Widget _subjectsStep(ColorScheme scheme) {
    return _questionScaffold(
      title: _isTutor ? 'What do you teach?' : 'What are you here for?',
      next: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _chipGroup(
              'Subjects',
              const [
                'Mathematics',
                'Physics',
                'Chemistry',
                'Biology',
                'Computer Science',
                'English',
                'Economics',
              ],
              _subjects),
          if (!_isTutor) ...[
            const SizedBox(height: 26),
            _chipGroup(
                'Goals',
                const [
                  'Board exams',
                  'JEE',
                  'NEET',
                  'Olympiads',
                  'Stay ahead in school'
                ],
                _goals),
          ],
        ],
      ),
    );
  }

  // ── Step 4: preferences ──
  Widget _preferencesStep(ColorScheme scheme) {
    return _questionScaffold(
      title: 'Your preferences',
      next: 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _chipGroup(
              'Preferred class times',
              const [
                'Early morning',
                'After school',
                'Evening',
                'Late night',
                'Weekends'
              ],
              _times),
          const SizedBox(height: 26),
          _sliderField(
              _isTutor ? 'Your 1:1 rate (cr / hour)' : 'Budget per class (cr)',
              _budget,
              50,
              500,
              45,
              '${_budget.round()} CR',
              (v) => _budget = v),
        ],
      ),
    );
  }

  // ── Step 5: done ──
  Widget _done(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Entrance(
              child: Center(
                child: Builder(builder: (context) {
                  final seed = seedFrom(
                      '${_isTutor}_${_subjects.join()}_${_grade.join()}');
                  return SpecimenFrame(
                    padding: const EdgeInsets.fromLTRB(34, 30, 34, 26),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.fingerprint,
                            size: 130, color: scheme.onSurface),
                        const SizedBox(height: 14),
                        Text('PRINT ${printNo(seed)} · REGISTERED',
                            style: AppTheme.label(context, size: 9.5)),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Entrance(
              index: 1, child: EditorialHeadline("You're in.", size: 52)),
          const SizedBox(height: 14),
          Entrance(
            index: 2,
            child: Text(
                _isTutor
                    ? 'This print is yours — it grows with every class you teach. Set up your first one.'
                    : 'This print is yours — every class you take adds a ridge. Your first 100 credits are on us.',
                style:
                    TextStyle(fontSize: 15.5, height: 1.5, color: scheme.muted)),
          ),
          const SizedBox(height: 22),
          Entrance(
            index: 3,
            child: _blockButton(
                _isTutor ? 'Open my dashboard' : 'Start learning', _finish),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ── shared retro pieces ──

  Widget _questionScaffold(
      {required String title, required Widget child, required int next}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EditorialHeadline(title, size: 28),
          const SizedBox(height: 26),
          Expanded(child: SingleChildScrollView(child: child)),
          const SizedBox(height: 12),
          _blockButton('Continue', () => _go(next)),
        ],
      ),
    );
  }

  Widget _chipGroup(String label, List<String> options, Set<String> selected) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTheme.label(context)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in options)
              GestureDetector(
                onTap: () => setState(() =>
                    selected.contains(o) ? selected.remove(o) : selected.add(o)),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected.contains(o)
                        ? scheme.onSurface
                        : Colors.transparent,
                    border: Border.all(color: scheme.onSurface, width: 1.5),
                  ),
                  child: Text(o.toUpperCase(),
                      style: AppTheme.data(context,
                          size: 11.5,
                          weight: FontWeight.w600,
                          color: selected.contains(o)
                              ? scheme.surface
                              : scheme.onSurface)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _sliderField(String label, double value, double min, double max,
      int divisions, String display, ValueChanged<double> onChanged) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label.toUpperCase(), style: AppTheme.label(context)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration:
                  BoxDecoration(border: Border.all(color: _blue, width: 1.5)),
              child: Text(display,
                  style: AppTheme.data(context,
                      size: 12, weight: FontWeight.w700, color: _blue)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: scheme.onSurface,
            inactiveTrackColor: scheme.border,
            thumbColor: scheme.onSurface,
            trackHeight: 3,
            overlayColor: scheme.onSurface.withValues(alpha: 0.08),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: (v) => setState(() => onChanged(v)),
          ),
        ),
      ],
    );
  }

  /// Full-width hard-edged block button with a blue offset shadow.
  Widget _blockButton(String label, VoidCallback onTap) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 5, bottom: 5),
        decoration: const BoxDecoration(
            boxShadow: [BoxShadow(color: _blue, offset: Offset(5, 5))]),
        child: Container(
          width: double.infinity,
          height: 54,
          alignment: Alignment.center,
          color: scheme.onSurface,
          child: Text(label.toUpperCase(),
              style: AppTheme.data(context,
                  size: 15,
                  weight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: scheme.surface)),
        ),
      ),
    );
  }
}
