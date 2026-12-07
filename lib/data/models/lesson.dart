enum ExerciseType {
  multipleChoice,
  trueFalse,
  fillBlank,
  readAndAnswer,
  translation,
}

class LessonExercise {
  const LessonExercise({
    required this.type,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.explanation,
    required this.example,
    this.passage,
  });

  final ExerciseType type;
  final String prompt;
  final List<String> options;
  final String answer;
  final String explanation;
  final String example;
  final String? passage;
}

class LessonVocabulary {
  const LessonVocabulary({
    required this.word,
    required this.ipa,
    required this.meaning,
    required this.example,
  });

  final String word;
  final String ipa;
  final String meaning;
  final String example;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.level,
    required this.unit,
    required this.objectives,
    required this.vocabulary,
    required this.grammarTitle,
    required this.grammarExplanation,
    required this.exercises,
  });

  final String id;
  final String title;
  final String level;
  final String unit;
  final List<String> objectives;
  final List<LessonVocabulary> vocabulary;
  final String grammarTitle;
  final String grammarExplanation;
  final List<LessonExercise> exercises;
}
