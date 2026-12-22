import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../figures.dart';
import '../maths.dart';
import '../store.dart';
import '../theme.dart';
import 'round.dart';

/// Asks for the grown-up's PIN, choosing one the first time.
class ParentGate extends StatefulWidget {
  const ParentGate({super.key, required this.store});

  final Store store;

  @override
  State<ParentGate> createState() => _ParentGateState();
}

enum _Step { enter, choose, repeat, sum }

class _ParentGateState extends State<ParentGate> {
  final _text = TextEditingController();
  final _random = Random();
  late _Step _step = widget.store.pin == null ? _Step.choose : _Step.enter;
  String _chosen = '';
  String? _problem;
  late int _a, _b;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _go(_Step step, [String? problem]) => setState(() {
    _step = step;
    _problem = problem;
  });

  void _forgot() {
    _a = 120 + _random.nextInt(800);
    _b = 13 + _random.nextInt(80);
    _text.clear();
    _go(_Step.sum);
  }

  Future<void> _ok() async {
    final typed = _text.text;
    _text.clear();
    switch (_step) {
      case _Step.enter:
        typed == widget.store.pin
            ? _open()
            : _go(_Step.enter, 'That is not the PIN.');
      case _Step.choose:
        if (!RegExp(r'^\d{4}$').hasMatch(typed)) {
          return _go(_Step.choose, 'Use 4 numbers.');
        }
        _chosen = typed;
        _go(_Step.repeat);
      case _Step.repeat:
        if (typed != _chosen) {
          return _go(_Step.choose, 'Those did not match. Try again.');
        }
        await widget.store.setPin(typed);
        if (mounted) _open();
      case _Step.sum:
        typed == '${_a * _b}'
            ? _go(_Step.choose)
            : _go(_Step.enter, 'That was not right.');
    }
  }

  void _open() => Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(builder: (_) => ParentScreen(store: widget.store)),
  );

  @override
  Widget build(BuildContext context) => Screen(
    title: 'Grown-ups',
    children: [
      Text(
        switch (_step) {
          _Step.enter => 'Enter your PIN',
          _Step.choose => 'Choose a 4-number PIN',
          _Step.repeat => 'Type it once more',
          _Step.sum => 'To reset the PIN, what is $_a × $_b?',
        },
        style: headline.copyWith(fontSize: 24),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.number,
        obscureText: _step != _Step.sum,
        textAlign: TextAlign.center,
        style: headline,
        onSubmitted: (_) => _ok(),
      ),
      if (_problem case final problem?)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            problem,
            style: body.copyWith(color: coral),
            textAlign: TextAlign.center,
          ),
        ),
      const SizedBox(height: 16),
      GameButton(color: lime, onPressed: _ok, child: const Text('OK')),
      if (_step == _Step.enter)
        TextButton(onPressed: _forgot, child: const Text('Forgot the PIN?')),
    ],
  );
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _day(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// How the child is getting on.
class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key, required this.store});

  final Store store;

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  Store get store => widget.store;

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 18, 0, 8),
    child: Text(text, style: headline.copyWith(fontSize: 22)),
  );

  Widget _note(String text) => Text(text, style: body.copyWith(fontSize: 15));

  Future<void> _focus(Topic topic) async {
    await store.setFocus(store.focus == topic ? null : topic);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final mocks = store.mocks;
    final facts = store.weights.entries.toList()
      ..sort((a, b) => b.value - a.value);
    final mistakes = store.mistakes;
    return Screen(
      title: '${store.name}\'s progress',
      children: [
        _note('This stays on this device. It counts from this version on.'),
        _heading('Days practised'),
        _calendar(DateTime.now()),
        const SizedBox(height: 6),
        _note('A day counts after a round with $rightForADay or more right.'),
        _heading('Mock tests'),
        if (mocks.isEmpty)
          _note('None finished yet.')
        else
          for (final mock in mocks.take(8)) _mock(mock),
        _heading('Topics, weakest first'),
        _note(
          'Tap the target to practise a topic more: at least $focusQuestions of every '
          '10 questions in matches and mixed practice. Mock tests stay the '
          'same.',
        ),
        const SizedBox(height: 8),
        for (final score in store.topicScores) _topic(score),
        _heading('Tricky times tables'),
        if (facts.isEmpty)
          _note('None at the moment.')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final fact in facts.take(12))
                Panel(
                  padding: 8,
                  child: Text(fact.key.replaceFirst('x', ' × '), style: body),
                ),
            ],
          ),
        _heading('Recent mistakes'),
        if (mistakes.isEmpty) _note('None yet.'),
        for (final mistake in mistakes) _mistake(mistake),
      ],
    );
  }

  /// Four weeks, Monday to Sunday, the current one last.
  Widget _calendar(DateTime now) {
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    return Panel(
      padding: 10,
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 70),
              for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    day,
                    style: body.copyWith(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
          for (var week = 3; week >= 0; week--)
            _week(DateTime(monday.year, monday.month, monday.day - 7 * week)),
        ],
      ),
    );
  }

  Widget _week(DateTime monday) {
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    final count = days.where(store.playedOn).length;
    return Semantics(
      label: 'Week of ${_day(monday)}: $count days',
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(width: 70, child: _note(_day(monday))),
          for (final day in days)
            Expanded(
              child: Icon(
                store.playedOn(day)
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                size: 22,
                color: store.playedOn(day) ? lime : Colors.white38,
              ),
            ),
        ],
      ),
    );
  }

  Widget _mock(MockScore mock) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Panel(
      padding: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_day(mock.date), style: body),
              Text('${mock.right} out of 30', style: body),
            ],
          ),
          const SizedBox(height: 4),
          _note(
            [
              for (final subject in Subject.values)
                if (mock.subjects[subject.name] case final right?)
                  '${subject.label} $right/10',
            ].join('   '),
          ),
        ],
      ),
    ),
  );

  Widget _topic(TopicScore score) {
    final chosen = store.focus == score.topic;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: 10,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(score.topic.label, style: body),
                  Text(
                    score.total == 0
                        ? 'Not tried yet'
                        : '${score.weak ? 'Needs work: ' : ''}${score.right} '
                              'of the last ${score.total} right',
                    style: body.copyWith(
                      fontSize: 14,
                      color: score.weak ? coral : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: Key('focus-${score.topic.name}'),
              tooltip: chosen
                  ? 'Stop focusing on ${score.topic.label}'
                  : 'Focus on ${score.topic.label}',
              isSelected: chosen,
              color: chosen ? gold : Colors.white54,
              icon: Icon(chosen ? Icons.gps_fixed : Icons.gps_not_fixed),
              onPressed: () => _focus(score.topic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mistake(Mistake m) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Panel(
      padding: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _note('${m.topic.label}${m.story == null ? '' : ' • ${m.story}'}'),
          const SizedBox(height: 4),
          Text(m.prompt, style: body),
          if (m.row case final row?) _pictures(row),
          const SizedBox(height: 4),
          if (m.given == '')
            _note('Skipped or out of time')
          else if (m.drawn) ...[
            _note('Chose'),
            _pictures([m.given]),
          ] else
            Text('Said: ${m.given}', style: body.copyWith(color: coral)),
          if (m.drawn) ...[
            _note('Answer'),
            _pictures([m.answer]),
          ] else
            Text('Answer: ${m.answer}', style: body.copyWith(color: lime)),
        ],
      ),
    ),
  );

  Widget _pictures(List<String> codes) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [for (final code in codes) FigureCard(code, size: 40)],
  );
}
