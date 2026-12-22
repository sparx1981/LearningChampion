import 'package:material_ui/material_ui.dart';

import 'screens/home.dart';
import 'screens/welcome.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(LearningChampionApp(store: await Store.load()));
}

class LearningChampionApp extends StatelessWidget {
  const LearningChampionApp({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Learning Champion',
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    home: store.name == null
        ? WelcomeScreen(store: store)
        : HomeScreen(store: store),
  );
}
