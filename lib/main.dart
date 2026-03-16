import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = await AppState.bootstrap();
  runApp(MyApp(appState: appState));
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ChecklistApp(appState: appState);
  }
}
