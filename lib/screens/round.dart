import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../badges.dart';
import '../english.dart';
import '../figures.dart';
import '../league.dart';
import '../maths.dart';
import '../passages.dart';
import '../players.dart';
import '../questions.dart';
import '../reasoning.dart';
import '../sfx.dart';
import '../shot.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'review.dart';

enum RoundKind {
  /// Practice with no clock.
  training,

  /// Times tables against the clock, like the real Year 4 check.
  speed,

  /// Penalties, with a generous clock.
  match,

  /// A mock exam: one clock for everything, and no answers until the end.
  mock,
}

/// How long the whole mock test lasts.
const mockLength = Duration(minutes: 20);

/// How long a question may take, or null for no limit.
Duration? timeLimit(RoundKind kind, Question question, int level) =>
    switch (kind) {
      RoundKind.training => null,
      RoundKind.speed => const Duration(seconds: 6),
      RoundKind.mock => mockLength,
      RoundKind.match => Duration(
        seconds: question.passage != null
            ? 120
            : question.topic.subject == Subject.reasoning
            ? 90
            : question.topic == Topic.tables
            ? 25
            : (level < 3 ? 45 : 60),
      ),
    };

const questionsPerRound = 10;

/// How many of a mixed round go on the focus topic.
const focusQuestions = 4;

class RoundScreen extends StatefulWidget {
  const RoundScreen({
    super.key,
    required this.store,
    required this.kind,
    this.topic,
    this.random,
  });

  final Store store;
  final RoundKind kind;

  /// The one topic to practise, or null for a mix.
  final Topic? topic;
  final Random? random;

  @override
  State<RoundScreen> createState() => RoundScreenState();
}

