import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../data/models/post_model.dart';
import '../providers/feed_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/providers/user_provider.dart';

class PostCard extends ConsumerWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authState = ref.watch(authStateProvider);
    final userId = authState.value?.uid;
    final isLiked = userId != null && post.likes.contains(userId);
    
    final currentUserProfile = ref.watch(userProfileProvider).value;
    final isFollowing = currentUserProfile?.following.contains(post.authorId) ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: theme.cardTheme.shape is RoundedRectangleBorder
            ? Border.fromBorderSide((theme.cardTheme.shape as RoundedRectangleBorder).side)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER - PROFESSIONAL
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
            child: Row(
              children: [
                Hero(
                  tag: 'post_author_${post.id}',
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.colorScheme.primary.withOpacity(0.1), width: 1.5),
                    ),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundImage: (post.authorProfileUrl ?? '').isNotEmpty
                          ? CachedNetworkImageProvider(post.authorProfileUrl)
                          : null,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: (post.authorProfileUrl ?? '').isEmpty
                          ? Text(
                              post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : '?',
                              style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.authorName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (post.isVerified) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.verified_rounded, color: theme.colorScheme.primary, size: 16),
                          ],
                        ],
                      ),
                      Text(
                        '${post.type.name.toUpperCase()} • ${DateFormat.jm().format(post.createdAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                          color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                if (userId != null && post.authorId != userId) ...[
                  TextButton(
                    onPressed: () => ref.read(userRepositoryProvider).toggleFollow(userId, post.authorId),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      backgroundColor: isFollowing ? Colors.transparent : theme.colorScheme.primary.withOpacity(0.08),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      isFollowing ? 'Following' : 'Connect',
                      style: TextStyle(
                        color: isFollowing ? theme.textTheme.bodySmall?.color : theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, size: 20),
                  onPressed: () => _showMoreOptions(context, ref, userId),
                  color: theme.textTheme.bodySmall?.color,
                ),
              ],
            ),
          ),

          // CONTENT - CLEAN TYPOGRAPHY
          if (post.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Text(
                post.content,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                  fontSize: 13,
                  color: isDark ? Colors.white.withOpacity(0.9) : Colors.black87,
                ),
              ),
            ),

          const SizedBox(height: 12),

          // MEDIA - PREMIUM BORDERS
          if (post.mediaUrls.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: CachedNetworkImage(
                    imageUrl: post.mediaUrls[0],
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: isDark ? Colors.white10 : Colors.grey.shade100,
                      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: isDark ? Colors.white10 : Colors.grey.shade100,
                      child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 16),

          // INTERACTIONS - REFINED BADGES
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _interactionBadge(
                      context: context,
                      icon: isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                      count: post.likes.length.toString(),
                      color: isLiked ? Colors.redAccent : theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                      onTap: () {
                        if (userId != null) {
                          ref.read(postRepositoryProvider).toggleLike(post.id, userId);
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    _interactionBadge(
                      context: context,
                      icon: Icons.chat_bubble_outline_rounded,
                      count: post.commentsCount.toString(),
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                      onTap: () {},
                    ),
                    const SizedBox(width: 12),
                    _interactionBadge(
                      context: context,
                      icon: Icons.share_outlined,
                      count: post.repostsCount.toString(),
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                      onTap: () {},
                    ),
                  ],
                ),
                _interactionBadge(
                  context: context,
                  icon: Icons.bookmark_outline_rounded,
                  count: '',
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }

  void _showMoreOptions(BuildContext context, WidgetRef ref, String? userId) {
    final isAuthor = userId == post.authorId;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24, top: 8),
                decoration: BoxDecoration(
                  color: theme.dividerTheme.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              _buildMenuOption(
                context: context,
                icon: Icons.bookmark_border_rounded,
                title: 'Save to Repository',
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              _buildMenuOption(
                context: context,
                icon: Icons.link_rounded,
                title: 'Copy Reference Link',
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              _buildMenuOption(
                context: context,
                icon: Icons.flag_outlined,
                title: 'Report Content',
                color: Colors.redAccent,
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              if (isAuthor)
                _buildMenuOption(
                  context: context,
                  icon: Icons.delete_outline_rounded,
                  title: 'Remove Contribution',
                  color: Colors.redAccent,
                  onTap: () async {
                    Navigator.pop(context);
                    await ref.read(postRepositoryProvider).deletePost(post.id);
                  },
                ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (color ?? theme.colorScheme.primary).withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color ?? theme.textTheme.bodyLarge?.color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? theme.textTheme.bodyLarge?.color,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }

  Widget _interactionBadge({
    required BuildContext context,
    required IconData icon,
    required String count,
    required Color? color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color?.withOpacity(0.05) ?? Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            if (count.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(
                count,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
