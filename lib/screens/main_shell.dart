<<<<<<< HEAD
import 'package:flutter/material.dart';

import '../knowledge_base.dart';
import '../theme.dart';
import '../widgets.dart';
import 'education_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'patient_form_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [
            HomeScreen(),
            ScreeningIntroScreen(),
            HistoryScreen(),
            EducationScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _go,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: 'Skrining',
            ),
            NavigationDestination(
              icon: Icon(Icons.history),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Edukasi',
            ),
          ],
        ),
      ),
    );
  }
}

class ScreeningIntroScreen extends StatelessWidget {
  const ScreeningIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (
        Icons.badge_outlined,
        'Isi data ibu hamil',
        'Nama, usia, dan usia kehamilan Bunda.'
      ),
      (
        Icons.fact_check_outlined,
        'Jawab ${KnowledgeBase.symptoms.length} gejala',
        'Pilih seberapa yakin Bunda mengalaminya.'
      ),
      (
        Icons.bar_chart_rounded,
        'Lihat hasil',
        'Tingkat risiko, rincian CF, dan langkah lanjut.'
      ),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text('Skrining Risiko', style: AppText.h1()),
          const SizedBox(height: 4),
          Text(
            'Kenali tanda risiko kehamilan sejak dini. Sekitar 5 menit.',
            style: AppText.body(color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),
          for (final s in steps) ...[
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(s.$1, color: AppColors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.$2, style: AppText.bodyMedium()),
                        Text(s.$3, style: AppText.caption()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          const InfoBanner(
            text:
                'Hasil skrining bukan diagnosis medis. Konsultasikan dengan bidan atau dokter.',
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Mulai Skrining',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const PatientFormScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
=======
import 'package:flutter/material.dart';

import '../knowledge_base.dart';
import '../theme.dart';
import '../widgets.dart';
import 'education_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'patient_form_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [
            HomeScreen(),
            ScreeningIntroScreen(),
            HistoryScreen(),
            EducationScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _go,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: 'Skrining',
            ),
            NavigationDestination(
              icon: Icon(Icons.history),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Edukasi',
            ),
          ],
        ),
      ),
    );
  }
}

class ScreeningIntroScreen extends StatelessWidget {
  const ScreeningIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (
        Icons.badge_outlined,
        'Isi data ibu hamil',
        'Nama, usia, dan usia kehamilan Bunda.'
      ),
      (
        Icons.fact_check_outlined,
        'Jawab ${KnowledgeBase.symptoms.length} gejala',
        'Pilih seberapa yakin Bunda mengalaminya.'
      ),
      (
        Icons.bar_chart_rounded,
        'Lihat hasil',
        'Tingkat risiko, rincian CF, dan langkah lanjut.'
      ),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text('Skrining Risiko', style: AppText.h1()),
          const SizedBox(height: 4),
          Text(
            'Kenali tanda risiko kehamilan sejak dini. Sekitar 5 menit.',
            style: AppText.body(color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),
          for (final s in steps) ...[
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(s.$1, color: AppColors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.$2, style: AppText.bodyMedium()),
                        Text(s.$3, style: AppText.caption()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          const InfoBanner(
            text:
                'Hasil skrining bukan diagnosis medis. Konsultasikan dengan bidan atau dokter.',
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Mulai Skrining',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const PatientFormScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
