import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/onboarding/onboarding_flow.dart';
import 'features/shell/main_shell.dart';
import 'state/app_state.dart';
import 'core/widgets/phone_frame.dart';


class MutqinApp extends StatelessWidget {
  const MutqinApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return MaterialApp(
      title: 'Mutqin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: appState.themeMode,
       builder: (context, child) =>
            PhoneFrame(child: child ?? const SizedBox.shrink()),
       home: const _RootGate(),
    );
  }
}

/// Guest-first: the app is usable immediately, onboarding is a single screen
/// that can be skipped entirely.
class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final done = context.select<AppState, bool>((s) => s.onboardingComplete);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: done
          ? const MainShell(key: ValueKey('shell'))
          : const OnboardingFlow(key: ValueKey('onboarding')),
    );
  }
}
