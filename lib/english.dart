import 'dart:math';

import 'english_words.dart';
import 'maths.dart';
import 'passages.dart';
import 'questions.dart';

T _pick<T>(List<T> from, Random random) => from[random.nextInt(from.length)];

Question _choice(
  Topic topic,
  String prompt,
  List<String> choices,
  String explanation,
  Random random, {
  String? passage,
}) => Question(
  topic: topic,
  prompt: prompt,
  // The right answer is written first in every bank.
  answer: choices.first,
  choices: [...choices]..shuffle(random),
  explanation: explanation,
  passage: passage,
);

Question englishQuestion(Topic topic, int level, Random random) {
  final i = level.clamp(1, maxLevel) - 1;
  switch (topic) {
    case Topic.spelling:
      final words = _pick(spellings[i], random).split(' ');
      return _choice(
        topic,
        'Which spelling is right?',
        words,
        'Say it in parts and picture the letters.',
        random,
      );
    case Topic.grammar:
      final (prompt, choices, why) = _pick(grammar[i], random);
      return _choice(topic, prompt, choices.split('|'), why, random);
    case Topic.words:
      final (word, same, choices) = _pick(wordMeanings[i], random);
      final words = choices.split(' ');
      return _choice(
        topic,
        'Which word means ${same ? 'the same as' : 'the opposite of'} '
            '"$word"?',
        words,
        '"${words.first}" means ${same ? 'nearly the same as' : 'the opposite of'} '
            '"$word".',
        random,
      );
    case Topic.reading:
      return _pick(
        passageQuestions(_pick(passages[i], random), random),
        random,
      );
    default:
      throw ArgumentError('$topic is not English');
  }
}

/// Every question about one story, in order.
List<Question> passageQuestions(Passage passage, Random random) => [
  for (final (prompt, choices, why) in passage.questions)
    _choice(
      Topic.reading,
      prompt,
      choices.split('|'),
      why,
      random,
      passage: '${passage.title}\n\n${passage.text}',
    ),
];
