import 'package:material_ui/material_ui.dart';

const pitch = Color(0xFF14663A);
const gold = Color(0xFFFFC83D);
const ink = Color(0xFF10261A);

ThemeData appTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: pitch),
  scaffoldBackgroundColor: const Color(0xFFF2F7F1),
  appBarTheme: const AppBarTheme(
    backgroundColor: pitch,
    foregroundColor: Colors.white,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(64, 56),
      textStyle: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
);

/// Centres content and keeps it readable on tablets; scrolls on small phones.
class Screen extends StatelessWidget {
  const Screen({super.key, required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: title == null ? null : AppBar(title: Text(title!)),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

const headline = TextStyle(
  fontSize: 28,
  fontWeight: FontWeight.w800,
  color: ink,
);
const body = TextStyle(fontSize: 18, color: ink);
