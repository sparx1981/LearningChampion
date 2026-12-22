import 'package:material_ui/material_ui.dart';

import '../figures.dart';
import '../questions.dart';
import '../theme.dart';

/// Goes through what was missed in a mock test.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.missed, required this.given});

  final List<Question> missed;
  final Map<Question, String> given;

  Widget _pictures(List<String> codes) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 6,
    runSpacing: 6,
    children: [for (final code in codes) FigureCard(code, size: 48)],
  );

  @override
  Widget build(BuildContext context) => Screen(
    title: 'My mistakes',
    children: [
      for (final question in missed)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (question.passage case final passage?)
                  Material(
                    type: MaterialType.transparency,
                    child: ExpansionTile(
                      title: const Text('Read the story again', style: body),
                      children: [Text(passage, style: body)],
                    ),
                  ),
                Text(question.prompt, style: body, textAlign: TextAlign.center),
                if (question.row case final row?) ...[
                  const SizedBox(height: 6),
                  _pictures(row),
                ],
                const SizedBox(height: 8),
                if (given[question] == '')
                  const Text(
                    'You skipped this one.',
                    style: body,
                    textAlign: TextAlign.center,
                  )
                else if (question.drawn) ...[
                  const Text(
                    'You chose',
                    style: body,
                    textAlign: TextAlign.center,
                  ),
                  _pictures([given[question]!]),
                ] else
                  Text(
                    'You said: ${given[question]}',
                    style: body.copyWith(color: coral),
                    textAlign: TextAlign.center,
                  ),
                if (question.drawn) ...[
                  const Text(
                    'The answer',
                    style: body,
                    textAlign: TextAlign.center,
                  ),
                  _pictures([question.answer]),
                ] else
                  Text(
                    'The answer: ${question.answer}',
                    style: body.copyWith(color: lime),
                    textAlign: TextAlign.center,
                  ),
                if (question.unfold case final unfold?) ...[
                  const SizedBox(height: 8),
                  Center(child: UnfoldView(unfold, size: 100)),
                ],
                const SizedBox(height: 6),
                Text(
                  question.explanation,
                  style: body.copyWith(fontSize: 15),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
