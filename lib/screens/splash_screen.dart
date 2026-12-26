<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final auth = context.read<AuthProvider>();
    final history = context.read<HistoryProvider>();
    final patient = context.read<PatientProvider>();
    await Future.wait([
      auth.load(),
      Future<void>.delayed(const Duration(milliseconds: 1800)),
    ]);
    // Muat data milik akun yang sedang masuk (terpisah per akun).
    await history.loadFor(auth.scopeId);
    await patient.loadFor(auth.scopeId);
    if (!mounted) return;

    final Widget next;
    if (!auth.onboardingDone) {
      next = const OnboardingScreen();
    } else if (auth.hasSession) {
      next = const MainShell();
    } else {
      next = const LoginScreen();
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.monitor_heart_outlined,
                    size: 60, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              Text('SiBunda',
                  style: AppText.display(color: AppColors.onPrimary)
                      .copyWith(fontSize: 32)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Sistem pakar identifikasi dini risiko kehamilan',
                  textAlign: TextAlign.center,
                  style: AppText.body(color: AppColors.onPrimary),
                ),
              ),
              const Spacer(),
              Text(
                'Metode Certainty Factor • Android',
                style: AppText.caption(color: AppColors.onPrimary),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
=======
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final auth = context.read<AuthProvider>();
    final history = context.read<HistoryProvider>();
    final patient = context.read<PatientProvider>();
    await Future.wait([
      auth.load(),
      Future<void>.delayed(const Duration(milliseconds: 1800)),
    ]);
    // Muat data milik akun yang sedang masuk (terpisah per akun).
    await history.loadFor(auth.scopeId);
    await patient.loadFor(auth.scopeId);
    if (!mounted) return;

    final Widget next;
    if (!auth.onboardingDone) {
      next = const OnboardingScreen();
    } else if (auth.hasSession) {
      next = const MainShell();
    } else {
      next = const LoginScreen();
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.monitor_heart_outlined,
                    size: 60, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              Text('SiBunda',
                  style: AppText.display(color: AppColors.onPrimary)
                      .copyWith(fontSize: 32)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Sistem pakar identifikasi dini risiko kehamilan',
                  textAlign: TextAlign.center,
                  style: AppText.body(color: AppColors.onPrimary),
                ),
              ),
              const Spacer(),
              Text(
                'Metode Certainty Factor • Android',
                style: AppText.caption(color: AppColors.onPrimary),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
