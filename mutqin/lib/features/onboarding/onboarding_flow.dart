import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/mutqin_logo.dart';
import '../../state/app_state.dart';

/// Three lightweight steps: splash → welcome → permissions.
/// Guest usage is the default path; accounts are entirely optional.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _controller.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          Positioned(
            top: -120,
            left: -80,
            right: -80,
            height: 420,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [p.glacier.withOpacity(0.75), p.bg.withOpacity(0)],
                  radius: 0.9,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: const [
                      _SplashStep(),
                      _WelcomeStep(),
                      _PermissionsStep(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(S.page, 0, S.page, S.lg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: _page == i ? 22 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _page == i ? p.primary : p.stroke,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashStep extends StatelessWidget {
  const _SplashStep();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const MutqinLockup(size: 92),
          const SizedBox(height: 40),
          Text(
            'Your personal Qur\'an companion',
            style: TextStyle(fontSize: 15, color: p.muted),
          ),
          const SizedBox(height: 32),
          PrimaryButton(
            label: 'Get Started',
            expanded: false,
            onPressed: () {
              final state = context.findAncestorStateOfType<_OnboardingFlowState>();
              state?._next();
            },
          ),
        ],
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: S.page),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const MutqinLogo(size: 64),
          const SizedBox(height: 28),
          Text(
            'Welcome to Mutqin',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: p.text,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your personal Qur\'an companion for reading, memorization, revision and study.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.5, height: 1.5, color: p.muted),
          ),
          const SizedBox(height: 40),
          PrimaryButton(
            label: 'Continue as Guest',
            onPressed: () => context.read<AppState>().completeOnboarding(guest: true),
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Sign In',
            onPressed: () => _showAccountSheet(context, signIn: true),
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: 'Create Account',
            onPressed: () => _showAccountSheet(context, signIn: false),
          ),
          const SizedBox(height: 16),
          Text(
            'No account needed. Sign in only if you want sync and backups.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: p.muted.withOpacity(0.9)),
          ),
        ],
      ),
    );
  }

  void _showAccountSheet(BuildContext context, {required bool signIn}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AccountSheet(signIn: signIn),
    );
  }
}

class _PermissionsStep extends StatelessWidget {
  const _PermissionsStep();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final rows = [
      (Icons.mic_none_rounded, 'Microphone', 'For recording your recitation'),
      (Icons.notifications_none_rounded, 'Notifications', 'For revision reminders'),
      (Icons.folder_outlined, 'Storage', 'For Qur\'an audio and downloads'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: S.page),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: p.glacierSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.tune_rounded, color: p.primary, size: 28),
          ),
          const SizedBox(height: 24),
          Text(
            'Permissions',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: p.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'To give you the best experience, Mutqin needs a few permissions.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.5, color: p.muted),
          ),
          const SizedBox(height: 28),
          Container(
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(R.lg),
              border: Border.all(color: p.stroke),
            ),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.all(S.md),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: p.glacierSoft,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(rows[i].$1, size: 18, color: p.primary),
                        ),
                        const SizedBox(width: S.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rows[i].$2,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.text,
                                ),
                              ),
                              Text(
                                rows[i].$3,
                                style: TextStyle(fontSize: 12, color: p.muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < rows.length - 1) Divider(height: 1, color: p.stroke),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Continue',
            onPressed: () => context.read<AppState>().completeOnboarding(guest: true),
          ),
        ],
      ),
    );
  }
}

class _AccountSheet extends StatefulWidget {
  const _AccountSheet({required this.signIn});

  final bool signIn;

  @override
  State<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<_AccountSheet> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.read<AppState>();
    return Padding(
      padding: EdgeInsets.only(
        left: S.page,
        right: S.page,
        top: S.xl,
        bottom: MediaQuery.of(context).viewInsets.bottom + S.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.signIn ? 'Sign in' : 'Create account',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.text),
          ),
          const SizedBox(height: 6),
          Text(
            'Accounts unlock sync, backups, notes and playlists across devices.',
            style: TextStyle(fontSize: 13, color: p.muted, height: 1.4),
          ),
          const SizedBox(height: S.lg),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'Email'),
          ),
          const SizedBox(height: S.sm),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'Password'),
          ),
          const SizedBox(height: S.lg),
          PrimaryButton(
            label: widget.signIn ? 'Sign In' : 'Create Account',
            onPressed: () {
              Navigator.of(context).pop();
              app.completeOnboarding(
                guest: false,
                name: _email.text.split('@').first,
              );
            },
          ),
          const SizedBox(height: S.sm),
          Center(
            child: GhostButton(
              label: 'Continue as Guest instead',
              onPressed: () {
                Navigator.of(context).pop();
                app.completeOnboarding(guest: true);
              },
            ),
          ),
        ],
      ),
    );
  }
}
