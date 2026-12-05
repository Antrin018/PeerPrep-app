import 'package:flutter/material.dart';
import '../models/models.dart';
import '../screens/student/class_detail.dart';
import '../theme/app_theme.dart';

/// Timetable ledger row — the clock anchors the left in mono, a subject-
/// tinted ridge bar separates it from the content, price stacks as
/// value / unit on the right. Time is the structure, not decoration.
class ClassRow extends StatelessWidget {
  const ClassRow({super.key, required this.listing});

  final ClassListing listing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = AppTheme.subjectColor(scheme, listing.subject);
    final time = listing.when.split(', ').last; // '6:00 PM'
    final clock = time.split(' ').first;
    final meridiem = time.split(' ').last;
    final live = listing.liveInMin != null;
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ClassDetailScreen(listing: listing))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 54,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(clock,
                        maxLines: 1,
                        style: AppTheme.data(context,
                            size: 16,
                            weight: FontWeight.w700,
                            color: live ? scheme.highlight : null)),
                    Text(meridiem,
                        style: AppTheme.label(context, size: 9.5)),
                  ],
                ),
              ),
              // The subject's ridge — one line of the print, tinted.
              Container(
                width: 2.5,
                margin: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(listing.title,
                        style: const TextStyle(
                            fontSize: 15.5, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text('${listing.tutor} · ★ 4.9',
                        style: TextStyle(fontSize: 13, color: scheme.muted)),
                    const SizedBox(height: 5),
                    if (live)
                      Text('LIVE IN ${listing.liveInMin} MIN',
                          style: AppTheme.label(context,
                              size: 10,
                              color: scheme.highlight,
                              weight: FontWeight.w700))
                    else
                      Text.rich(TextSpan(
                        style: AppTheme.label(context, size: 10),
                        children: [
                          TextSpan(text: '${listing.minutes} MIN · '),
                          TextSpan(
                            text: '${listing.seatsLeft} SEATS',
                            style: listing.seatsLeft < 8
                                ? AppTheme.label(context,
                                    size: 10,
                                    color: const Color(0xFF5AC8FF),
                                    weight: FontWeight.w700)
                                : null,
                          ),
                        ],
                      )),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${listing.price}',
                      style: AppTheme.data(context,
                          size: 16,
                          weight: FontWeight.w700,
                          color: scheme.primary)),
                  Text('CR', style: AppTheme.label(context, size: 9)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
