import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home.dart';
import 'screens/welcome.dart';
import 'sfx.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Lilita One',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final store = await Store.load();
  Sfx.muted = store.muted;
  await Sfx.init();
  Music.off = store.musicOff;
  await Music.init();
  AppLifecycleListener(
    onStateChange: (state) => Music.hidden = state != AppLifecycleState.resumed,
  );
  runApp(LearningChampionApp(store: store));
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
