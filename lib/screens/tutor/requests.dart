import 'package:flutter/material.dart';
import '../../data/mock/mock_data.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/motion.dart';
import '../../widgets/style_kit.dart';

const _brightBlue = Color(0xFF5AC8FF);

/// Incoming 1:1 requests — retro request cards with accept / decline.
/// Accepting keeps the card (stamped as accepted); declining removes it.
class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  late final List<SessionRequest> _requests = [...sessionRequests];
  final Set<SessionRequest> _accepted = {};

  int get _waiting =>
      _requests.where((r) => !_accepted.contains(r)).length;

  void _accept(SessionRequest r) {
    setState(() => _accepted.add(r)); // stays in the list, now stamped
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Accepted — ${r.student} has been notified')));
  }

  void _decline(SessionRequest r) {
    setState(() {
      _requests.remove(r);
      _accepted.remove(r);
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Declined ${r.student}\'s request')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Entrance(
              child: ScreenHeader('Requests.',
                  eyebrow: 'Incoming 1:1s',
                  trailing: Text('$_waiting WAITING',
                      style: AppTheme.label(context,
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: _brightBlue))),
            ),
            if (_requests.isEmpty)
              SizedBox(
                height: 220,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox_outlined, size: 28, color: scheme.muted),
                    const SizedBox(height: 10),
                    Text('NO PENDING REQUESTS',
                        style: AppTheme.label(context, size: 10.5)),
                  ],
                ),
              )
            else
              for (final (i, r) in _requests.indexed)
                Entrance(
                  index: i + 1,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _RequestCard(
                      request: r,
                      accepted: _accepted.contains(r),
                      onAccept: () => _accept(r),
                      onDecline: () => _decline(r),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// One request — sharp bordered card: student, offer, topic, actions.
/// Once accepted the strip turns blue and a blue offset shadow "stamps" it.
class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.accepted,
    required this.onAccept,
    required this.onDecline,
  });
  final SessionRequest request;
  final bool accepted;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = request;

    final card = Container(
      decoration: BoxDecoration(
        // Opaque body so the blue offset shadow shows only at the edge,
        // not bleeding through the whole card.
        color: accepted ? scheme.surface : null,
        border: Border.all(color: scheme.onSurface, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Ink strip: student + offer.
          Container(
            color: scheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              children: [
                if (accepted) ...[
                  Icon(Icons.check, size: 13, color: scheme.surface),
                  const SizedBox(width: 6),
                ],
                Text(r.student.toUpperCase(),
                    style: AppTheme.label(context,
                        size: 9.5,
                        weight: FontWeight.w700,
                        color: scheme.surface)),
                const Spacer(),
                Text('${r.offer} CR',
                    style: AppTheme.data(context,
                        size: 11,
                        weight: FontWeight.w700,
                        color: _brightBlue)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                        radius: 15,
                        backgroundColor: scheme.card,
                        backgroundImage: NetworkImage(r.avatar)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(r.topic,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${r.when.toUpperCase()} · ${r.minutes} MIN',
                    style: AppTheme.data(context,
                        size: 11, weight: FontWeight.w600)),
                if (r.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('“${r.note}”',
                      style: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          fontStyle: FontStyle.italic,
                          color: scheme.muted)),
                ],
                const SizedBox(height: 14),
                if (accepted)
                  _acceptedBar(context, scheme, r)
                else
                  Row(
                    children: [
                      Expanded(
                        child: RetroButton('Decline',
                            filled: false, height: 44, onTap: onDecline),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RetroButton('Accept',
                            height: 44,
                            shadowColor: scheme.primary,
                            onTap: onAccept),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    // Accepted cards get a hard blue offset shadow — the "approved" stamp.
    if (!accepted) return card;
    return Container(
      margin: const EdgeInsets.only(right: 4, bottom: 4),
      decoration: BoxDecoration(boxShadow: [
        BoxShadow(color: scheme.primary, offset: const Offset(4, 4))
      ]),
      child: card,
    );
  }

  Widget _acceptedBar(BuildContext context, ColorScheme scheme, SessionRequest r) {
    return Container(
      height: 44,
      alignment: Alignment.center,
      color: scheme.onSurface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_available, size: 16, color: scheme.surface),
          const SizedBox(width: 8),
          Text('ACCEPTED · ${r.student.split(' ').first.toUpperCase()} NOTIFIED',
              style: AppTheme.data(context,
                  size: 11.5,
                  weight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: scheme.surface)),
        ],
      ),
    );
  }
}
