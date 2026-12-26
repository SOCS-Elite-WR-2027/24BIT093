import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../theme/app_theme.dart';
import '../../utilities/responsive.dart';
import '../community/community_screen.dart';
import '../explore/explore_screen.dart';
import '../home/fb_home_screen.dart';
import '../profile/my_profile_screen.dart';
import '../skills/add_edit_skill_screen.dart';

/// Main 5-tab authenticated navigation shell:
/// Home, Explore, Add Skill, Community, Profile.
class SkilloraShell extends StatefulWidget {
  final AppUser currentUser;

  const SkilloraShell({super.key, required this.currentUser});

  @override
  State<SkilloraShell> createState() => _SkilloraShellState();
}

class _SkilloraShellState extends State<SkilloraShell> {
  int _selectedIndex = 0;

  void _openTab(int index) => setState(() => _selectedIndex = index);

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore_rounded),
      label: 'Explore',
    ),
    NavigationDestination(
      icon: Icon(Icons.add_circle_outline_rounded),
      selectedIcon: Icon(Icons.add_circle_rounded),
      label: 'Add Skill',
    ),
    NavigationDestination(
      icon: Icon(Icons.forum_outlined),
      selectedIcon: Icon(Icons.forum_rounded),
      label: 'Community',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final user = widget.currentUser;
    final pages = [
      FbHomeScreen(currentUser: user, onNavigateTab: _openTab),
      ExploreScreen(currentUser: user),
      AddEditSkillScreen(
        currentUser: user,
        onSaved: () => _openTab(1),
      ),
      CommunityScreen(currentUser: user),
      MyProfileScreen(currentUser: user),
    ];

    final content = IndexedStack(index: _selectedIndex, children: pages);

    if (Responsive.isWide(context)) {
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
            const VerticalDivider(width: 1),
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
          border: Border(top: BorderSide(color: AppColors.dividerGrey)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _openTab,
          destinations: _destinations,
        ),
      ),
    );
  }
}
