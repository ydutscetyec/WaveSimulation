import 'package:flutter/material.dart';

import '../theme/wave_theme.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/motion.dart';
import 'challenge_screen.dart';
import 'concepts_screen.dart';
import 'dashboard_screen.dart';
import 'experiments/experiments_screen.dart';

/// The app shell: four tabs behind one floating nav.
///
/// The tabs are kept alive in an IndexedStack rather than rebuilt on each
/// switch, so a half-finished quiz or a scrolled experiment list survives a
/// trip to the dashboard and back.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String route = '/';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const List<NavDest> _dests = [
    NavDest(Icons.dashboard_rounded, 'HOME'),
    NavDest(Icons.science_rounded, 'LAB'),
    NavDest(Icons.menu_book_rounded, 'LEARN'),
    NavDest(Icons.emoji_events_rounded, 'QUIZ'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final mq = MediaQuery.of(context);

    // The nav floats over the content, so every tab is told it has more
    // bottom inset than it really does. LabScaffold's SafeArea picks this up
    // and no screen ends up with its last card under the nav pill.
    final inset = mq.copyWith(
      padding: mq.padding.copyWith(bottom: mq.padding.bottom + 78),
    );

    return Scaffold(
      backgroundColor: c.bg,
      extendBody: true,
      body: Stack(
        children: [
          if (_tab == 0)
            const Positioned.fill(child: OceanBackdrop(opacity: 0.6)),
          SafeArea(
            bottom: false,
            child: MediaQuery(
              data: inset,
              child: IndexedStack(
                index: _tab,
                children: const [
                  DashboardScreen(),
                  ExperimentsScreen(),
                  ConceptsScreen(),
                  ChallengeScreen(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: WaveBottomNav(
        destinations: _dests,
        index: _tab,
        onSelect: (i) => setState(() => _tab = i),
      ),
    );
  }
}
