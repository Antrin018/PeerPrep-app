import 'package:flutter/material.dart';
import '../../widgets/dock.dart';
import '../student/profile.dart';
import 'dashboard.dart';
import 'my_classes.dart';
import 'requests.dart';

class TutorShell extends StatefulWidget {
  const TutorShell({super.key});

  @override
  State<TutorShell> createState() => _TutorShellState();
}

class _TutorShellState extends State<TutorShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return NavShell(
      index: _tab,
      onTap: (i) => setState(() => _tab = i),
      items: const [
        (icon: Icons.dashboard_outlined, active: Icons.dashboard, label: 'Studio'),
        (icon: Icons.class_outlined, active: Icons.class_, label: 'My classes'),
        (icon: Icons.inbox_outlined, active: Icons.inbox, label: 'Requests'),
        (icon: Icons.person_outline, active: Icons.person, label: 'Profile'),
      ],
      body: IndexedStack(
        index: _tab,
        children: const [
          DashboardScreen(),
          MyClassesScreen(),
          RequestsScreen(),
          ProfileScreen(isTutor: true),
        ],
      ),
    );
  }
}
