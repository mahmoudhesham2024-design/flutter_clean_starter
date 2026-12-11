import 'dart:developer' as developer;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'features/live_tasks/presentation/bloc/live_tasks_bloc.dart';
import 'features/live_tasks/presentation/bloc/live_tasks_event.dart';
import 'features/live_tasks/presentation/pages/live_tasks_page.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, stackTrace) {
    developer.log(
      'Firebase initialization skipped or failed. '
      'Run `flutterfire configure` to connect Cloud Firestore.',
      name: 'StarterApp',
      error: e,
      stackTrace: stackTrace,
    );
  }
  await di.init();
  runApp(const StarterApp());
}

/// Root widget for the real-time Firestore task board built on
/// `flutter_clean_starter`.
class StarterApp extends StatelessWidget {
  const StarterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live Task Board',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: BlocProvider<LiveTasksBloc>(
        create: (_) =>
            di.sl<LiveTasksBloc>()..add(const LiveTasksSubscriptionRequested()),
        child: const LiveTasksPage(),
      ),
    );
  }
}
