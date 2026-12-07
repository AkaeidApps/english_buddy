import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:english_buddy/data/progress_repository.dart';

void main() {
  group('InMemoryProgressRepository', () {
    test('awards lesson XP only once', () async {
      final repository = InMemoryProgressRepository();

      final first = await repository.completeLesson('a1-greetings', xp: 30);
      final repeated = await repository.completeLesson('a1-greetings', xp: 30);

      expect(first.xp, 30);
      expect(repeated.xp, 30);
      expect(repeated.completedLessonIds, {'a1-greetings'});
    });

    test('records practice history and unique mistake IDs', () async {
      final repository = InMemoryProgressRepository();
      final record = PracticeRecord(
        id: 'session-1',
        activity: 'quick-review',
        correctAnswers: 3,
        questionCount: 5,
        completedAt: DateTime(2026, 12, 7),
      );

      await repository.recordPractice(
        record,
        incorrectQuestionIds: {'q1', 'q2'},
      );
      await repository.recordPractice(
        record,
        incorrectQuestionIds: {'q1', 'q2'},
      );
      final progress = await repository.load();

      expect(progress.practiceRecords, [record]);
      expect(progress.mistakeQuestionIds, {'q1', 'q2'});
      expect(progress.practiceAccuracy, closeTo(0.6, 0.001));
    });

    test('stores learner language and level choices', () async {
      final repository = InMemoryProgressRepository();

      await repository.savePreferences(nativeLanguage: 'বাংলা', level: 'A1');
      final progress = await repository.load();

      expect(progress.nativeLanguage, 'বাংলা');
      expect(progress.level, 'A1');
    });
  });

  test(
    'SharedPreferences repository restores progress after recreation',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final firstSession = SharedPreferencesProgressRepository(preferences);

      await firstSession.savePreferences(
        nativeLanguage: 'Español',
        level: 'B1',
      );
      await firstSession.completeLesson('b1-storytelling', xp: 30);

      final nextSession = SharedPreferencesProgressRepository(preferences);
      final restored = await nextSession.load();

      expect(restored.nativeLanguage, 'Español');
      expect(restored.level, 'B1');
      expect(restored.xp, 30);
      expect(restored.completedLessonIds, {'b1-storytelling'});
      expect(restored.streak, 1);
    },
  );
}
