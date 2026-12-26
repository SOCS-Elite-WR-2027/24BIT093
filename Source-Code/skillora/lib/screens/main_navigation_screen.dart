import 'package:flutter/material.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../utilities/responsive.dart';
import 'directory_screen.dart';
import 'home_screen.dart';
import 'members_screen.dart';
import 'profile_screen.dart';
import 'requests_screen.dart';

/// Responsive app shell: bottom NavigationBar on Android phones and
/// a clean NavigationRail on wide tablets/landscape screens.
class MainNavigationScreen extends StatefulWidget {
  final SkilloraController controller;

  const MainNavigationScreen({super.key, required this.controller});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  void _openTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book_rounded),
      label: 'Directory',
    ),
    NavigationDestination(
      icon: Icon(Icons.assignment_outlined),
      selectedIcon: Icon(Icons.assignment_rounded),
      label: 'Requests',
    ),
    NavigationDestination(
      icon: Icon(Icons.people_outline),
      selectedIcon: Icon(Icons.people_rounded),
      label: 'Members',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = Responsive.isWide(context);
    final pages = [
      HomeScreen(controller: widget.controller, onSelectTab: _openTab),
      DirectoryScreen(controller: widget.controller),
      RequestsScreen(controller: widget.controller),
      MembersScreen(controller: widget.controller),
      ProfileScreen(controller: widget.controller),
    ];

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final content = IndexedStack(index: _selectedIndex, children: pages);

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _openTab,
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 16),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: AppDecorations.heroGradient,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(Icons.hub_rounded, color: AppColors.white, size: 22),
                    ),
                  ),
                  destinations: _destinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: d.icon,
                          selectedIcon: d.selectedIcon,
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: content),
              ],
            ),
          );
        }

        return Scaffold(
          body: content,
          bottomNavigationBar: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.dividerGrey, width: 1)),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _openTab,
              destinations: _destinations,
            ),
          ),
        );
      },
    );
  }
}
