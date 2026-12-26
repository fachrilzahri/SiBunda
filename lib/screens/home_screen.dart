<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../knowledge_base.dart';
import '../models.dart';
import '../providers.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'patient_form_screen.dart';
import 'profile_screen.dart';
import 'result_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _conditionIcons = <String, IconData>{
    'P01': Icons.monitor_heart_outlined,
    'P02': Icons.water_drop_outlined,
    'P03': Icons.bloodtype_outlined,
  };

  static const _dangerSigns = [
    _DangerSign(
      title: 'Perdarahan dari jalan lahir',
      hint: 'Segera ke fasilitas kesehatan terdekat',
      detail:
          'Keluar darah dari jalan lahir selama kehamilan, baik berupa bercak maupun banyak, perlu segera diperiksa oleh tenaga kesehatan.',
      steps: [
        'Jangan menunggu. Segera ke fasilitas kesehatan terdekat.',
        'Catat kapan darah mulai keluar dan perkiraan jumlahnya.',
        'Minta keluarga mendampingi Bunda.',
      ],
    ),
    _DangerSign(
      title: 'Kejang',
      hint: 'Segera cari pertolongan medis',
      detail:
          'Tubuh tiba-tiba kaku atau bergerak di luar kendali, biasanya disertai hilang kesadaran. Pada ibu hamil, kejang adalah keadaan darurat dan dapat berkaitan dengan tekanan darah tinggi.',
      steps: [
        'Segera cari pertolongan medis atau bawa ke fasilitas kesehatan terdekat.',
        'Keluarga yang mendampingi sebaiknya segera menghubungi tenaga kesehatan.',
      ],
    ),
    _DangerSign(
      title: 'Gerakan janin berkurang atau berhenti',
      hint: 'Periksakan ke bidan atau dokter',
      detail:
          'Bayi terasa jauh lebih jarang bergerak dibandingkan biasanya, atau tidak bergerak sama sekali.',
      steps: [
        'Periksakan ke bidan atau dokter secepatnya.',
        'Jangan menunggu sampai keesokan hari jika gerakan tidak kunjung terasa.',
        'Catat kapan terakhir kali Bunda merasakan gerakan bayi.',
      ],
    ),
    _DangerSign(
      title: 'Sakit kepala hebat, pandangan kabur, wajah bengkak',
      hint: 'Bisa menjadi tanda preeklamsia',
      detail:
          'Sakit kepala yang sangat berat disertai pandangan kabur, atau bengkak mendadak di wajah dan tangan, dapat menjadi tanda tekanan darah tinggi pada kehamilan (preeklamsia).',
      steps: [
        'Periksakan tekanan darah ke bidan atau puskesmas secepatnya.',
        'Segera ke fasilitas kesehatan jika disertai nyeri ulu hati, muntah, atau kejang.',
      ],
    ),
    _DangerSign(
      title: 'Air ketuban pecah sebelum waktunya',
      hint: 'Segera ke fasilitas kesehatan',
      detail:
          'Keluar cairan bening dari jalan lahir secara tiba-tiba, sedikit maupun banyak, sebelum ada tanda persalinan.',
      steps: [
        'Segera ke fasilitas kesehatan terdekat.',
        'Catat waktu cairan mulai keluar dan warnanya.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final patient = context.watch<PatientProvider>();
    final history = context.watch<HistoryProvider>();
    final latest = history.latest;
    final initial =
        auth.displayName.isEmpty ? 'B' : auth.displayName[0].toUpperCase();
    const conditions = KnowledgeBase.conditions;

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: ConstrainedBox(
            // Konten selalu mengisi tinggi layar; kartu kondisi meregang rata.
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'Buka profil',
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => const ProfileScreen()),
                          ),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.primarySoft,
                            child: Text(initial,
                                style:
                                    AppText.h3(color: AppColors.primaryDark)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Selamat datang kembali',
                                style: AppText.caption()),
                            Text('Halo, ${auth.displayName}',
                                style: AppText.h3()),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _PregnancyCard(patient: patient),
                  const SizedBox(height: 16),
                  _ScreeningCta(
                    onStart: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const PatientFormScreen()),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Hasil Terakhir', style: AppText.h3()),
                  const SizedBox(height: 12),
                  if (latest == null)
                    AppCard(
                      child: Row(
                        children: [
                          const Icon(Icons.assignment_outlined,
                              color: AppColors.textMuted),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Belum ada hasil skrining. Mulai skrining pertama Bunda.',
                              style: AppText.body(color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ResultScreen(result: latest, fromHistory: true),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(Fmt.date(latest.createdAt),
                                    style: AppText.caption()),
                                const SizedBox(height: 4),
                                Text(
                                  latest.top == null
                                      ? (latest.hasDanger
                                          ? 'Ada tanda bahaya'
                                          : 'Tidak ada risiko signifikan')
                                      : '${latest.top!.conditionName} • CF ${Fmt.pct(latest.topCf)}',
                                  style: AppText.bodyMedium(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          RiskBadge(level: latest.level),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text('Kondisi yang Dipantau', style: AppText.h3()),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Column(
                      children: [
                        for (var i = 0; i < conditions.length; i++) ...[
                          Expanded(
                            child: _ConditionCard(
                              title: conditions[i].name,
                              description: conditions[i].description,
                              icon: _conditionIcons[conditions[i].id] ??
                                  Icons.health_and_safety_outlined,
                              onTap: () =>
                                  _showConditionDetail(context, conditions[i]),
                            ),
                          ),
                          if (i < conditions.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DangerBanner(
                      onTap: () => _showDangerList(context, auth.scopeId)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _showConditionDetail(BuildContext context, Condition condition) {
    final symptoms =
        (KnowledgeBase.rules[condition.id] ?? const <String, double>{})
            .keys
            .map((id) => KnowledgeBase.symptomById(id).shortName)
            .toList();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(condition.name, style: AppText.h2()),
              const SizedBox(height: 8),
              Text(condition.description,
                  style: AppText.body(color: AppColors.textMuted)),
              const SizedBox(height: 16),
              Text('Gejala yang ditanyakan', style: AppText.bodyMedium()),
              const SizedBox(height: 8),
              for (final name in symptoms)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: AppText.body()),
                      Expanded(child: Text(name, style: AppText.body())),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'Nilai pakar bersumber dari jurnal. Rinciannya ada di menu Cara Kerja Metode CF pada Profil.',
                style: AppText.caption(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showDangerList(BuildContext context, String? scope) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tanda Bahaya Kehamilan', style: AppText.h2()),
              const SizedBox(height: 4),
              Text(
                'Ketuk salah satu untuk melihat apa yang perlu dilakukan.',
                style: AppText.caption(),
              ),
              const SizedBox(height: 8),
              for (final sign in _dangerSigns)
                Theme(
                  data:
                      Theme.of(ctx).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 12),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.riskHighSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.warning_amber_rounded,
                          color: AppColors.riskHigh, size: 22),
                    ),
                    title: Text(sign.title, style: AppText.bodyMedium()),
                    subtitle: Text(sign.hint, style: AppText.caption()),
                    children: [
                      Text(sign.detail,
                          style: AppText.body(color: AppColors.textMuted)),
                      const SizedBox(height: 8),
                      for (final step in sign.steps)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('•  ', style: AppText.body()),
                              Expanded(
                                  child: Text(step, style: AppText.body())),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Hubungi Bidan',
                icon: Icons.phone_outlined,
                onPressed: () {
                  Navigator.pop(ctx);
                  ContactService.callMidwife(context, scope);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DangerSign {
  const _DangerSign({
    required this.title,
    required this.hint,
    required this.detail,
    required this.steps,
  });

  final String title;
  final String hint;
  final String detail;
  final List<String> steps;
}

class _ConditionCard extends StatelessWidget {
  const _ConditionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.bodyMedium()),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption(),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _DangerBanner extends StatelessWidget {
  const _DangerBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.riskHighSoft,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: AppColors.riskHigh),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kenali tanda bahaya kehamilan',
                      style: AppText.bodyMedium(color: AppColors.riskHigh),
                    ),
                    Text(
                      'Lihat daftar dan langkah yang perlu dilakukan',
                      style: AppText.caption(color: AppColors.riskHigh),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.riskHigh),
            ],
          ),
        ),
      ),
    );
  }
}

class _PregnancyCard extends StatelessWidget {
  const _PregnancyCard({required this.patient});

  final PatientProvider patient;

  @override
  Widget build(BuildContext context) {
    final weeks = patient.currentWeeks;
    final trimester = patient.trimester;
    void edit() => Navigator.of(context).push(
          MaterialPageRoute<void>(
              builder: (_) => const PatientFormScreen(editOnly: true)),
        );

    if (weeks == null || trimester == null) {
      return AppCard(
        elevated: true,
        radius: 20,
        onTap: edit,
        child: Row(
          children: [
            const Icon(Icons.pregnant_woman_rounded, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Lengkapi data kehamilan Bunda untuk memantau usia kehamilan.',
                style: AppText.body(color: AppColors.textMuted),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      );
    }

    return AppCard(
      elevated: true,
      radius: 20,
      onTap: edit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Usia kehamilan', style: AppText.caption()),
                    Text('Minggu ke-$weeks', style: AppText.h2()),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Trimester $trimester',
                  style: AppText.caption(color: AppColors.secondary)
                      .copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 12),
          AppProgressBar(value: weeks / 40, color: AppColors.secondary),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                  child:
                      Text('$weeks dari 40 minggu', style: AppText.caption())),
              Text(
                weeks >= 40 ? 'Sudah cukup bulan' : 'Sisa ${40 - weeks} minggu',
                style: AppText.caption(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScreeningCta extends StatelessWidget {
  const _ScreeningCta({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Skrining Risiko Kehamilan',
                    style: AppText.h2(color: AppColors.onPrimary)),
                const SizedBox(height: 6),
                Text(
                  '${KnowledgeBase.symptoms.length} pertanyaan • sekitar 5 menit',
                  style: AppText.caption(color: AppColors.onPrimary),
                ),
                const SizedBox(height: 12),
                Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: onStart,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Mulai Sekarang',
                              style:
                                  AppText.button(color: AppColors.primaryDark)),
                          const SizedBox(width: 6),
                          const Icon(Icons.chevron_right_rounded,
                              size: 18, color: AppColors.primaryDark),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.onPrimarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.monitor_heart_outlined,
                size: 40, color: AppColors.onPrimary),
          ),
        ],
      ),
    );
  }
}
=======
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../knowledge_base.dart';
import '../models.dart';
import '../providers.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'patient_form_screen.dart';
import 'profile_screen.dart';
import 'result_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _conditionIcons = <String, IconData>{
    'P01': Icons.monitor_heart_outlined,
    'P02': Icons.water_drop_outlined,
    'P03': Icons.bloodtype_outlined,
  };

  static const _dangerSigns = [
    _DangerSign(
      title: 'Perdarahan dari jalan lahir',
      hint: 'Segera ke fasilitas kesehatan terdekat',
      detail:
          'Keluar darah dari jalan lahir selama kehamilan, baik berupa bercak maupun banyak, perlu segera diperiksa oleh tenaga kesehatan.',
      steps: [
        'Jangan menunggu. Segera ke fasilitas kesehatan terdekat.',
        'Catat kapan darah mulai keluar dan perkiraan jumlahnya.',
        'Minta keluarga mendampingi Bunda.',
      ],
    ),
    _DangerSign(
      title: 'Kejang',
      hint: 'Segera cari pertolongan medis',
      detail:
          'Tubuh tiba-tiba kaku atau bergerak di luar kendali, biasanya disertai hilang kesadaran. Pada ibu hamil, kejang adalah keadaan darurat dan dapat berkaitan dengan tekanan darah tinggi.',
      steps: [
        'Segera cari pertolongan medis atau bawa ke fasilitas kesehatan terdekat.',
        'Keluarga yang mendampingi sebaiknya segera menghubungi tenaga kesehatan.',
      ],
    ),
    _DangerSign(
      title: 'Gerakan janin berkurang atau berhenti',
      hint: 'Periksakan ke bidan atau dokter',
      detail:
          'Bayi terasa jauh lebih jarang bergerak dibandingkan biasanya, atau tidak bergerak sama sekali.',
      steps: [
        'Periksakan ke bidan atau dokter secepatnya.',
        'Jangan menunggu sampai keesokan hari jika gerakan tidak kunjung terasa.',
        'Catat kapan terakhir kali Bunda merasakan gerakan bayi.',
      ],
    ),
    _DangerSign(
      title: 'Sakit kepala hebat, pandangan kabur, wajah bengkak',
      hint: 'Bisa menjadi tanda preeklamsia',
      detail:
          'Sakit kepala yang sangat berat disertai pandangan kabur, atau bengkak mendadak di wajah dan tangan, dapat menjadi tanda tekanan darah tinggi pada kehamilan (preeklamsia).',
      steps: [
        'Periksakan tekanan darah ke bidan atau puskesmas secepatnya.',
        'Segera ke fasilitas kesehatan jika disertai nyeri ulu hati, muntah, atau kejang.',
      ],
    ),
    _DangerSign(
      title: 'Air ketuban pecah sebelum waktunya',
      hint: 'Segera ke fasilitas kesehatan',
      detail:
          'Keluar cairan bening dari jalan lahir secara tiba-tiba, sedikit maupun banyak, sebelum ada tanda persalinan.',
      steps: [
        'Segera ke fasilitas kesehatan terdekat.',
        'Catat waktu cairan mulai keluar dan warnanya.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final patient = context.watch<PatientProvider>();
    final history = context.watch<HistoryProvider>();
    final latest = history.latest;
    final initial =
        auth.displayName.isEmpty ? 'B' : auth.displayName[0].toUpperCase();
    const conditions = KnowledgeBase.conditions;

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: ConstrainedBox(
            // Konten selalu mengisi tinggi layar; kartu kondisi meregang rata.
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'Buka profil',
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => const ProfileScreen()),
                          ),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.primarySoft,
                            child: Text(initial,
                                style:
                                    AppText.h3(color: AppColors.primaryDark)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Selamat datang kembali',
                                style: AppText.caption()),
                            Text('Halo, ${auth.displayName}',
                                style: AppText.h3()),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _PregnancyCard(patient: patient),
                  const SizedBox(height: 16),
                  _ScreeningCta(
                    onStart: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const PatientFormScreen()),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Hasil Terakhir', style: AppText.h3()),
                  const SizedBox(height: 12),
                  if (latest == null)
                    AppCard(
                      child: Row(
                        children: [
                          const Icon(Icons.assignment_outlined,
                              color: AppColors.textMuted),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Belum ada hasil skrining. Mulai skrining pertama Bunda.',
                              style: AppText.body(color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ResultScreen(result: latest, fromHistory: true),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(Fmt.date(latest.createdAt),
                                    style: AppText.caption()),
                                const SizedBox(height: 4),
                                Text(
                                  latest.top == null
                                      ? (latest.hasDanger
                                          ? 'Ada tanda bahaya'
                                          : 'Tidak ada risiko signifikan')
                                      : '${latest.top!.conditionName} • CF ${Fmt.pct(latest.topCf)}',
                                  style: AppText.bodyMedium(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          RiskBadge(level: latest.level),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text('Kondisi yang Dipantau', style: AppText.h3()),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Column(
                      children: [
                        for (var i = 0; i < conditions.length; i++) ...[
                          Expanded(
                            child: _ConditionCard(
                              title: conditions[i].name,
                              description: conditions[i].description,
                              icon: _conditionIcons[conditions[i].id] ??
                                  Icons.health_and_safety_outlined,
                              onTap: () =>
                                  _showConditionDetail(context, conditions[i]),
                            ),
                          ),
                          if (i < conditions.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DangerBanner(
                      onTap: () => _showDangerList(context, auth.scopeId)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _showConditionDetail(BuildContext context, Condition condition) {
    final symptoms =
        (KnowledgeBase.rules[condition.id] ?? const <String, double>{})
            .keys
            .map((id) => KnowledgeBase.symptomById(id).shortName)
            .toList();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(condition.name, style: AppText.h2()),
              const SizedBox(height: 8),
              Text(condition.description,
                  style: AppText.body(color: AppColors.textMuted)),
              const SizedBox(height: 16),
              Text('Gejala yang ditanyakan', style: AppText.bodyMedium()),
              const SizedBox(height: 8),
              for (final name in symptoms)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: AppText.body()),
                      Expanded(child: Text(name, style: AppText.body())),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'Nilai pakar bersumber dari jurnal. Rinciannya ada di menu Cara Kerja Metode CF pada Profil.',
                style: AppText.caption(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showDangerList(BuildContext context, String? scope) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tanda Bahaya Kehamilan', style: AppText.h2()),
              const SizedBox(height: 4),
              Text(
                'Ketuk salah satu untuk melihat apa yang perlu dilakukan.',
                style: AppText.caption(),
              ),
              const SizedBox(height: 8),
              for (final sign in _dangerSigns)
                Theme(
                  data:
                      Theme.of(ctx).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 12),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.riskHighSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.warning_amber_rounded,
                          color: AppColors.riskHigh, size: 22),
                    ),
                    title: Text(sign.title, style: AppText.bodyMedium()),
                    subtitle: Text(sign.hint, style: AppText.caption()),
                    children: [
                      Text(sign.detail,
                          style: AppText.body(color: AppColors.textMuted)),
                      const SizedBox(height: 8),
                      for (final step in sign.steps)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('•  ', style: AppText.body()),
                              Expanded(
                                  child: Text(step, style: AppText.body())),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Hubungi Bidan',
                icon: Icons.phone_outlined,
                onPressed: () {
                  Navigator.pop(ctx);
                  ContactService.callMidwife(context, scope);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DangerSign {
  const _DangerSign({
    required this.title,
    required this.hint,
    required this.detail,
    required this.steps,
  });

  final String title;
  final String hint;
  final String detail;
  final List<String> steps;
}

class _ConditionCard extends StatelessWidget {
  const _ConditionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.bodyMedium()),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption(),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _DangerBanner extends StatelessWidget {
  const _DangerBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.riskHighSoft,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: AppColors.riskHigh),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kenali tanda bahaya kehamilan',
                      style: AppText.bodyMedium(color: AppColors.riskHigh),
                    ),
                    Text(
                      'Lihat daftar dan langkah yang perlu dilakukan',
                      style: AppText.caption(color: AppColors.riskHigh),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.riskHigh),
            ],
          ),
        ),
      ),
    );
  }
}

class _PregnancyCard extends StatelessWidget {
  const _PregnancyCard({required this.patient});

  final PatientProvider patient;

  @override
  Widget build(BuildContext context) {
    final weeks = patient.currentWeeks;
    final trimester = patient.trimester;
    void edit() => Navigator.of(context).push(
          MaterialPageRoute<void>(
              builder: (_) => const PatientFormScreen(editOnly: true)),
        );

    if (weeks == null || trimester == null) {
      return AppCard(
        elevated: true,
        radius: 20,
        onTap: edit,
        child: Row(
          children: [
            const Icon(Icons.pregnant_woman_rounded, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Lengkapi data kehamilan Bunda untuk memantau usia kehamilan.',
                style: AppText.body(color: AppColors.textMuted),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      );
    }

    return AppCard(
      elevated: true,
      radius: 20,
      onTap: edit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Usia kehamilan', style: AppText.caption()),
                    Text('Minggu ke-$weeks', style: AppText.h2()),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Trimester $trimester',
                  style: AppText.caption(color: AppColors.secondary)
                      .copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 12),
          AppProgressBar(value: weeks / 40, color: AppColors.secondary),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                  child:
                      Text('$weeks dari 40 minggu', style: AppText.caption())),
              Text(
                weeks >= 40 ? 'Sudah cukup bulan' : 'Sisa ${40 - weeks} minggu',
                style: AppText.caption(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScreeningCta extends StatelessWidget {
  const _ScreeningCta({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Skrining Risiko Kehamilan',
                    style: AppText.h2(color: AppColors.onPrimary)),
                const SizedBox(height: 6),
                Text(
                  '${KnowledgeBase.symptoms.length} pertanyaan • sekitar 5 menit',
                  style: AppText.caption(color: AppColors.onPrimary),
                ),
                const SizedBox(height: 12),
                Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: onStart,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Mulai Sekarang',
                              style:
                                  AppText.button(color: AppColors.primaryDark)),
                          const SizedBox(width: 6),
                          const Icon(Icons.chevron_right_rounded,
                              size: 18, color: AppColors.primaryDark),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.onPrimarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.monitor_heart_outlined,
                size: 40, color: AppColors.onPrimary),
          ),
        ],
      ),
    );
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
