<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';

class _Page {
  const _Page(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final String body;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _Page(
      Icons.monitor_heart_outlined,
      'Kenali Risiko Kehamilan Sejak Dini',
      'Skrining sederhana membantu Bunda mengenali tanda yang perlu diperhatikan selama kehamilan.',
    ),
    _Page(
      Icons.fact_check_outlined,
      'Jawab Gejala, Sistem yang Menghitung',
      'Pilih seberapa yakin Bunda mengalami setiap gejala. Sistem menghitungnya dengan metode Certainty Factor.',
    ),
    _Page(
      Icons.verified_user_outlined,
      'Dapatkan Hasil dan Langkah Lanjut',
      'Lihat tingkat risiko, rincian perhitungan, dan anjuran tindak lanjut yang mudah dipahami.',
    ),
  ];

  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<AuthProvider>().completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  void _next() {
    if (_index == _pages.length - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(48),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => Center(
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _pages[i].icon,
                        size: 104,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 6),
                          width: i == _index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(_pages[_index].title, style: AppText.h1()),
                  const SizedBox(height: 12),
                  Text(
                    _pages[_index].body,
                    style: AppText.body(color: AppColors.textMuted),
                  ),
                  const Spacer(),
                  AppButton(
                    label: isLast ? 'Mulai' : 'Lanjut',
                    onPressed: _next,
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: TextButton(
                      onPressed: isLast ? null : _finish,
                      child: Text(
                        isLast ? '' : 'Lewati',
                        style: AppText.button(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
=======
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';

class _Page {
  const _Page(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final String body;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _Page(
      Icons.monitor_heart_outlined,
      'Kenali Risiko Kehamilan Sejak Dini',
      'Skrining sederhana membantu Bunda mengenali tanda yang perlu diperhatikan selama kehamilan.',
    ),
    _Page(
      Icons.fact_check_outlined,
      'Jawab Gejala, Sistem yang Menghitung',
      'Pilih seberapa yakin Bunda mengalami setiap gejala. Sistem menghitungnya dengan metode Certainty Factor.',
    ),
    _Page(
      Icons.verified_user_outlined,
      'Dapatkan Hasil dan Langkah Lanjut',
      'Lihat tingkat risiko, rincian perhitungan, dan anjuran tindak lanjut yang mudah dipahami.',
    ),
  ];

  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<AuthProvider>().completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  void _next() {
    if (_index == _pages.length - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(48),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => Center(
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _pages[i].icon,
                        size: 104,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 6),
                          width: i == _index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(_pages[_index].title, style: AppText.h1()),
                  const SizedBox(height: 12),
                  Text(
                    _pages[_index].body,
                    style: AppText.body(color: AppColors.textMuted),
                  ),
                  const Spacer(),
                  AppButton(
                    label: isLast ? 'Mulai' : 'Lanjut',
                    onPressed: _next,
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: TextButton(
                      onPressed: isLast ? null : _finish,
                      child: Text(
                        isLast ? '' : 'Lewati',
                        style: AppText.button(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
