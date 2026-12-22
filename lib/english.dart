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
  required String id,
}) => Question(
  id: id,
  topic: topic,
  prompt: prompt,
  // The right answer is written first in every bank.
  answer: choices.first,
  choices: [...choices]..shuffle(random),
  explanation: explanation,
  passage: passage,
);

String spellingId(String entry) => 'spell:${entry.split(' ').first}';
String grammarId((String, String, String) entry) =>
    'grammar:${entry.$1}|${entry.$2}';
String wordId((String, bool, String) entry) => 'word:${entry.$1}:${entry.$2}';
String storyId(Passage story) => 'story:${story.title}';

/// [count] different entries, those never seen first. Once everything has been
/// seen, the ones seen longest ago come back. [seen] runs from oldest to
/// newest.
List<T> fresh<T>(
  List<T> bank,
  String Function(T) id,
  List<String> seen,
  Random random, [
  int count = 1,
]) {
  final when = {for (var i = 0; i < seen.length; i++) seen[i]: i};
  final unseen = [
    for (final e in bank)
      if (!when.containsKey(id(e))) e,
  ]..shuffle(random);
  if (unseen.length >= count) return unseen.take(count).toList();
  final old = [
    for (final e in bank)
      if (when.containsKey(id(e))) e,
  ]..sort((a, b) => when[id(a)]! - when[id(b)]!);
  // Mix up the older half, so the order is not the same as last time.
  final pool = old.take(max(count, old.length ~/ 2)).toList()..shuffle(random);
  return [...unseen, ...pool].take(count).toList();
}

Question englishQuestion(
  Topic topic,
  int level,
  Random random, [
  List<String> seen = const [],
]) {
  final i = level.clamp(1, maxLevel) - 1;
  switch (topic) {
    case Topic.spelling:
      final entry = fresh(spellings[i], spellingId, seen, random).single;
      final words = entry.split(' ');
      return _choice(
        id: spellingId(entry),
        topic,
        'Which spelling is right?',
        words,
        'Say it in parts and picture the letters.',
        random,
      );
    case Topic.grammar:
      final entry = fresh(grammar[i], grammarId, seen, random).single;
      final (prompt, choices, why) = entry;
      return _choice(
        topic,
        prompt,
        choices.split('|'),
        why,
        random,
        id: grammarId(entry),
      );
    case Topic.words:
      final entry = fresh(wordMeanings[i], wordId, seen, random).single;
      final (word, same, choices) = entry;
      final words = choices.split(' ');
      return _choice(
        id: wordId(entry),
        topic,
        'Which word means ${same ? 'the same as' : 'the opposite of'} '
            '"$word"?',
        words,
        '"${words.first}" means ${same ? 'nearly the same as' : 'the opposite of'} '
            '"$word".',
        random,
      );
    case Topic.reading:
      final story = fresh(passages[i], storyId, seen, random).single;
      return _pick(passageQuestions(story, random), random);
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
      id: storyId(passage),
    ),
];
