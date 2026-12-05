import 'package:flutter/material.dart';
import '../../data/mock/mock_data.dart';
import '../../main.dart';
import '../../theme/app_theme.dart';
import '../../widgets/style_kit.dart';
import '../tutor/shell.dart';
import 'shell.dart';

/// Retro settings screen — identity block + panels, shared by both roles.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.isTutor});

  final bool isTutor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = isTutor ? 'Ananya Iyer' : 'Aarav Malhotra';
    final role =
        isTutor ? 'TUTOR · MATHEMATICS' : 'STUDENT · CLASS 12 · CBSE';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            ScreenHeader(isTutor ? 'Ananya.' : 'Aarav.', eyebrow: 'Profile'),
            // Identity block.
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(
                  border: Border.all(color: scheme.onSurface, width: 1.5)),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.card,
                    backgroundImage: NetworkImage(avatar(isTutor ? 47 : 21)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(role, style: AppTheme.label(context, size: 9.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(Icons.fingerprint, size: 40, color: scheme.onSurface),
                ],
              ),
            ),
            const SizedBox(height: 20),
            RetroPanel(
              title: 'ACCOUNT',
              child: Column(
                children: const [
                  OutlinedListRow(
                      title: 'Edit profile',
                      trailing: Icon(Icons.chevron_right, size: 20)),
                  Divider(height: 1),
                  OutlinedListRow(
                      title: 'Notification settings',
                      trailing: Icon(Icons.chevron_right, size: 20)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RetroPanel(
              title: 'PREFERENCES',
              child: Column(
                children: [
                  OutlinedListRow(
                    title: 'Dark mode',
                    trailing: ValueListenableBuilder(
                      valueListenable: themeMode,
                      builder: (_, mode, _) => Switch(
                        value: mode == ThemeMode.dark,
                        onChanged: (on) => themeMode.value =
                            on ? ThemeMode.dark : ThemeMode.light,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  OutlinedListRow(
                      title: isTutor ? 'Payout details' : 'Payment methods',
                      trailing: const Icon(Icons.chevron_right, size: 20)),
                  const Divider(height: 1),
                  const OutlinedListRow(
                      title: 'Subjects & goals',
                      trailing: Icon(Icons.chevron_right, size: 20)),
                  const Divider(height: 1),
                  const OutlinedListRow(
                      title: 'Preferred class times',
                      trailing: Icon(Icons.chevron_right, size: 20)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RetroPanel(
              title: 'MODE',
              child: OutlinedListRow(
                title: isTutor ? 'Switch to student mode' : 'Switch to tutor mode',
                subtitle: isTutor
                    ? 'Browse and book classes yourself'
                    : 'Host classes and earn credits',
                trailing:
                    Icon(Icons.swap_horiz, size: 20, color: scheme.primary),
                onTap: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                        builder: (_) =>
                            isTutor ? const StudentShell() : const TutorShell())),
              ),
            ),
            const SizedBox(height: 24),
            // Log out — outlined block button.
            GestureDetector(
              onTap: () {},
              child: Container(
                width: double.infinity,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: Border.all(color: scheme.onSurface, width: 1.5)),
                child: Text('LOG OUT',
                    style: AppTheme.data(context,
                        size: 14,
                        weight: FontWeight.w700,
                        letterSpacing: 1.2)),
              ),
            ),
            const SizedBox(height: 16),
            Center(
                child: Text('Learning has a fingerprint.',
                    style: AppTheme.motto(context))),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
