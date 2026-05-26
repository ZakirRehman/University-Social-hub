import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/feed_provider.dart';
import '../widgets/post_card.dart';
import '../../profile/providers/ranking_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final trendingPostsAsync = ref.watch(trendingPostsProvider);
    final topStudentsAsync = ref.watch(topStudentsProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? theme.colorScheme.surface : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white10 : Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: theme.colorScheme.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Explore ecosystem & individuals',
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.white38 : Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.filter_list_rounded, color: theme.colorScheme.primary, size: 20),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Ecosystem Infrastructure
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      onTap: () => context.push('/startups'),
                      icon: Icons.rocket_launch_rounded,
                      title: 'Innovation Hub',
                      subtitle: 'Startup Pipeline',
                      colors: [const Color(0xFF064132), const Color(0xFF0D6D56)],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _QuickActionCard(
                      onTap: () => context.push('/societies'),
                      icon: Icons.account_tree_rounded,
                      title: 'Guilds',
                      subtitle: 'Active Societies',
                      colors: [const Color(0xFF4C1D95), const Color(0xFF6D28D9)],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sector Tags
          SliverToBoxAdapter(
            child: Container(
              height: 44,
              margin: const EdgeInsets.symmetric(vertical: 24),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _trendTag('Technology', theme),
                  _trendTag('Entrepreneurship', theme),
                  _trendTag('Architecture', theme),
                  _trendTag('Campus News', theme),
                  _trendTag('Academics', theme),
                ],
              ),
            ),
          ),

          // PROMINENT INDIVIDUALS
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Prominent Individuals',
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('View All'),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              height: 140,
              margin: const EdgeInsets.only(bottom: 24),
              child: topStudentsAsync.when(
                data: (students) => ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: students.take(6).length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return _DiscoveryUserNode(student: student, theme: theme);
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => const SizedBox(),
              ),
            ),
          ),

          // GLOBAL TRENDS
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Text(
                'Ecosystem Trends',
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          trendingPostsAsync.when(
            data: (posts) => SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => PostCard(post: posts[index]),
                  childCount: posts.length,
                ),
              ),
            ),
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => const SliverToBoxAdapter(child: SizedBox()),
          ),
          
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  Widget _trendTag(String tag, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.1)),
      ),
      alignment: Alignment.center,
      child: Text(
        tag,
        style: TextStyle(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> colors;

  const _QuickActionCard({
    required this.onTap,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 95,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 26),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
            ),
            Text(
              subtitle,
              style: TextStyle(color: Colors.white.withOpacity(0.7), fontWeight: FontWeight.normal, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoveryUserNode extends StatelessWidget {
  final dynamic student;
  final ThemeData theme;

  const _DiscoveryUserNode({required this.student, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
              ),
            ),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: theme.scaffoldBackgroundColor,
              child: CircleAvatar(
                radius: 27,
                backgroundImage: (student.user?.profileImageUrl != null && student.user!.profileImageUrl.isNotEmpty)
                    ? CachedNetworkImageProvider(student.user!.profileImageUrl)
                    : null,
                backgroundColor: theme.colorScheme.primaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            student.user?.name.split(' ')[0] ?? 'Strategic',
            style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
