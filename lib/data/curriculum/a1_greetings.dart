import '../models/lesson.dart';

const a1GreetingsLesson = Lesson(
  id: 'a1-greetings-introductions-01',
  title: 'Greetings and introductions',
  level: 'A1',
  unit: 'Unit 1 · First conversations',
  objectives: [
    'Greet someone at different times of day.',
    'Introduce yourself with a simple sentence.',
    'Ask and answer “How are you?”',
  ],
  vocabulary: [
    LessonVocabulary(
      word: 'hello',
      ipa: '/həˈləʊ/',
      meaning: 'a friendly greeting',
      example: 'Hello, Sam!',
    ),
    LessonVocabulary(
      word: 'morning',
      ipa: '/ˈmɔːnɪŋ/',
      meaning: 'the early part of the day',
      example: 'Good morning, everyone.',
    ),
    LessonVocabulary(
      word: 'meet',
      ipa: '/miːt/',
      meaning: 'to see and get to know someone',
      example: 'Nice to meet you.',
    ),
    LessonVocabulary(
      word: 'fine',
      ipa: '/faɪn/',
      meaning: 'well or good',
      example: 'I am fine, thank you.',
    ),
  ],
  grammarTitle: 'Introducing yourself with “I am”',
  grammarExplanation:
      'Use “I am” before your name or a noun that describes you. In conversation, '
      '“I’m” is the common short form: “I’m Amina.”',
  exercises: [
    LessonExercise(
      type: ExerciseType.multipleChoice,
      prompt: 'How do you greet someone in the morning?',
      options: ['Good morning', 'Good night', 'Goodbye'],
      answer: 'Good morning',
      explanation:
          '“Good morning” is the greeting used in the morning. '
          '“Good night” is used when you leave or go to sleep.',
      example: 'Good morning, Maya. How are you?',
    ),
    LessonExercise(
      type: ExerciseType.trueFalse,
      prompt: '“Good night” is a usual greeting when you first meet someone at 9 a.m.',
      options: ['True', 'False'],
      answer: 'False',
      explanation:
          'At 9 a.m., say “Good morning.” “Good night” is usually said '
          'when leaving late or before sleep.',
      example: 'Good morning, Mr. Lee.',
    ),
    LessonExercise(
      type: ExerciseType.multipleChoice,
      prompt: 'Choose the correct introduction.',
      options: ['I am Amina.', 'Am Amina I.', 'I Amina am.'],
      answer: 'I am Amina.',
      explanation:
          'A basic English sentence uses the subject first: “I” + “am” + name.',
      example: 'I am Daniel. I am a student.',
    ),
    LessonExercise(
      type: ExerciseType.multipleChoice,
      prompt: 'Someone says, “How are you?” What is a friendly answer?',
      options: ['I am fine, thank you.', 'My name is fine.', 'Good night.'],
      answer: 'I am fine, thank you.',
      explanation:
          '“I am fine, thank you” answers a question about how you feel.',
      example: '“How are you?” — “I’m well, thanks.”',
    ),
    LessonExercise(
      type: ExerciseType.translation,
      prompt: 'Choose the English meaning of “Nice to meet you.”',
      options: [
        'I am happy to meet you.',
        'I am going home now.',
        'Please tell me your age.',
      ],
      answer: 'I am happy to meet you.',
      explanation:
          '“Nice to meet you” is a polite phrase used when you are introduced '
          'to someone for the first time.',
      example: 'Hello, I’m Noor. Nice to meet you.',
    ),
    LessonExercise(
      type: ExerciseType.fillBlank,
      prompt: 'Complete the sentence: “My name ___ Omar.”',
      options: ['am', 'is', 'are'],
      answer: 'is',
      explanation: 'Use “is” with “my name”: “My name is Omar.”',
      example: 'Her name is Lina.',
    ),
    LessonExercise(
      type: ExerciseType.multipleChoice,
      prompt: 'What can you say when someone introduces themselves?',
      options: ['Nice to meet you.', 'See you yesterday.', 'I am sleep.'],
      answer: 'Nice to meet you.',
      explanation:
          '“Nice to meet you” is a polite response to a first introduction.',
      example: '“I’m Alex.” — “Nice to meet you, Alex.”',
    ),
    LessonExercise(
      type: ExerciseType.readAndAnswer,
      passage:
          'Rina meets Ben at school in the morning. She says, “Good morning. '
          'I am Rina.” Ben says, “Hello, Rina. I am Ben.”',
      prompt: 'What is the girl’s name?',
      options: ['Rina', 'Ben', 'Mina'],
      answer: 'Rina',
      explanation: 'The passage says, “I am Rina,” so the girl’s name is Rina.',
      example: 'I am Rina. What is your name?',
    ),
    LessonExercise(
      type: ExerciseType.multipleChoice,
      prompt: 'Choose the correct short form of “I am.”',
      options: ['I’m', 'Im', 'I is'],
      answer: 'I’m',
      explanation: '“I’m” is the contraction of “I am.” The apostrophe marks the missing letter.',
      example: 'I’m happy to meet you.',
    ),
    LessonExercise(
      type: ExerciseType.multipleChoice,
      prompt: 'Complete the conversation: “Hello, I’m Eva.” — “____, Eva.”',
      options: ['Hello', 'Good night', 'Yesterday'],
      answer: 'Hello',
      explanation: '“Hello” is a natural greeting in reply to “Hello.”',
      example: '“Hi, I’m Eva.” — “Hello, Eva. I’m Tom.”',
    ),
  ],
);
