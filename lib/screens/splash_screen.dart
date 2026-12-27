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

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  // Pop-in logo dengan efek detak jantung ringan seperti animasi pembuka modern.
  late final Animation<double> _logoScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 0.62, end: 1.08)
          .chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.08, end: 0.96)
          .chain(CurveTween(curve: Curves.easeInOut)),
      weight: 16,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 0.96, end: 1.05)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 16,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.05, end: 1.0)
          .chain(CurveTween(curve: Curves.easeInOut)),
      weight: 38,
    ),
  ]).animate(_controller);

  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
  );

  // Gelombang cahaya halus memancar keluar saat logo berdetak.
  late final Animation<double> _ripple = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.18, 0.78, curve: Curves.easeOutCubic),
  );

  // Kilau shimmer diagonal melintasi logo (mirip intro YouTube).
  late final Animation<double> _shimmer = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.32, 0.78, curve: Curves.easeInOutCubic),
  );

  late final Animation<double> _textFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.36, 0.72, curve: Curves.easeOut),
  );

  late final Animation<Offset> _textSlide = Tween<Offset>(
    begin: const Offset(0, 0.22),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.36, 0.74, curve: Curves.easeOutCubic),
  ));

  late final Animation<double> _barProgress = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.20, 0.96, curve: Curves.easeInOutCubic),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    final auth = context.read<AuthProvider>();
    final history = context.read<HistoryProvider>();
    final patient = context.read<PatientProvider>();

    // Jalankan pemuatan data paralel dengan animasi pembuka ~950ms.
    final dataLoad = auth.load().then((_) => Future.wait([
          history.loadFor(auth.scopeId),
          patient.loadFor(auth.scopeId),
        ]));

    await Future.wait([
      dataLoad,
      _controller.forward(from: _controller.value).orCancel.catchError((_) {}),
    ]);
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
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => next,
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
      ),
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
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final rippleScale = 0.72 + (_ripple.value * 0.78);
                  final rippleOpacity = (1.0 - _ripple.value) * 0.30;
                  final shimmerPos = -1.2 + (_shimmer.value * 2.4);

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_ripple.value > 0 && _ripple.value < 1)
                        Transform.scale(
                          scale: rippleScale,
                          child: Container(
                            width: 148,
                            height: 148,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.onPrimary
                                    .withValues(alpha: rippleOpacity),
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                      Opacity(
                        opacity: _logoFade.value,
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: ShaderMask(
                            blendMode: BlendMode.srcATop,
                            shaderCallback: (bounds) => LinearGradient(
                              begin: Alignment(shimmerPos - 0.35, -0.8),
                              end: Alignment(shimmerPos + 0.35, 0.8),
                              colors: const [
                                Color(0x00FFFFFF),
                                Color(0x66FFE4EC),
                                Color(0x00FFFFFF),
                              ],
                              stops: const [0.25, 0.5, 0.75],
                            ).createShader(bounds),
                            child: child,
                          ),
                        ),
                      ),
                    ],
                  );
                },
                child: Image.asset(
                  'assets/icon/app_icon_foreground.png',
                  width: 196,
                  height: 196,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
              const SizedBox(height: 6),
              SlideTransition(
                position: _textSlide,
                child: FadeTransition(
                  opacity: _textFade,
                  child: Column(
                    children: [
                      Text(
                        'SiBunda',
                        style: AppText.display(color: AppColors.onPrimary)
                            .copyWith(
                          fontSize: 32,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'Sistem pakar identifikasi dini risiko kehamilan',
                          textAlign: TextAlign.center,
                          style: AppText.body(color: AppColors.onPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: _textFade,
                child: Column(
                  children: [
                    SizedBox(
                      width: 120,
                      height: 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: AnimatedBuilder(
                          animation: _barProgress,
                          builder: (context, _) => LinearProgressIndicator(
                            value: _barProgress.value,
                            backgroundColor: AppColors.onPrimarySoft,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Metode Certainty Factor • Android',
                      style: AppText.caption(color: AppColors.onPrimary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
