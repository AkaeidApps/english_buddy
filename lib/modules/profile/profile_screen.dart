import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/curriculum/a1_greetings.dart';
import '../../data/progress_repository.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = Get.find<ProgressRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<AppProgress>(
        future: repository.load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final progress = snapshot.data ?? const AppProgress();
          final lessonCompleted = progress.completedLessonIds.contains(
            a1GreetingsLesson.id,
          );
          final wordsLearned = lessonCompleted
              ? a1GreetingsLesson.vocabulary.length
              : 0;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 30,
                            backgroundColor: Color(0xFFE9F8D8),
                            child: Icon(Icons.person_rounded, size: 32),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your learning profile',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text('Guest learner · ${progress.level}'),
                                const Text('Learning language'),
                                Text(progress.nativeLanguage),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: MediaQuery.sizeOf(context).width > 560
                        ? 3
                        : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.35,
                    children: [
                      _StatCard(
                        label: 'Total XP',
                        value: '${progress.xp} XP',
                        icon: Icons.bolt_rounded,
                      ),
                      _StatCard(
                        label: 'Streak',
                        value: '${progress.streak} day streak',
                        icon: Icons.local_fire_department_rounded,
                      ),
                      _StatCard(
                        label: 'Lessons',
                        value:
                            '${progress.completedLessonIds.length} lesson${progress.completedLessonIds.length == 1 ? '' : 's'}',
                        icon: Icons.menu_book_rounded,
                      ),
                      _StatCard(
                        label: 'Words learned',
                        value: '$wordsLearned',
                        icon: Icons.spellcheck_rounded,
                      ),
                      _StatCard(
                        label: 'Practice accuracy',
                        value: progress.practiceRecords.isEmpty
                            ? '—'
                            : '${(progress.practiceAccuracy * 100).round()}%',
                        icon: Icons.track_changes_rounded,
                      ),
                      _StatCard(
                        label: 'Mistakes to review',
                        value: '${progress.mistakeQuestionIds.length}',
                        icon: Icons.replay_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Achievements',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: Icon(
                        lessonCompleted
                            ? Icons.emoji_events_rounded
                            : Icons.lock_outline_rounded,
                        color: lessonCompleted ? const Color(0xFFE5A900) : null,
                      ),
                      title: const Text('First lesson'),
                      subtitle: Text(
                        lessonCompleted
                            ? 'Completed · ${a1GreetingsLesson.title}'
                            : 'Complete your first lesson to earn this badge.',
                      ),
                      isThreeLine: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Progress is stored on this device. Guest accounts do not have a public profile or cloud sync.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFF238B00)),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}
