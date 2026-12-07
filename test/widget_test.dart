import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:english_buddy/data/curriculum/a1_greetings.dart';
import 'package:english_buddy/data/progress_repository.dart';
import 'package:english_buddy/main.dart';

void main() {
  setUp(() async => Get.reset());
  tearDown(() async => Get.reset());

  testWidgets('five primary destinations are available after onboarding', (
    tester,
  ) async {
    final repository = InMemoryProgressRepository();
    await tester.pumpWidget(EnglishBuddyApp(progressRepository: repository));

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start learning'));
    await tester.pumpAndSettle();

    for (final label in [
      'Home',
      'Learn',
      'Practice',
      'Leaderboard',
      'Profile',
    ]) {
      expect(find.byTooltip(label), findsOneWidget);
    }

    await tester.tap(find.byTooltip('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Your learning path'), findsOneWidget);

    await tester.tap(find.byTooltip('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Practice your English'), findsOneWidget);

    await tester.tap(find.byTooltip('Leaderboard'));
    await tester.pumpAndSettle();
    expect(find.text('Offline learning'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your learning profile'), findsOneWidget);
  });

  testWidgets('practice completion persists score and mistake review data', (
    tester,
  ) async {
    final repository = InMemoryProgressRepository();
    await tester.pumpWidget(EnglishBuddyApp(progressRepository: repository));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start learning'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Translation practice'));
    await tester.pumpAndSettle();

    final question = a1GreetingsLesson.exercises.firstWhere(
      (exercise) => exercise.type.name == 'translation',
    );
    final wrongAnswer = question.options.firstWhere(
      (option) => option != question.answer,
    );
    await tester.tap(find.text(wrongAnswer));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See results'));
    await tester.pumpAndSettle();

    final progress = await repository.load();
    expect(progress.practiceRecords, hasLength(1));
    expect(progress.practiceRecords.single.correctAnswers, 0);
    expect(progress.mistakeQuestionIds, contains(question.prompt));
  });

  testWidgets(
    'guest learner can choose a language and review an incorrect answer',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = InMemoryProgressRepository();
      await tester.pumpWidget(EnglishBuddyApp(progressRepository: repository));

      expect(find.text('Learn English. Speak Confidently.'), findsOneWidget);
      await _openFirstLesson(tester, chooseBangla: true);

      expect(find.text('New words'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Introducing yourself with “I am”'),
        250,
      );
      await tester.pumpAndSettle();
      expect(find.text('Introducing yourself with “I am”'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Begin 10 activities'), 250);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Begin 10 activities'));
      await tester.pumpAndSettle();

      expect(
        find.text('How do you greet someone in the morning?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Good night'));
      await tester.pumpAndSettle();

      expect(find.text('Not quite yet'), findsOneWidget);
      expect(find.textContaining('is used when you leave'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect((await repository.load()).nativeLanguage, 'বাংলা');
    },
  );

  testWidgets('profile screen shows saved learning stats and achievements', (
    tester,
  ) async {
    final repository = InMemoryProgressRepository();
    await repository.savePreferences(nativeLanguage: 'বাংলা', level: 'A1');
    await repository.completeLesson(a1GreetingsLesson.id, xp: 30);
    await tester.pumpWidget(EnglishBuddyApp(progressRepository: repository));

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start learning'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Your learning profile'), findsOneWidget);
    expect(find.text('30 XP'), findsOneWidget);
    expect(find.text('1 day streak'), findsOneWidget);
    expect(find.text('1 lesson'), findsOneWidget);
    expect(find.text('বাংলা'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('First lesson'), findsOneWidget);
  });

  testWidgets('completing the A1 lesson records progress and awards XP once', (
    tester,
  ) async {
    final repository = InMemoryProgressRepository();
    await tester.pumpWidget(EnglishBuddyApp(progressRepository: repository));
    await _openFirstLesson(tester);
    await tester.scrollUntilVisible(find.text('Begin 10 activities'), 250);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin 10 activities'));
    await tester.pumpAndSettle();

    for (var index = 0; index < a1GreetingsLesson.exercises.length; index++) {
      final exercise = a1GreetingsLesson.exercises[index];
      await tester.ensureVisible(find.text(exercise.answer).first);
      await tester.tap(find.text(exercise.answer).first);
      await tester.pumpAndSettle();
      final button = index == a1GreetingsLesson.exercises.length - 1
          ? 'Finish lesson'
          : 'Continue';
      await tester.ensureVisible(find.text(button));
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }

    expect(find.text('Lesson complete!'), findsOneWidget);
    final progress = await repository.load();
    expect(progress.completedLessonIds, contains(a1GreetingsLesson.id));
    expect(progress.xp, 30);
  });
}

Future<void> _openFirstLesson(
  WidgetTester tester, {
  bool chooseBangla = false,
}) async {
  await tester.tap(find.text('Continue as Guest'));
  await tester.pumpAndSettle();
  if (chooseBangla) await tester.tap(find.text('বাংলা'));
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Start learning'));
  await tester.pumpAndSettle();
  
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pumpAndSettle();

  await tester.scrollUntilVisible(
    find.text('Start Learning'),
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Start Learning'));
  await tester.pumpAndSettle();
}
