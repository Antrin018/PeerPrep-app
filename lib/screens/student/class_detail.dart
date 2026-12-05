import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/print_mark.dart';
import '../../widgets/retro_detail.dart';
import '../../widgets/style_kit.dart';
import '../booked.dart';

class ClassDetailScreen extends StatelessWidget {
  const ClassDetailScreen({super.key, required this.listing});

  final ClassListing listing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppTheme.subjectColor(scheme, listing.subject);
    final live = listing.liveInMin != null;
    final day = listing.when.split(',').first;
    final time = listing.when.split(', ').last;

    return RetroDetailPage(
      fileLabel: 'CLASS FILE ${printNo(seedFrom(listing.title))}',
      tag: listing.subject.toUpperCase(),
      accent: accent,
      rightTag: live
          ? RetroFillTag('LIVE IN ${listing.liveInMin} MIN',
              fill: const Color(0xFF5AC8FF))
          : null,
      title: listing.title,
      byline: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: scheme.card,
            backgroundImage: NetworkImage(listing.avatar),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(TextSpan(
              style: TextStyle(fontSize: 13.5, color: scheme.muted),
              children: [
                const TextSpan(text: 'taught by  '),
                TextSpan(
                    text: listing.tutor,
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: scheme.onSurface)),
              ],
            )),
          ),
          Text('★ 4.9',
              style: AppTheme.data(context, size: 13, weight: FontWeight.w700)),
        ],
      ),
      panelTitle: 'SESSION DETAILS',
      description:
          'A focused live session covering the full topic from first '
          'principles — solved board-pattern problems, live doubt clearing '
          'at the end, notes and recording afterwards.',
      specs: [
        (label: 'DATE', value: day, color: null, full: false),
        (label: 'STARTS', value: time, color: null, full: false),
        (
          label: 'DURATION',
          value: '${listing.minutes} MIN',
          color: null,
          full: false
        ),
        (
          label: 'LEVEL',
          value: listing.level.toUpperCase(),
          color: null,
          full: false
        ),
        (label: 'FORMAT', value: 'LIVE + REC', color: null, full: false),
        (
          label: 'SEATS LEFT',
          value: '${listing.seatsLeft}',
          color: listing.seatsLeft < 8 ? const Color(0xFF5AC8FF) : null,
          full: false,
        ),
      ],
      priceLabel: 'Price',
      priceValue: '${listing.price} CR',
      ctaLabel: 'Book seat',
      onCta: () async {
        final ok = await showRetroConfirm(
          context,
          title: 'Confirm booking',
          message:
              'Book your seat in "${listing.title}"?\n${listing.price} CR will be deducted from your wallet.',
          confirmLabel: 'Book seat',
          accent: accent,
        );
        if (ok && context.mounted) {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => BookedScreen(
                    headline: "You're\nbooked.",
                    title: listing.title,
                    detail:
                        '${listing.when} · ${listing.minutes} min · ${listing.tutor}',
                    cost: listing.price,
                  )));
        }
      },
    );
  }
}
