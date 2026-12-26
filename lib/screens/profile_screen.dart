<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../knowledge_base.dart';
import '../providers.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';
import 'patient_form_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final history = context.read<HistoryProvider>();
    final patient = context.read<PatientProvider>();
    final screening = context.read<ScreeningProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Keluar dari akun?', style: AppText.h3()),
        content: Text(
          'Riwayat tetap tersimpan di perangkat ini.',
          style: AppText.body(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',
                style: AppText.bodyMedium(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Keluar',
                style: AppText.bodyMedium(color: AppColors.riskHigh)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await auth.logout();
    // Kosongkan data akun sebelumnya agar tidak terlihat oleh akun berikutnya.
    await history.loadFor(null);
    await patient.loadFor(null);
    screening.reset();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showPrivacy(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kebijakan Privasi', style: AppText.h3()),
            const SizedBox(height: 8),
            Text(
              'Data ibu hamil, jawaban gejala, dan riwayat skrining hanya disimpan di perangkat ini. Aplikasi tidak mengirim data tersebut ke server mana pun. Menghapus aplikasi akan menghapus seluruh data.',
              style: AppText.body(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final patient = context.watch<PatientProvider>();
    final name = auth.fullName.isEmpty ? 'Bunda' : auth.fullName;
    final p = patient.patient;
    final accountInfo = auth.isGuest ? 'Mode tamu' : auth.email;
    final pregnancyInfo = p == null || patient.currentWeeks == null
        ? ''
        : 'Minggu ke-${patient.currentWeeks} • Kehamilan ke-${p.pregnancyNumber}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Profil'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primarySoft,
                        child: Text(
                          name[0].toUpperCase(),
                          style: AppText.h1(color: AppColors.primaryDark),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(name, style: AppText.h2()),
                      if (accountInfo.isNotEmpty)
                        Text(accountInfo, style: AppText.caption()),
                      if (pregnancyInfo.isNotEmpty)
                        Text(pregnancyInfo, style: AppText.caption()),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _Group(rows: [
                    _Row(
                      icon: Icons.person_outline,
                      label: 'Data Kehamilan',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const PatientFormScreen(editOnly: true),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _Group(rows: [
                    _Row(
                      icon: Icons.info_outline,
                      label: 'Cara Kerja Metode Certainty Factor',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const AboutMethodScreen()),
                      ),
                    ),
                    _Row(
                      icon: Icons.shield_outlined,
                      label: 'Kebijakan Privasi',
                      onTap: () => _showPrivacy(context),
                    ),
                    _Row(
                      icon: Icons.phone_outlined,
                      label: 'Atur Nomor Bidan / Faskes',
                      onTap: () =>
                          ContactService.editNumber(context, auth.scopeId),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _Group(rows: [
                    _Row(
                      icon: Icons.logout,
                      label: auth.isGuest ? 'Keluar dari mode tamu' : 'Keluar',
                      danger: true,
                      onTap: () => _logout(context),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  Center(
                      child: Text('SiBunda versi 1.0.0',
                          style: AppText.caption())),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row {
  const _Row({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
}

class _Group extends StatelessWidget {
  const _Group({required this.rows});

  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            InkWell(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(i == 0 ? 16 : 0),
                bottom: Radius.circular(i == rows.length - 1 ? 16 : 0),
              ),
              onTap: rows[i].onTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: rows[i].danger
                            ? AppColors.riskHighSoft
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        rows[i].icon,
                        size: 18,
                        color: rows[i].danger
                            ? AppColors.riskHigh
                            : AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        rows[i].label,
                        style: AppText.bodyMedium(
                          color: rows[i].danger
                              ? AppColors.riskHigh
                              : AppColors.text,
                        ),
                      ),
                    ),
                    if (!rows[i].danger)
                      const Icon(Icons.chevron_right_rounded,
                          color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
            if (i < rows.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class AboutMethodScreen extends StatelessWidget {
  const AboutMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Bunda menjawab setiap gejala dengan tingkat keyakinan (0,0 sampai 1,0).',
      'Setiap gejala punya bobot dari pakar untuk tiap kondisi.',
      'Nilai keyakinan Bunda dikalikan bobot pakar untuk tiap gejala.',
      'Nilai-nilai itu digabungkan menjadi satu nilai CF per kondisi.',
      'CF tertinggi menentukan tingkat risiko: rendah, sedang, atau tinggi.',
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Cara Kerja Metode CF'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text('Apa itu Certainty Factor?', style: AppText.h3()),
                  const SizedBox(height: 8),
                  Text(
                    'Certainty Factor (CF) adalah metode sistem pakar untuk mengukur tingkat keyakinan terhadap suatu kesimpulan ketika data gejala tidak selalu pasti.',
                    style: AppText.body(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 20),
                  Text('Langkah perhitungan', style: AppText.h3()),
                  const SizedBox(height: 12),
                  for (var i = 0; i < steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppColors.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style:
                                  AppText.caption(color: AppColors.primaryDark)
                                      .copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(steps[i], style: AppText.body())),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rumus',
                            style:
                                AppText.caption(color: AppColors.primaryDark)),
                        const SizedBox(height: 6),
                        Text('CF(H,E) = CF pakar × CF pengguna',
                            style: AppText.bodyMedium()),
                        const SizedBox(height: 4),
                        Text('CF gabungan = CF1 + CF2 × (1 − CF1)',
                            style: AppText.bodyMedium()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kategori risiko', style: AppText.h3()),
                        const SizedBox(height: 10),
                        Text('Rendah: CF di bawah 40%',
                            style: AppText.body(color: AppColors.riskLow)),
                        Text('Sedang: CF 40% sampai di bawah 60%',
                            style: AppText.body(color: AppColors.riskMedium)),
                        Text('Tinggi: CF 60% atau lebih',
                            style: AppText.body(color: AppColors.riskHigh)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sumber nilai pakar', style: AppText.h3()),
                        const SizedBox(height: 10),
                        for (var i = 0;
                            i < KnowledgeBase.references.length;
                            i++) ...[
                          Text('${i + 1}. ${KnowledgeBase.references[i]}',
                              style: AppText.caption(color: AppColors.text)),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const InfoBanner(
                    text:
                        'Hasil skrining bersifat awal dan bukan diagnosis medis.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
=======
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../knowledge_base.dart';
import '../providers.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';
import 'patient_form_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final history = context.read<HistoryProvider>();
    final patient = context.read<PatientProvider>();
    final screening = context.read<ScreeningProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Keluar dari akun?', style: AppText.h3()),
        content: Text(
          'Riwayat tetap tersimpan di perangkat ini.',
          style: AppText.body(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',
                style: AppText.bodyMedium(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Keluar',
                style: AppText.bodyMedium(color: AppColors.riskHigh)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await auth.logout();
    // Kosongkan data akun sebelumnya agar tidak terlihat oleh akun berikutnya.
    await history.loadFor(null);
    await patient.loadFor(null);
    screening.reset();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showPrivacy(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kebijakan Privasi', style: AppText.h3()),
            const SizedBox(height: 8),
            Text(
              'Data ibu hamil, jawaban gejala, dan riwayat skrining hanya disimpan di perangkat ini. Aplikasi tidak mengirim data tersebut ke server mana pun. Menghapus aplikasi akan menghapus seluruh data.',
              style: AppText.body(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final patient = context.watch<PatientProvider>();
    final name = auth.fullName.isEmpty ? 'Bunda' : auth.fullName;
    final p = patient.patient;
    final accountInfo = auth.isGuest ? 'Mode tamu' : auth.email;
    final pregnancyInfo = p == null || patient.currentWeeks == null
        ? ''
        : 'Minggu ke-${patient.currentWeeks} • Kehamilan ke-${p.pregnancyNumber}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Profil'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primarySoft,
                        child: Text(
                          name[0].toUpperCase(),
                          style: AppText.h1(color: AppColors.primaryDark),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(name, style: AppText.h2()),
                      if (accountInfo.isNotEmpty)
                        Text(accountInfo, style: AppText.caption()),
                      if (pregnancyInfo.isNotEmpty)
                        Text(pregnancyInfo, style: AppText.caption()),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _Group(rows: [
                    _Row(
                      icon: Icons.person_outline,
                      label: 'Data Kehamilan',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const PatientFormScreen(editOnly: true),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _Group(rows: [
                    _Row(
                      icon: Icons.info_outline,
                      label: 'Cara Kerja Metode Certainty Factor',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const AboutMethodScreen()),
                      ),
                    ),
                    _Row(
                      icon: Icons.shield_outlined,
                      label: 'Kebijakan Privasi',
                      onTap: () => _showPrivacy(context),
                    ),
                    _Row(
                      icon: Icons.phone_outlined,
                      label: 'Atur Nomor Bidan / Faskes',
                      onTap: () =>
                          ContactService.editNumber(context, auth.scopeId),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _Group(rows: [
                    _Row(
                      icon: Icons.logout,
                      label: auth.isGuest ? 'Keluar dari mode tamu' : 'Keluar',
                      danger: true,
                      onTap: () => _logout(context),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  Center(
                      child: Text('SiBunda versi 1.0.0',
                          style: AppText.caption())),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row {
  const _Row({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
}

class _Group extends StatelessWidget {
  const _Group({required this.rows});

  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            InkWell(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(i == 0 ? 16 : 0),
                bottom: Radius.circular(i == rows.length - 1 ? 16 : 0),
              ),
              onTap: rows[i].onTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: rows[i].danger
                            ? AppColors.riskHighSoft
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        rows[i].icon,
                        size: 18,
                        color: rows[i].danger
                            ? AppColors.riskHigh
                            : AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        rows[i].label,
                        style: AppText.bodyMedium(
                          color: rows[i].danger
                              ? AppColors.riskHigh
                              : AppColors.text,
                        ),
                      ),
                    ),
                    if (!rows[i].danger)
                      const Icon(Icons.chevron_right_rounded,
                          color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
            if (i < rows.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class AboutMethodScreen extends StatelessWidget {
  const AboutMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Bunda menjawab setiap gejala dengan tingkat keyakinan (0,0 sampai 1,0).',
      'Setiap gejala punya bobot dari pakar untuk tiap kondisi.',
      'Nilai keyakinan Bunda dikalikan bobot pakar untuk tiap gejala.',
      'Nilai-nilai itu digabungkan menjadi satu nilai CF per kondisi.',
      'CF tertinggi menentukan tingkat risiko: rendah, sedang, atau tinggi.',
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Cara Kerja Metode CF'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text('Apa itu Certainty Factor?', style: AppText.h3()),
                  const SizedBox(height: 8),
                  Text(
                    'Certainty Factor (CF) adalah metode sistem pakar untuk mengukur tingkat keyakinan terhadap suatu kesimpulan ketika data gejala tidak selalu pasti.',
                    style: AppText.body(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 20),
                  Text('Langkah perhitungan', style: AppText.h3()),
                  const SizedBox(height: 12),
                  for (var i = 0; i < steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppColors.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style:
                                  AppText.caption(color: AppColors.primaryDark)
                                      .copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(steps[i], style: AppText.body())),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rumus',
                            style:
                                AppText.caption(color: AppColors.primaryDark)),
                        const SizedBox(height: 6),
                        Text('CF(H,E) = CF pakar × CF pengguna',
                            style: AppText.bodyMedium()),
                        const SizedBox(height: 4),
                        Text('CF gabungan = CF1 + CF2 × (1 − CF1)',
                            style: AppText.bodyMedium()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kategori risiko', style: AppText.h3()),
                        const SizedBox(height: 10),
                        Text('Rendah: CF di bawah 40%',
                            style: AppText.body(color: AppColors.riskLow)),
                        Text('Sedang: CF 40% sampai di bawah 60%',
                            style: AppText.body(color: AppColors.riskMedium)),
                        Text('Tinggi: CF 60% atau lebih',
                            style: AppText.body(color: AppColors.riskHigh)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sumber nilai pakar', style: AppText.h3()),
                        const SizedBox(height: 10),
                        for (var i = 0;
                            i < KnowledgeBase.references.length;
                            i++) ...[
                          Text('${i + 1}. ${KnowledgeBase.references[i]}',
                              style: AppText.caption(color: AppColors.text)),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const InfoBanner(
                    text:
                        'Hasil skrining bersifat awal dan bukan diagnosis medis.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
