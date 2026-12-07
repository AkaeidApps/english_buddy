import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/parrot_mascot.dart';
import '../../data/curriculum/a1_greetings.dart';
import '../../data/progress_repository.dart';
import '../lessons/lesson_screen.dart';

const Color primaryGreen = Color(0xFF238B00);
const Color darkGreen = Color(0xFF176500);
const Color lightGreen = Color(0xFFE9F8D8);
const Color backgroundColor = Color(0xFFF7FAF5);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = Get.find<ProgressRepository>();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.language_rounded, color: primaryGreen),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'English Buddy',
                style: TextStyle(
                  color: darkGreen,
                  fontWeight: FontWeight.w900,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          FutureBuilder<AppProgress>(
            future: repository.load(),
            builder: (context, snapshot) {
              final xp = snapshot.data?.xp ?? 0;

              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3D6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '⭐ $xp XP',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF9B6500),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<AppProgress>(
        future: repository.load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryGreen),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 45),
                  const SizedBox(height: 12),
                  const Text('Unable to load your progress.'),
                  TextButton(
                    onPressed: () => Get.forceAppUpdate(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final progress = snapshot.data ?? const AppProgress();

          return LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: constraints.maxWidth > 700 ? 32 : 18,
                      vertical: 20,
                    ),
                    children: [
                      _WelcomeSection(),
                      const SizedBox(height: 22),

                      _StatsSection(progress: progress),
                      const SizedBox(height: 22),

                      _DailyGoalCard(progress: progress),
                      const SizedBox(height: 28),

                      _SectionTitle(
                        title: 'Your learning path',
                        subtitle: 'Small steps, big progress!',
                      ),
                      const SizedBox(height: 14),

                      _LevelCard(progress: progress),
                      const SizedBox(height: 26),

                      _SectionTitle(
                        title: 'Continue learning',
                        subtitle: 'Your next lesson is waiting for you.',
                      ),
                      const SizedBox(height: 14),

                      _LessonCard(progress: progress),
                      const SizedBox(height: 28),

                      _SectionTitle(
                        title: 'Explore English',
                        subtitle: 'Build all four language skills.',
                      ),
                      const SizedBox(height: 14),

                      _ExploreGrid(),
                      const SizedBox(height: 28),

                      _LearningTipsCard(),
                      const SizedBox(height: 24),

                      const Center(
                        child: Text(
                          'Made with ❤️ for English learners',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _WelcomeSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE4F8D4), Color(0xFFF5FCEB)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, Learner! 👋',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: darkGreen,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Ready to improve your English today?',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF42613A),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Let’s learn together!',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: primaryGreen,
                  ),
                ),
              ],
            ),
          ),
          const ParrotMascot(size: 105),
        ],
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  const _StatsSection({required this.progress});

  final AppProgress progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.star_rounded,
            value: '${progress.xp}',
            label: 'Total XP',
            color: const Color(0xFFFFB52E),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.local_fire_department_rounded,
            value: '${progress.currentStreak}',
            label: 'Day Streak',
            color: const Color(0xFFFF784E),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.check_circle_rounded,
            value: '${progress.completedLessonIds.length}',
            label: 'Completed',
            color: primaryGreen,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 27),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({required this.progress});

  final AppProgress progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4DF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            color: Color(0xFFFF784E),
            size: 38,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${progress.currentStreak} Day Streak!',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Keep practicing every day.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.emoji_events_rounded,
            color: Color(0xFFFFB52E),
            size: 30,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Color(0xFF263526),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
      ],
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.progress});

  final AppProgress progress;

  @override
  Widget build(BuildContext context) {
    final completed = progress.completedLessonIds.length;
    final percentage = (completed / 10).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: primaryGreen,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${progress.level} · ${_levelName(progress.level)}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Text(
                      'Unit 1 · First conversations',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Learning progress',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '${(percentage * 100).round()}%',
                style: const TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 10,
              backgroundColor: lightGreen,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$completed lessons completed',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.progress});

  final AppProgress progress;

  @override
  Widget build(BuildContext context) {
    final completed = progress.completedLessonIds.contains(
      a1GreetingsLesson.id,
    );

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDCEFD2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'A1 · LESSON 1',
                  style: TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.auto_awesome, color: Colors.orange),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            a1GreetingsLesson.title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Learn useful greetings, introductions, and simple English sentences.',
            style: TextStyle(color: Colors.grey, height: 1.5),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                Get.to(
                      () => LessonScreen(lesson: a1GreetingsLesson),
                );
              },
              icon: Icon(
                completed
                    ? Icons.replay_rounded
                    : Icons.play_arrow_rounded,
              ),
              label: Text(
                completed ? 'Review Lesson' : 'Start Learning',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreGrid extends StatelessWidget {
  const _ExploreGrid();

  @override
  Widget build(BuildContext context) {
    final items = [
      _ExploreItem(
        'Vocabulary',
        'Learn new words',
        Icons.menu_book_rounded,
        const Color(0xFFE8F4FF),
        const Color(0xFF2684D9),
      ),
      _ExploreItem(
        'Grammar',
        'Build sentences',
        Icons.edit_note_rounded,
        const Color(0xFFF0E9FF),
        const Color(0xFF8655D8),
      ),
      _ExploreItem(
        'Speaking',
        'Practice speaking',
        Icons.record_voice_over_rounded,
        const Color(0xFFFFEDE5),
        const Color(0xFFE87538),
      ),
      _ExploreItem(
        'Listening',
        'Train your ears',
        Icons.headphones_rounded,
        const Color(0xFFE4F8EF),
        const Color(0xFF249D66),
      ),
      _ExploreItem(
        'Reading',
        'Read stories',
        Icons.auto_stories_rounded,
        const Color(0xFFFFF3D9),
        const Color(0xFFD99A23),
      ),
      _ExploreItem(
        'Writing',
        'Improve writing',
        Icons.draw_rounded,
        const Color(0xFFFFE8EF),
        const Color(0xFFD94E7B),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return Material(
          color: item.background,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Get.snackbar(
                item.title,
                'This learning module is not connected yet.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(item.icon, color: item.color, size: 27),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.subtitle,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ExploreItem {
  const _ExploreItem(
      this.title,
      this.subtitle,
      this.icon,
      this.background,
      this.color,
      );

  final String title;
  final String subtitle;
  final IconData icon;
  final Color background;
  final Color color;
}

class _LearningTipsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F3FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.lightbulb_rounded,
            color: Color(0xFF3985D5),
            size: 35,
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Learning Tip 💡',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 5),
                Text(
                  'Practice English for 15 minutes every day. Consistency is the key!',
                  style: TextStyle(fontSize: 12, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _levelName(String level) => switch (level) {
  'A1' => 'Beginner',
  'A2' => 'Elementary',
  'B1' => 'Intermediate',
  'B2' => 'Upper Intermediate',
  'C1' => 'Advanced',
  'C2' => 'Proficient',
  _ => 'Learner',
};
