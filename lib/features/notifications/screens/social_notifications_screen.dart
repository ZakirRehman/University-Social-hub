import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

class SocialNotificationsScreen extends ConsumerWidget {
  const SocialNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView.builder(
        itemCount: 15,
        itemBuilder: (context, index) {
          return _buildNotificationItem(index);
        },
      ),
    );
  }

  Widget _buildNotificationItem(int index) {
    // Mocking different types of social notifications
    final types = ['like', 'comment', 'repost', 'follow'];
    final type = types[index % types.length];
    
    String message = '';
    IconData icon = Icons.favorite;
    Color iconColor = Colors.red;

    switch (type) {
      case 'like':
        message = 'liked your post about campus events.';
        icon = Icons.favorite;
        iconColor = Colors.red;
        break;
      case 'comment':
        message = 'commented: "This is exactly what we needed! 🔥"';
        icon = Icons.chat_bubble;
        iconColor = Colors.blue;
        break;
      case 'repost':
        message = 'reposted your post to their timeline.';
        icon = Icons.repeat;
        iconColor = Colors.green;
        break;
      case 'follow':
        message = 'started following you.';
        icon = Icons.person_add;
        iconColor = Colors.purple;
        break;
    }

    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: CachedNetworkImageProvider('https://i.pravatar.cc/150?img=${index + 20}'),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: iconColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(icon, size: 10, color: Colors.white),
            ),
          ),
        ],
      ),
      title: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 14),
          children: [
            TextSpan(
              text: 'Student ${index + 1} ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: message),
          ],
        ),
      ),
      subtitle: Text(
        '${index + 1}h ago',
        style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
      ),
      trailing: index % 3 == 0 
        ? Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: const DecorationImage(
                image: CachedNetworkImageProvider('https://picsum.photos/200'),
                fit: BoxFit.cover,
              ),
            ),
          )
        : null,
      onTap: () {},
    );
  }
}
