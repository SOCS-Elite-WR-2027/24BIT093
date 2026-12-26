import 'package:flutter/material.dart';
import '../state/skillora_controller.dart';
import '../utilities/formatters.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/member_card.dart';
import '../widgets/responsive_container.dart';
import 'member_detail_screen.dart';

/// Displays all community members and the skills each resident offers.
class MembersScreen extends StatefulWidget {
  final SkilloraController controller;

  const MembersScreen({super.key, required this.controller});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final members = widget.controller.members.where((member) {
      if (query.isEmpty) return true;
      final matchesName = member.name.toLowerCase().contains(query);
      final matchesHood = member.neighbourhood.toLowerCase().contains(query);
      final matchesSkill = member.skills.any(
        (s) =>
            s.skillName.toLowerCase().contains(query) ||
            s.category.toLowerCase().contains(query),
      );
      return matchesName || matchesHood || matchesSkill;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Community Members')),
      body: Column(
        children: [
          ResponsiveContainer(
            topPadding: 14,
            bottomPadding: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSearchBar(
                  controller: _searchController,
                  hintText: 'Search members, neighbourhood, or skill...',
                  onChanged: (_) => setState(() {}),
                  onClear: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  Formatters.pluralize(members.length, 'member'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: members.isEmpty
                ? const EmptyState(
                    icon: Icons.people_outline,
                    title: 'No members found',
                    message: 'Add a skill in the Directory tab to list a community member.',
                  )
                : SingleChildScrollView(
                    child: ResponsiveContainer(
                      topPadding: 6,
                      bottomPadding: 24,
                      child: ResponsiveCardGrid(
                        children: members.map((member) {
                          return MemberCard(
                            member: member,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MemberDetailScreen(
                                    member: member,
                                    controller: widget.controller,
                                  ),
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
