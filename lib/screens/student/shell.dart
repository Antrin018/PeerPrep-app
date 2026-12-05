import 'package:flutter/material.dart';
import '../../widgets/dock.dart';
import 'explore.dart';
import 'home.dart';
import 'profile.dart';
import 'tutors.dart';
import 'wallet.dart';

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _tab = 0;
  int _walletOpens = 0; // bumps the wallet's fingerprint shake on each visit

  @override
  Widget build(BuildContext context) {
    return NavShell(
      index: _tab,
      onTap: (i) => setState(() {
        if (i == 3 && _tab != 3) _walletOpens++;
        _tab = i;
      }),
      items: const [
        (icon: Icons.home_outlined, active: Icons.home, label: 'Home'),
        (icon: Icons.explore_outlined, active: Icons.explore, label: 'Classes'),
        (icon: Icons.people_outline, active: Icons.people, label: 'Tutors'),
        (
          icon: Icons.account_balance_wallet_outlined,
          active: Icons.account_balance_wallet,
          label: 'Wallet'
        ),
        (icon: Icons.person_outline, active: Icons.person, label: 'Profile'),
      ],
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(onGoToTab: (i) => setState(() => _tab = i)),
          const ExploreScreen(),
          const TutorsScreen(),
          WalletScreen(openToken: _walletOpens),
          const ProfileScreen(isTutor: false),
        ],
      ),
    );
  }
}
