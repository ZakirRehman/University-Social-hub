import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text('Alerts Center'),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Color(0xFF0B4F3A),
            labelColor: Color(0xFF0B4F3A),
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Academic'),
              Tab(text: 'Collab'),
              Tab(text: 'Direct'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildNotificationList(context),
            const Center(child: Text('Assignment Deadlines')),
            const Center(child: Text('University Events')),
            const Center(child: Text('Group Invitations')),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 10,
      itemBuilder: (context, index) {
        return _buildNotificationItem(
          context,
          title: index % 2 == 0 ? 'New Assignment Posted' : 'Project Invitation',
          subtitle: index % 2 == 0 ? 'Software Engineering - Deadline: Friday' : 'Zakiriya invited you to join "AI Hub"',
          time: '${index + 1}h ago',
          icon: index % 2 == 0 ? Icons.assignment_outlined : Icons.group_add_outlined,
          color: index % 2 == 0 ? Colors.blue : const Color(0xFF0B4F3A),
          isUnread: index < 3,
        );
      },
    );
  }

  Widget _buildNotificationItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String time,
    required IconData icon,
    required Color color,
    required bool isUnread,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread ? color.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isUnread ? color.withOpacity(0.2) : Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(time, style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.3),
                ),
              ],
            ),
          ),
          if (isUnread)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(left: 8, top: 4),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}
