import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Outlined (style 3) form — request a class on a topic.
class RequestClassScreen extends StatefulWidget {
  const RequestClassScreen({super.key});

  @override
  State<RequestClassScreen> createState() => _RequestClassScreenState();
}

class _RequestClassScreenState extends State<RequestClassScreen> {
  String _subject = 'Mathematics';
  String _time = 'Evening';
  double _budget = 120;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    TextStyle label() => AppTheme.label(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Request a class')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Tell tutors what you need — anyone qualified can pick it up.',
              style: TextStyle(fontSize: 14, color: scheme.muted)),
          const SizedBox(height: 20),
          Text('TOPIC', style: label()),
          const SizedBox(height: 8),
          const TextField(
              decoration:
                  InputDecoration(hintText: 'e.g. Integration by parts')),
          const SizedBox(height: 16),
          Text('DESCRIPTION', style: label()),
          const SizedBox(height: 8),
          const TextField(
            maxLines: 4,
            decoration: InputDecoration(
                hintText: 'What should the class cover? What have you tried?'),
          ),
          const SizedBox(height: 16),
          Text('SUBJECT', style: label()),
          const SizedBox(height: 8),
          _dropdown(
              _subject,
              const ['Mathematics', 'Physics', 'Chemistry', 'Biology', 'Computer Science', 'English'],
              (v) => setState(() => _subject = v)),
          const SizedBox(height: 16),
          Text('PREFERRED TIME', style: label()),
          const SizedBox(height: 8),
          _dropdown(
              _time,
              const ['Early morning', 'After school', 'Evening', 'Late night', 'Weekend'],
              (v) => setState(() => _time = v)),
          const SizedBox(height: 20),
          Text('BUDGET — ${_budget.round()} CREDITS', style: label()),
          Slider(
            value: _budget,
            min: 50,
            max: 500,
            divisions: 45,
            label: '${_budget.round()} cr',
            onChanged: (v) => setState(() => _budget = v),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Request posted — tutors will respond soon')));
              Navigator.of(context).pop();
            },
            child: const Text('Post request'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _dropdown(
      String value, List<String> options, ValueChanged<String> onChanged) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.card,
        border: Border.all(color: scheme.border),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: scheme.card,
          items: [
            for (final o in options)
              DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (v) => onChanged(v!),
        ),
      ),
    );
  }
}