class RoundScreenState extends State<RoundScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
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

  /// What was answered to each missed question in a mock, '' for nothing.
  final _given = <Question, String>{};
  CupResult? _cup;
  late final Season _season = widget.store.season;
  late final Kit _kit = kits[widget.store.kit];
  late final String _rival = _season.nameOf(_season.opponent, '');
  late final Kit _rivalKit =
      kits[(widget.store.kit + _season.opponent) % kits.length];
  late int _saves = _isMatch
      ? starSaves(widget.store.rating, _season.ratingOf(_season.opponent))
      : 0;
  bool _starSaved = false;

  /// The kicker and keeper for each question, never the same boy twice.
  late final List<(int, int)> _boys = List.generate(questions.length, (_) {
    final kicker = _random.nextInt(Shot.boys);
    final step = 1 + _random.nextInt(Shot.boys - 1);
    return (kicker, (kicker + step) % Shot.boys);
  });
  late final AnimationController _replay;
  bool _replaying = false;
  double _heard = 0;
  List<String> _newBadges = const [];
  DayReward? _reward;

  bool get _isMatch => widget.kind == RoundKind.match;
  bool get _isMock => widget.kind == RoundKind.mock;
  bool get _attacking => _index.isEven;
  bool get _open => _ready && !_finished && _correct == null && _lesson == null;

  /// The example to show before the current puzzle, if it is a new kind.
  Example? get _lesson {
    final kind = questions[_index].kind;
    if (kind == null) return null;
    return _again || !widget.store.taught.contains(kind)
        ? examples[kind]
        : null;
  }

  /// The child asked to see the example again.
  bool _again = false;

  Future<void> _understood() async {
    await widget.store.setTaught(questions[_index].kind!);
    if (!mounted) return;
    setState(() => _again = false);
    _startClock(resume: true);
  }

  @override
  void initState() {
    super.initState();
    Music.inRound = true;
    questions = _pickQuestions();
    _timer = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status != AnimationStatus.completed || !_open) return;
        _isMock ? _timeUp() : _submit();
      });
    _replay = AnimationController(vsync: this, duration: Shot.duration)
      ..addListener(_replaySounds)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _endReplay();
      });
    WidgetsBinding.instance.addObserver(this);
  }

  /// Makes the grown-up's chosen topic at least [focusQuestions] of a mix,
  /// taking over from its own subject first.
  void _addFocus(List<Topic> topics) {
    final focus = widget.store.focus;
    if (focus == null) return;
    var short = focusQuestions - topics.where((t) => t == focus).length;
    for (final sameSubject in [true, false]) {
      for (var i = 0; i < topics.length && short > 0; i++) {
        if (topics[i] == focus) continue;
        if ((topics[i].subject == focus.subject) != sameSubject) continue;
        topics[i] = focus;
        short--;
      }
    }
    topics.shuffle(_random);
  }

  /// Ten maths, ten English and ten puzzles, a subject at a time.
  List<Question> _mockPaper() {
    final asked = <String>{};
    List<Topic> of(Subject subject) => [
      for (final t in Topic.values)
        if (t.subject == subject && t != Topic.tables) t,
    ]..shuffle(_random);
    final level = widget.store.level(Topic.reading);
    final story = fresh(
      passages[level - 1],
      storyId,
      widget.store.seen,
      _random,
    ).single;
    final facts = pickFacts(widget.store.age, 2, widget.store.weights, _random);
    final puzzles = of(Subject.reasoning);
    return [
      for (final (a, b) in facts) _tableQuestion((a, b)),
      for (final topic in of(Subject.maths).take(8)) _newQuestion(topic, asked),
      ...passageQuestions(story, _random),
      for (final topic in [Topic.spelling, Topic.grammar, Topic.words])
        for (var i = 0; i < 2; i++) _newQuestion(topic, asked),
      for (final topic in [...puzzles, ...puzzles].take(10))
        _newQuestion(topic, asked),
    ];
  }

  List<Question> _pickQuestions() {
    if (_isMock) return _mockPaper();
    final only = widget.kind == RoundKind.speed ? Topic.tables : widget.topic;
    if (only == Topic.reading && !_isMatch) return _stories();
    final List<Topic> topics;
    if (only != null) {
      topics = List.filled(questionsPerRound, only);
    } else {
      // Two on the tables, three other maths, three English and two puzzles.
      List<Topic> some(Subject subject, int count) => ([
        for (final t in Topic.values)
          if (t.subject == subject && t != Topic.tables) t,
      ]..shuffle(_random)).take(count).toList();
      topics = [
        Topic.tables,
        Topic.tables,
        ...some(Subject.maths, 3),
        ...some(Subject.english, 3),
        ...some(Subject.reasoning, 2),
      ]..shuffle(_random);
      _addFocus(topics);
    }
    final facts = pickFacts(
      widget.store.age,
      topics.where((t) => t == Topic.tables).length,
      widget.store.weights,
      _random,
    ).iterator;
    final asked = <String>{};
    return [
      for (final topic in topics)
        if (topic == Topic.tables)
          _tableQuestion((facts..moveNext()).current)
        else
          _newQuestion(topic, asked),
    ];
  }

  /// Two stories at the child's level, with all their questions.
  List<Question> _stories() {
    final level = widget.store.level(Topic.reading);
    final stories = fresh(
      passages[level - 1],
      storyId,
      widget.store.seen,
      _random,
      2,
    );
    return [for (final story in stories) ...passageQuestions(story, _random)];
  }

  Question _tableQuestion((int, int) fact) => _isMatch
      ? matchQuestion(fact.$1, fact.$2, _random)
      : trainingQuestion(fact.$1, fact.$2);

  /// A question on [topic] that has not come up yet this round.
  Question _newQuestion(Topic topic, Set<String> asked) {
    Question make() => questionFor(
      topic,
      widget.store.level(topic),
      _random,
      widget.store.seen,
    );
    var question = make();
    for (var tries = 0; tries < 30 && !asked.add(question.key); tries++) {
      question = make();
    }
    return question;
  }

  Duration? get _limit => timeLimit(
    widget.kind,
    questions[_index],
    widget.store.level(questions[_index].topic),
  );

  void _startClock({bool resume = false}) {
    final limit = _limit;
    if (limit == null) return;
    _timer.duration = limit;
    // The clock waits while an example is showing.
    if (_lesson != null) return;
    _timer.forward(from: resume ? null : 0);
  }

  /// Plays the kick and the result as the replay reaches them.
  void _replaySounds() {
    bool passed(double moment) => _heard < moment && _replay.value >= moment;
    if (passed(Shot.kickAt)) Sfx.play(Sound.kick);
    if (passed(Shot.arriveAt)) {
      final good = _correct! || _starSaved;
      Sfx.play(
        _attacking && _correct!
            ? Sound.cheer
            : good
            ? Sound.kick
            : Sound.aww,
      );
    }
    _heard = _replay.value;
  }

  void _endReplay() {
    if (!_replaying) return;
    _replay.stop();
    setState(() => _replaying = false);
  }

  bool _artLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load the pictures before kick-off so nothing pops in mid-shot.
    if (_artLoaded || !_isMatch) return;
    _artLoaded = true;
    _shot().precache(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Don't let the clock run while the app is out of sight.
    if (!_open || _limit == null) return;
    state == AppLifecycleState.resumed ? _timer.forward() : _timer.stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer.dispose();
    _replay.dispose();
    Music.inRound = false;
    super.dispose();
  }

  void _kickOff() {
    if (_isMatch) Sfx.play(Sound.whistle);
    setState(() => _ready = true);
    _startClock();
  }

  void _press(String key) {
    if (!_open) return;
    setState(() {
      if (key == '⌫') {
        if (_typed.isNotEmpty) _typed = _typed.substring(0, _typed.length - 1);
      } else if (_typed.length < 5) {
        _typed += key;
      }
    });
  }

  void _choose(String choice) {
    if (!_open) return;
    _typed = choice;
    _submit();
  }

  void _submit() {
    if (!_open) return;
    if (!_isMock) _timer.stop();
    final question = questions[_index];
    // Leading zeros don't matter in a typed number.
    final correct = question.choices == null
        ? int.tryParse(_typed) == int.parse(question.answer)
        : _typed == question.answer;
    if (question.id case final id?) widget.store.recordSeen(id);
    final fact = question.fact;
    if (fact != null) {
      widget.store.recordAnswer(factKeyFor(fact.$1, fact.$2), correct);
    } else {
      widget.store.recordSkill(question.topic, correct);
    }
    widget.store.recordResult(question.topic, correct);
    if (!correct) _remember(question, _typed);
    if (_isMock) {
      if (correct) {
        _right++;
      } else {
        _miss(question, _typed);
      }
      _advance();
      return;
    }
    setState(() {
      _correct = correct;
      // A stronger squad's keeper can rescue a miss while defending.
      _starSaved = !correct && _isMatch && !_attacking && _saves > 0;
      if (_starSaved) _saves--;
      if (correct) {
        _right++;
        if (_isMatch && _attacking) _goalsFor++;
      } else {
        _missed.add(question);
        if (_isMatch && !_attacking && !_starSaved) _goalsAgainst++;
      }
    });
    if (!_isMatch) {
      Sfx.play(correct ? Sound.coin : Sound.aww);
      return;
    }
    setState(() => _replaying = true);
    _heard = 0;
    _replay.forward(from: 0);
  }

  void _miss(Question question, String given) {
    _missed.add(question);
    _given[question] = given;
  }

  /// Keeps a wrong answer for the parent area.
  void _remember(Question question, String given) => widget.store.addMistake(
    Mistake(
      topic: question.topic,
      prompt: question.prompt,
      given: given,
      answer: question.answer,
      story: question.passage?.split('\n').first,
      row: question.row,
      drawn: question.drawn,
    ),
  );

  /// Moves a mock test on, with its clock still running.
  void _advance() {
    if (_index + 1 >= questions.length) {
      _next();
      return;
    }
    setState(() {
      _index++;
      _typed = '';
    });
    _lesson == null ? _timer.forward() : _timer.stop();
  }

  void _skip() {
    if (!_open) return;
    widget.store.recordResult(questions[_index].topic, false);
    _remember(questions[_index], '');
    _miss(questions[_index], '');
    _advance();
  }

  void _timeUp() {
    for (final question in questions.skip(_index)) {
      _miss(question, '');
    }
    _finish();
  }

  /// The penalty for the current question.
  Shot _shot() {
    final squad = widget.store.squad;
    final mine = widget.store.kit;
    final theirs = (mine + _season.opponent) % kits.length;
    return Shot(
      kickerKit: _attacking ? mine : theirs,
      keeperKit: _attacking ? theirs : mine,
      kickerName: _attacking ? squad.last.name : 'Rivals',
      kickerNumber: _attacking ? squad.last.number : 9,
      goal:
          _correct != null &&
          (_attacking ? _correct! : !_correct! && !_starSaved),
      toRight: (_index ~/ 2 + _index).isEven,
      kickerBoy: _boys[_index].$1,
      keeperBoy: _boys[_index].$2,
    );
  }

  Future<void> _next() async {
    if (_index + 1 < questions.length) {
      setState(() {
        _index++;
        _typed = '';
        _correct = null;
      });
      if (_isMatch) _shot().precache(context);
      _startClock();
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    _timer.stop();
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
    Sfx.play(_isMatch && won ? Sound.cheer : Sound.coin);
    final before = earnedBadges(widget.store);
    await widget.store.addCoins(_earned);
    if (!_isMatch && _right == questions.length) {
      await widget.store.recordPerfectTraining();
    }
    if (_isMatch) {
      await widget.store.recordMatch(_goalsFor, _goalsAgainst);
    }
    final cup = _isMock
        ? await widget.store.recordMock(_right, DateTime.now(), {
            for (final subject in Subject.values)
              subject.name: _rightIn(subject),
          })
        : null;
    final reward = _right >= rightForADay
        ? await widget.store.recordPlay(DateTime.now())
        : null;
    final fresh = earnedBadges(widget.store).difference(before).toList();
    if (mounted) {
      setState(() {
        _cup = cup;
        _newBadges = fresh;
        _reward = reward;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.kind) {
      RoundKind.match => 'Match day',
      RoundKind.speed => 'Speed test',
      RoundKind.training => widget.topic?.label ?? 'Training',
      RoundKind.mock =>
        widget.store.wonCupThisWeek(DateTime.now()) && _cup?.wonCup != true
            ? 'Mock test'
            : 'Cup Final',
    };
    // Leaving a mock half way throws it away, so check first.
    return PopScope(
      canPop: !(_isMock && _ready && !_finished),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: _body(title),
    );
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave the test?'),
        content: const Text('Your answers so far will not be scored.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  Widget _body(String title) {
    if (_finished) return _fullTime(title);
    if (!_ready) return _intro(title);

    final question = questions[_index];
    if (_lesson case final lesson?) return _teach(title, lesson);
    final page = Screen(
      key: ValueKey(_index),
      title: '$title  ${_index + 1}/${questions.length}',
      children: [
        if (_isMatch) ...[_scoreboard(), const SizedBox(height: 6)],
        if (_isMatch && question.passage == null && !question.drawn) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 170,
              // Before the answer, a waiting scene; after it, the result.
              child: ShotScene(
                shot: _shot(),
                t: _correct == null ? 0 : 1,
                compact: true,
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
        if (_isMock)
          AnimatedBuilder(
            animation: _timer,
            builder: (_, _) => Text(
              '${question.topic.subject.label}  •  '
              '${(mockLength.inSeconds * (1 - _timer.value) / 60).ceil()} '
              'minutes left',
              style: body,
              textAlign: TextAlign.center,
            ),
          ),
        if (_limit != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AnimatedBuilder(
              animation: _timer,
              builder: (_, _) => LinearProgressIndicator(
                value: 1 - _timer.value,
                minHeight: 12,
                color: _timer.value > .66 ? coral : lime,
                backgroundColor: Colors.white24,
                semanticsLabel: 'Time left',
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (question.passage case final passage?) ...[
          Panel(padding: 12, child: Text(passage, style: body)),
          const SizedBox(height: 8),
        ],
        Panel(
          padding: 10,
          child: Text(
            question.prompt,
            style: question.prompt.length < 12
                ? headline.copyWith(fontSize: 46)
                : body.copyWith(fontSize: 19),
            textAlign: TextAlign.center,
          ),
        ),
        if (question.row case final row?) ...[
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final code in row) FigureCard(code, size: 64),
              if (question.kind == 'next') const FigureCard(null, size: 64),
            ],
          ),
        ],
        if (question.choices == null)
          Text(
            _typed.isEmpty ? '?' : _typed,
            key: const Key('typed'),
            style: headline.copyWith(fontSize: 40, color: gold),
            textAlign: TextAlign.center,
          )
        else
          const SizedBox(height: 10),
        if (_correct != null)
          ..._feedback(question)
        else if (question.drawn)
          _pictureChoices(question.choices!)
        else if (question.choices != null)
          _choices(question.choices!)
        else
          _keypad(),
        if (_isMock)
          TextButton(onPressed: _skip, child: const Text('Skip this one')),
        if (!_isMock && _correct == null && question.kind != null)
          TextButton(
            onPressed: () {
              _timer.stop();
              setState(() => _again = true);
            },
            child: const Text('Show me how'),
          ),
      ],
    );
    return Stack(
      children: [
        page,
        if (_replaying)
          Positioned.fill(
            child: ShotReplay(
              animation: _replay,
              shot: _shot(),
              banner: _message().toUpperCase(),
              good: _correct! || _starSaved,
              score: (_scoreText(before: true), _scoreText()),
              onSkip: _endReplay,
            ),
          ),
      ],
    );
  }

  String _scoreText({bool before = false}) {
    final goal = before && _shot().goal ? 1 : 0;
    return '${_goalsFor - (_attacking ? goal : 0)} - '
        '${_goalsAgainst - (_attacking ? 0 : goal)}';
  }

  String _message() => switch ((_isMatch, _attacking, _correct!)) {
    (false, _, true) => 'Correct!',
    (false, _, false) => 'Not this time.',
    (true, true, true) => 'GOAL!',
    (true, true, false) => 'Saved!',
    (true, false, true) => 'Great save!',
    (true, false, false) => _starSaved ? '⭐ Star save!' : 'They scored.',
  };

  Widget _intro(String title) => Screen(
    title: title,
    children: [
      if (_isMatch) ...[
        Row(
          children: [
            for (final (kit, name, rating) in [
              (_kit, widget.store.clubName, widget.store.rating),
              (_rivalKit, _rival, _season.ratingOf(_season.opponent)),
            ])
              Expanded(
                child: Column(
                  children: [
                    Shirt(kit: kit, size: 100),
                    Text(
                      name,
                      style: headline.copyWith(fontSize: 20),
                      textAlign: TextAlign.center,
                    ),
                    Text('Rating $rating', style: body),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
      ],
      Panel(
        child: Text(
          switch (widget.kind) {
            RoundKind.match =>
              'You attack, then you defend. Get it right to score or to stop '
                  'their shot. Harder questions get more time.'
                  '${_saves > 0 ? '\n\n⭐ Your stars give you $_saves bonus ${_saves == 1 ? 'save' : 'saves'}!' : ''}',
            RoundKind.speed =>
              '10 times tables. You have 6 seconds for each one. Type the '
                  'answer and press the tick.',
            RoundKind.training =>
              '${questions.length} questions and no clock. Take your time and '
                  'think it through.',
            RoundKind.mock =>
              '${questions.length} questions in ${mockLength.inMinutes} '
                  'minutes: maths, English, then puzzles. You find out how '
                  'you did at the end. Skip any you are stuck on.'
                  '${widget.store.wonCupThisWeek(DateTime.now()) ? '\n\nYou have this week\'s cup. This one is for practice.' : '\n\nGet $cupPassMark right to win this week\'s cup and $cupCoins coins. Beat your best for $bestCoins more.'}'
                  '${widget.store.bestMock > 0 ? '\n\nYour best: ${widget.store.bestMock} out of ${questions.length}.' : ''}',
          },
          style: body,
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: 20),
      GameButton(
        color: lime,
        height: 68,
        onPressed: _kickOff,
        child: const Text('Kick off'),
      ),
    ],
  );

  Widget _scoreboard() => Panel(
    padding: 8,
    child: Row(
      children: [
        Expanded(
          child: Text(
            widget.store.clubName,
            style: body,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(_scoreText(), style: headline.copyWith(color: gold)),
        ),
        Expanded(
          child: Text(_rival, style: body, overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );

  Widget _choices(List<String> choices) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final choice in choices)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GameButton(
            key: Key('choice-$choice'),
            color: const Color(0xFFE8ECFF),
            onPressed: () => _choose(choice),
            child: Text(choice),
          ),
        ),
    ],
  );

  Widget _teach(String title, Example lesson) => Screen(
    title: title,
    children: [
      Text(
        'How it works: ${lesson.title}',
        style: headline,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 12),
      Panel(child: Text(lesson.text, style: body)),
      if (lesson.row case final row?) ...[
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [for (final code in row) FigureCard(code, size: 56)],
        ),
      ],
      if (lesson.answer case final answer?) ...[
        const SizedBox(height: 10),
        const Text('Answer', style: body, textAlign: TextAlign.center),
        Center(child: FigureCard(answer, size: 56)),
      ],
      const SizedBox(height: 18),
      GameButton(
        color: lime,
        onPressed: _understood,
        child: const Text('I get it'),
      ),
    ],
  );

  Widget _pictureChoices(List<String> choices) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 14,
    runSpacing: 14,
    children: [
      for (final choice in choices)
        Semantics(
          button: true,
          child: GestureDetector(
            key: Key('choice-$choice'),
            onTap: () => _choose(choice),
            child: FigureCard(choice, size: 96),
          ),
        ),
    ],
  );

  Widget _keypad() => Column(
    children: [
      for (final row in const [
        ['1', '2', '3'],
        ['4', '5', '6'],
        ['7', '8', '9'],
        ['⌫', '0', '✓'],
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              for (final key in row)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GameButton(
                      height: 50,
                      color: key == '✓'
                          ? lime
                          : key == '⌫'
                          ? coral
                          : const Color(0xFFE8ECFF),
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
        ),
    ],
  );

  List<Widget> _feedback(Question question) {
    final correct = _correct!;
    final message = _message();
    return [
      TweenAnimationBuilder<double>(
        key: ValueKey('result-$_index'),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.elasticOut,
        builder: (_, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Text(
          message,
          style: headline.copyWith(
            fontSize: 38,
            color: correct || _starSaved ? lime : coral,
          ),
          textAlign: TextAlign.center,
        ),
      ),
      if (!correct) ...[
        const SizedBox(height: 8),
        if (question.drawn) ...[
          const Text('The answer', style: body, textAlign: TextAlign.center),
          Center(child: FigureCard(question.answer, size: 80)),
          const SizedBox(height: 8),
        ],
        Panel(
          child: Text(
            question.drawn
                ? question.explanation
                : 'The answer is ${question.answer}. ${question.explanation}',
            style: body,
            textAlign: TextAlign.center,
          ),
        ),
      ],
      // After any full-screen replay, so it can be seen.
      if (question.unfold case final unfold? when !_replaying) ...[
        const SizedBox(height: 10),
        Center(child: UnfoldView(unfold, key: ValueKey('unfold-$_index'))),
      ],
      const SizedBox(height: 16),
      GameButton(onPressed: _next, child: const Text('Next')),
    ];
  }

  int _rightIn(Subject subject) => questions
      .where((q) => q.topic.subject == subject && !_given.containsKey(q))
      .length;

  List<Widget> _mockResult() => [
    if (_cup case final cup?) ...[
      if (cup.wonCup)
        Text(
          'You won the cup! +${cup.coins} coins',
          style: headline.copyWith(color: gold),
          textAlign: TextAlign.center,
        ),
      if (cup.newBest)
        Text(
          'A new best score!',
          style: headline.copyWith(fontSize: 22, color: lime),
          textAlign: TextAlign.center,
        ),
      const SizedBox(height: 10),
    ],
    Panel(
      child: Text(
        [
          for (final subject in Subject.values)
            '${subject.label}: ${_rightIn(subject)}'
                ' out of ${questions.where((q) => q.topic.subject == subject).length}',
        ].join('\n'),
        style: body,
        textAlign: TextAlign.center,
      ),
    ),
    const SizedBox(height: 10),
  ];

  Widget _fullTime(String title) {
    final won = _goalsFor > _goalsAgainst;
    final result = !_isMatch
        ? 'You got $_right out of ${questions.length}'
        : '${won
              ? 'You won'
              : _goalsFor == _goalsAgainst
              ? 'A draw'
              : 'You lost'}: $_goalsFor - $_goalsAgainst';
    return Screen(
      title: title,
      overlay: (_isMatch ? won : (_cup?.wonCup ?? _right >= 8 && !_isMock))
          ? const Confetti()
          : null,
      children: [
        const Icon(Icons.emoji_events, size: 120, color: gold),
        Text(result, style: headline, textAlign: TextAlign.center),
        const SizedBox(height: 10),
        Center(child: Coins(_earned, size: 36)),
        const SizedBox(height: 16),
        if (_isMock) ..._mockResult(),
        if (_reward case final reward?) ...[
          Text(
            reward.goalMet
                ? 'Weekly goal reached! +${reward.coins} coins'
                : 'Played today! +${reward.coins} coins',
            style: headline.copyWith(fontSize: 22, color: gold),
            textAlign: TextAlign.center,
          ),
          if (reward.player case final player?)
            Text(
              '${player.name} has joined your squad!',
              style: headline.copyWith(fontSize: 22, color: sky),
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 10),
        ],
        for (final badge in _newBadges)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'New badge: $badge!',
              style: headline.copyWith(fontSize: 22, color: lime),
              textAlign: TextAlign.center,
            ),
          ),
        if (_isMock && _missed.isNotEmpty)
          GameButton(
            color: sky,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ReviewScreen(missed: _missed, given: _given),
              ),
            ),
            child: const Text('Check my mistakes'),
          )
        else
          Panel(
            child: Text(
              _missed.isEmpty
                  ? 'Every answer right. Brilliant!'
                  : 'Practise next:\n${_missed.take(3).map((q) => q.fact == null ? q.topic.label : '${q.fact!.$1} × ${q.fact!.$2} = ${q.fact!.$1 * q.fact!.$2}').toSet().join('\n')}',
              style: body,
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 20),
        GameButton(
          color: lime,
          onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
          child: const Text('Back to the club'),
        ),
      ],
    );
  }
}
