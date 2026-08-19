import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/task_provider.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'services/connectivity_service.dart';
import 'services/firestore_service.dart';
import 'services/local_storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase must be reachable-or-not gracefully: if init fails (e.g. no
  // internet on first launch), the app still boots and runs fully offline
  // off local storage. Firestore calls made later will simply fail and be
  // retried by SyncService once connectivity returns.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init failed, continuing offline-only: $e');
  }

  runApp(const TaskManagerApp());
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskProvider(
        localStorage: LocalStorageService(),
        firestoreService: FirestoreService(),
        connectivityService: ConnectivityService(),
      )..init(),
      child: MaterialApp(
        title: 'Task Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const _RootRouter(),
      ),
    );
  }
}

/// Waits for [TaskProvider] to finish its initial local-storage load, then
/// routes to onboarding (first launch) or straight into the app.
class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    if (provider.screenState == ScreenState.loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    // loaded / empty / error all fall through here — TaskListScreen already
    // renders its own ErrorStateView with a retry button for the error case.
    return provider.hasSeenOnboarding ? const MainShell() : const OnboardingScreen();
  }
}
