import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/user_provider.dart';
import '../providers/ranking_provider.dart';
import '../../../core/providers/theme_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  BuildContext? get context => null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProfileProvider);
    final topStudentsAsync = ref.watch(topStudentsProvider);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('User profile not found'));

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                stretch: true,
                backgroundColor: theme.scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  _AppBarAction(
                    icon: Icons.edit_note_rounded,
                    onPressed: () => context.push('/edit-profile'),
                  ),
                  _AppBarAction(
                    icon: ref.watch(themeModeProvider) == ThemeMode.dark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
                  ),
                  _AppBarAction(
                    icon: Icons.settings_rounded,
                    onPressed: () {},
                  ),
                  const SizedBox(width: 8),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Header Gradient
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              theme.colorScheme.primary,
                              theme.colorScheme.primary.withOpacity(0.8),
                            ],
                          ),
                        ),
                      ),
                      
                      // Bottom curve overlay
                      Positioned(
                        bottom: -1,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 30,
                          decoration: BoxDecoration(
                            color: theme.scaffoldBackgroundColor,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                          ),
                        ),
                      ),

                      // Profile Info
                      Positioned(
                        left: 24,
                        bottom: 45,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Hero(
                              tag: 'profile_pic',
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: theme.scaffoldBackgroundColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 42,
                                  backgroundColor: theme.colorScheme.primaryContainer,
                                  backgroundImage: (user.profileImageUrl ?? '').isNotEmpty
                                      ? CachedNetworkImageProvider(user.profileImageUrl)
                                      : null,
                                  child: (user.profileImageUrl ?? '').isEmpty
                                      ? Text(
                                          user.name[0].toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 36,
                                            fontWeight: FontWeight.w800,
                                            color: theme.colorScheme.primary,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  user.name,
                                  style: theme.textTheme.displayMedium?.copyWith(
                                    color: Colors.white,
                                    fontSize: 26,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    user.role == 'student'
                                        ? '${user.department} • Semester ${user.semester}'
                                        : '${user.department} • ${user.role.toUpperCase()}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // PROFESSIONAL STATS BAR
                      topStudentsAsync.when(
                        data: (students) {
                          final rankIndex = students.indexWhere((s) => s.user?.uid == user.uid);
                          final rank = rankIndex != -1 ? '#${rankIndex + 1}' : '-';
                          
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            decoration: BoxDecoration(
                              color: theme.cardTheme.color,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _StatItem(title: 'Projects', value: '12', theme: theme),
                                _VerticalDivider(theme: theme),
                                _StatItem(title: 'Network', value: '256', theme: theme),
                                _VerticalDivider(theme: theme),
                                _StatItem(title: 'Campus Rank', value: rank, theme: theme),
                              ],
                            ),
                          );
                        },
                        loading: () => const SizedBox(height: 80, child: Center(child: CircularProgressIndicator())),
                        error: (_, __) => const Text('Ranking system unavailable'),
                      ),

                      const SizedBox(height: 24),

                      // BIO SECTION
                      _ProfileSection(
                        title: 'Executive Biography',
                        child: Text(
                          user.bio.isNotEmpty 
                            ? user.bio 
                            : 'Academic excellence and innovation through collaborative development and strategic learning on campus.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.6,
                            color: isDark ? theme.textTheme.bodyMedium?.color : Colors.black87,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // UNIVERSITY DATA
                      if (user.role == 'student')
                        _ProfileSection(
                          title: 'Academic Credentials',
                          child: Column(
                            children: [
                              _InfoRow(
                                icon: Icons.badge_rounded,
                                label: 'Student ID',
                                value: user.rollNumber,
                                theme: theme,
                              ),
                              const SizedBox(height: 12),
                              _InfoRow(
                                icon: Icons.workspace_premium_rounded,
                                label: 'Faculty',
                                value: user.department,
                                theme: theme,
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 16),

                      // EXPERTISE / SKILLS
                      _ProfileSection(
                        title: 'Core Expertise',
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _SkillBadge(label: 'Flutter Architecture', theme: theme),
                            _SkillBadge(label: 'Firebase Systems', theme: theme),
                            _SkillBadge(label: 'Agile Development', theme: theme),
                            _SkillBadge(label: 'UI Engineering', theme: theme),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // PORTFOLIO
                      _ProfileSection(
                        title: 'Academic Portfolio',
                        child: Column(
                          children: List.generate(
                            2,
                            (index) => _PortfolioItem(index: index, theme: theme),
                          ),
                        ),
                      ),

                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _AppBarAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _AppBarAction({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onPressed,
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _ProfileSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: theme.cardTheme.shape is RoundedRectangleBorder
          ? Border.fromBorderSide((theme.cardTheme.shape as RoundedRectangleBorder).side)
          : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              letterSpacing: 1.2,
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  final ThemeData theme;

  const _StatItem({required this.title, required this.value, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.displayMedium?.copyWith(
            fontSize: 20,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  final ThemeData theme;
  const _VerticalDivider({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      width: 1,
      color: theme.dividerTheme.color,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final ThemeData theme;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary.withOpacity(0.7)),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _SkillBadge extends StatelessWidget {
  final String label;
  final ThemeData theme;

  const _SkillBadge({required this.label, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.1)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _PortfolioItem extends StatelessWidget {
  final int index;
  final ThemeData theme;

  const _PortfolioItem({required this.index, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: 'https://picsum.photos/seed/project${index}/200',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Institutional Insight App',
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  'Enterprise-grade campus solutions',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: theme.colorScheme.primary.withOpacity(0.4)),
        ],
      ),
    );
  }
}
