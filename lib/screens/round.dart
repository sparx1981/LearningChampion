import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../questions.dart';
import '../store.dart';
import '../theme.dart';

enum RoundKind {
  // The real Year 4 check allows 6 seconds. Stories need longer to read.
  training(Duration(seconds: 6)),
  match(Duration(seconds: 25));

  const RoundKind(this.timeLimit);

  final Duration timeLimit;
}

const questionsPerRound = 10;

class RoundScreen extends StatefulWidget {
  const RoundScreen({
    super.key,
    required this.store,
    required this.kind,
    this.random,
  });

  final Store store;
  final RoundKind kind;
  final Random? random;

  @override
  State<RoundScreen> createState() => RoundScreenState();
}

class RoundScreenState extends State<RoundScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Random _random = widget.random ?? Random();
  late final List<Question> questions;
  late final AnimationController _timer;

  int _index = 0;
  String _typed = '';
  bool? _correct; // null while the question is open
  bool _ready = false; // true once "Kick off" is pressed
  bool _finished = false;
  int _right = 0, _goalsFor = 0, _goalsAgainst = 0, _earned = 0;
  final _missed = <Question>[];

  bool get _isMatch => widget.kind == RoundKind.match;
  bool get _attacking => _index.isEven;
  bool get _open => _ready && !_finished && _correct == null;

  @override
  void initState() {
    super.initState();
    final facts = pickFacts(
      widget.store.age,
      questionsPerRound,
      widget.store.weights,
      _random,
    );
    questions = [
      for (final (a, b) in facts)
        _isMatch ? matchQuestion(a, b, _random) : trainingQuestion(a, b),
    ];
    _timer = AnimationController(vsync: this, duration: widget.kind.timeLimit)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && _open) _submit();
      });
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Don't let the clock run while the app is out of sight.
    if (!_open) return;
    state == AppLifecycleState.resumed ? _timer.forward() : _timer.stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer.dispose();
    super.dispose();
  }

  void _kickOff() {
    setState(() => _ready = true);
    _timer.forward(from: 0);
  }

  void _press(String key) {
    if (!_open) return;
    setState(() {
      if (key == '⌫') {
        if (_typed.isNotEmpty) _typed = _typed.substring(0, _typed.length - 1);
      } else if (_typed.length < 3) {
        _typed += key;
      }
    });
  }

  void _submit() {
    if (!_open) return;
    _timer.stop();
    final question = questions[_index];
    final correct = int.tryParse(_typed) == question.answer;
    widget.store.recordAnswer(question.factKey, correct);
    setState(() {
      _correct = correct;
      if (correct) {
        _right++;
        if (_isMatch && _attacking) _goalsFor++;
      } else {
        _missed.add(question);
        if (_isMatch && !_attacking) _goalsAgainst++;
      }
    });
  }

  Future<void> _next() async {
    if (_index + 1 < questions.length) {
      setState(() {
        _index++;
        _typed = '';
        _correct = null;
      });
      _timer.forward(from: 0);
      return;
    }
    // One coin per right answer, plus a bonus for the match result.
    final won = _goalsFor > _goalsAgainst;
    final bonus = !_isMatch
        ? 0
        : won
        ? 10
        : _goalsFor == _goalsAgainst
        ? 3
        : 0;
    setState(() {
      _finished = true;
      _earned = _right + bonus;
    });
    await widget.store.addCoins(_earned);
    if (_isMatch) await widget.store.recordMatch(won: won);
  }

  @override
  Widget build(BuildContext context) {
    final title = _isMatch ? 'Match day' : 'Training';
    if (_finished) return _fullTime(title);
    if (!_ready) {
      return Screen(
        title: title,
        children: [
          Text(
            _isMatch
                ? 'You attack, then you defend. Get it right to score or to '
                      'stop their shot. You have 25 seconds each time.'
                : '10 times tables. You have 6 seconds for each one. Type the '
                      'answer and press the tick.',
            style: body,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _kickOff, child: const Text('Kick off')),
        ],
      );
    }

    final question = questions[_index];
    return Screen(
      title: '$title  ${_index + 1}/${questions.length}',
      children: [
        if (_isMatch) ...[
          Text(
            '${widget.store.name} FC  $_goalsFor - $_goalsAgainst  Rivals',
            style: headline.copyWith(fontSize: 22),
            textAlign: TextAlign.center,
          ),
          Text(
            _attacking ? 'Your attack!' : 'Defend!',
            style: body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
        ],
        AnimatedBuilder(
          animation: _timer,
          builder: (_, _) => LinearProgressIndicator(
            value: 1 - _timer.value,
            minHeight: 10,
            semanticsLabel: 'Time left',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          question.prompt,
          style: _isMatch ? body.copyWith(fontSize: 22) : headline,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          _typed.isEmpty ? '?' : _typed,
          key: const Key('typed'),
          style: headline.copyWith(fontSize: 44, color: pitch),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        if (_correct == null) _keypad() else ..._feedback(question),
      ],
    );
  }

  Widget _keypad() => Column(
    children: [
      for (final row in const [
        ['1', '2', '3'],
        ['4', '5', '6'],
        ['7', '8', '9'],
        ['⌫', '0', '✓'],
      ])
        Row(
          children: [
            for (final key in row)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: FilledButton.tonal(
                    onPressed: key == '✓'
                        ? (_typed.isEmpty ? null : _submit)
                        : () => _press(key),
                    child: switch (key) {
                      '⌫' => const Icon(
                        Icons.backspace_outlined,
                        semanticLabel: 'Delete',
                      ),
                      '✓' => const Icon(
                        Icons.check,
                        semanticLabel: 'Enter answer',
                      ),
                      _ => Text(key),
                    },
                  ),
                ),
              ),
          ],
        ),
    ],
  );

  List<Widget> _feedback(Question question) {
    final correct = _correct!;
    final message = switch ((_isMatch, _attacking, correct)) {
      (false, _, true) => 'Correct!',
      (false, _, false) => 'Not this time.',
      (true, true, true) => 'GOAL!',
      (true, true, false) => 'Missed!',
      (true, false, true) => 'Great save!',
      (true, false, false) => 'They scored.',
    };
    return [
      Text(message, style: headline, textAlign: TextAlign.center),
      if (!correct) ...[
        const SizedBox(height: 8),
        Text(
          'The answer is ${question.answer}. ${question.explanation}',
          style: body,
          textAlign: TextAlign.center,
        ),
      ],
      const SizedBox(height: 16),
      FilledButton(onPressed: _next, child: const Text('Next')),
    ];
  }

  Widget _fullTime(String title) {
    final result = !_isMatch
        ? 'You got $_right out of ${questions.length}'
        : '${_goalsFor > _goalsAgainst
              ? 'You won'
              : _goalsFor == _goalsAgainst
              ? 'A draw'
              : 'You lost'}: $_goalsFor - $_goalsAgainst';
    return Screen(
      title: title,
      children: [
        const Icon(Icons.emoji_events, size: 88, color: gold),
        Text(result, style: headline, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(
          '+$_earned coins',
          style: headline.copyWith(color: pitch),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          _missed.isEmpty
              ? 'Every answer right. Brilliant!'
              : 'Practise next: ${_missed.take(3).map((q) => '${q.a} × ${q.b} = ${q.a * q.b}').join(',  ')}',
          style: body,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to the club'),
        ),
      ],
    );
  }
}
