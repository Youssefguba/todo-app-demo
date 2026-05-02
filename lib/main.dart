import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'flavors.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/di/injection.dart';
import 'core/di/router.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/remote/sync_service.dart';
import 'data/models/category_model.dart';
import 'data/models/todo_model.dart';
import 'domain/entities/enums.dart';
import 'firebase_options.dart';
import 'presentation/blocs/settings/settings_cubit.dart';



Future<void> main() async {
  F.appFlavor = Flavor.values.firstWhere(
        (element) => element.name == appFlavor,
  );

  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(TodoModelAdapter());
  Hive.registerAdapter(CategoryModelAdapter());

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await configureDependencies();

  final auth = FirebaseAuth.instance;
  if (auth.currentUser == null) {
    await auth.signInAnonymously();
  }

  getIt<SyncService>().startPeriodicSync();

  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});



  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<SettingsCubit>(),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (_, state) => MaterialApp.router(
          title: 'Todo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: switch (state.theme) {
            ThemePreference.system => ThemeMode.system,
            ThemePreference.light => ThemeMode.light,
            ThemePreference.dark => ThemeMode.dark,
          },
          routerConfig: appRouter,
        ),
      ),
    );
  }
}

// build bla bla app

/// Build App with AI
// 1. Write my ideas notes
// 2. Discuss with AI those ideas
// 3. Ask my clarifying questions
// 4. List the features for the app
// 5. Plan for those features - PRD
// 6. Execute each feature
// 7. Review the output