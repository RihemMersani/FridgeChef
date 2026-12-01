import 'package:flutter/material.dart';

import 'discover_recipes_screen.dart';

/// Navigateur autonome de l'onglet Découvrir.
/// Son historique reste conservé lors du changement d'onglet
/// grâce à l'IndexedStack de HomeScreen.
class DiscoverNestedTab extends StatefulWidget {
  const DiscoverNestedTab({super.key});

  @override
  State<DiscoverNestedTab> createState() => _DiscoverNestedTabState();
}

class _DiscoverNestedTabState extends State<DiscoverNestedTab> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: _navigatorKey,
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const DiscoverRecipesScreen(),
      ),
    );
  }
}
