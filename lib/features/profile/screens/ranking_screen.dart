import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ranking_provider.dart';

class RankingScreen extends ConsumerWidget {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topStudentsAsync = ref.watch(topStudentsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Student Ranking')),
      body: topStudentsAsync.when(
        data: (students) {
          if (students.isEmpty) {
            return const Center(child: Text('No students found.'));
          }

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              final user = student.user;

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: index == 0 
                      ? Colors.amber 
                      : index == 1 
                          ? Colors.grey.shade300 
                          : index == 2 
                              ? Colors.brown.shade300 
                              : theme.colorScheme.primaryContainer,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: index < 3 ? Colors.black87 : theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(user?.name ?? 'Unknown Student'),
                subtitle: Text('${user?.department ?? ''} - Semester ${student.semester}'),
                trailing: Chip(
                  label: Text('${student.points} pts'),
                  backgroundColor: theme.colorScheme.secondaryContainer,
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
