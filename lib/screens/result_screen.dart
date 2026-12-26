<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../knowledge_base.dart';
import '../models.dart';
import '../providers.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cf_detail_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen(
      {super.key, required this.result, this.fromHistory = false});

  final ScreeningResult result;
  final bool fromHistory;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late bool _saved = widget.fromHistory;

  Future<void> _save() async {
    await context.read<HistoryProvider>().add(widget.result);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hasil tersimpan di riwayat.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final level = result.level;
    final adviceLevel = result.hasDanger ? RiskLevel.high : level;
    final top = result.top;
    final hasResult = top != null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Hasil Skrining'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  if (result.hasDanger) ...[
                    const InfoBanner(
                      icon: Icons.warning_amber_rounded,
                      background: AppColors.riskHighSoft,
                      foreground: AppColors.riskHigh,
                      textColor: AppColors.riskHigh,
                      text: KnowledgeBase.dangerWarning,
                    ),
                    const SizedBox(height: 16),
                  ],
                  AppCard(
                    elevated: true,
                    radius: 24,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    child: Column(
                      children: [
                        RiskGauge(
                          value: result.topCf,
                          color: level.color,
                          trackColor: level.softColor,
                        ),
                        const SizedBox(height: 12),
                        RiskBadge(level: level),
                        const SizedBox(height: 12),
                        Text(
                          top != null
                              ? 'Kemungkinan ${top.conditionName}'
                              : (result.hasDanger
                                  ? 'Ada tanda bahaya yang perlu diperiksakan'
                                  : 'Tidak ada gejala yang terdeteksi'),
                          textAlign: TextAlign.center,
                          style: AppText.h3(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          KnowledgeBase.headline(adviceLevel),
                          textAlign: TextAlign.center,
                          style: AppText.body(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${Fmt.date(result.createdAt)} • ${result.patient.name}',
                          style: AppText.caption(),
                        ),
                      ],
                    ),
                  ),
                  if (hasResult) ...[
                    const SizedBox(height: 16),
                    AppCard(
                      radius: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kondisi Terdeteksi', style: AppText.h3()),
                          const SizedBox(height: 14),
                          for (final c in result.conditions) ...[
                            Row(
                              children: [
                                Expanded(
                                    child: Text(c.conditionName,
                                        style: AppText.bodyMedium())),
                                Text(Fmt.pct(c.cf),
                                    style: AppText.bodyMedium(
                                        color: c.level.color)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            AppProgressBar(value: c.cf, color: c.level.color),
                            const SizedBox(height: 14),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  AppCard(
                    radius: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Langkah yang Disarankan', style: AppText.h3()),
                        const SizedBox(height: 12),
                        for (final entry
                            in KnowledgeBase.recommendations(adviceLevel)
                                .asMap()
                                .entries)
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
                                    '${entry.key + 1}',
                                    style: AppText.caption(
                                            color: AppColors.primaryDark)
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Text(entry.value,
                                        style: AppText.body())),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const InfoBanner(
                    text:
                        'Hasil ini adalah skrining awal dan bukan diagnosis medis.',
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'Hubungi Bidan',
                    icon: Icons.phone_outlined,
                    onPressed: () => ContactService.callMidwife(
                      context,
                      context.read<AuthProvider>().scopeId,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!widget.fromHistory)
                    AppButton(
                      label:
                          _saved ? 'Tersimpan di Riwayat' : 'Simpan ke Riwayat',
                      secondary: true,
                      onPressed: _saved ? null : _save,
                    ),
                  if (hasResult) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 48,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CfDetailScreen(result: result),
                          ),
                        ),
                        child: Text(
                          'Lihat detail perhitungan CF',
                          style: AppText.button(color: AppColors.primaryDark),
                        ),
                      ),
                    ),
                  ],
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
import '../models.dart';
import '../providers.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cf_detail_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen(
      {super.key, required this.result, this.fromHistory = false});

  final ScreeningResult result;
  final bool fromHistory;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late bool _saved = widget.fromHistory;

  Future<void> _save() async {
    await context.read<HistoryProvider>().add(widget.result);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hasil tersimpan di riwayat.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final level = result.level;
    final adviceLevel = result.hasDanger ? RiskLevel.high : level;
    final top = result.top;
    final hasResult = top != null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Hasil Skrining'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  if (result.hasDanger) ...[
                    const InfoBanner(
                      icon: Icons.warning_amber_rounded,
                      background: AppColors.riskHighSoft,
                      foreground: AppColors.riskHigh,
                      textColor: AppColors.riskHigh,
                      text: KnowledgeBase.dangerWarning,
                    ),
                    const SizedBox(height: 16),
                  ],
                  AppCard(
                    elevated: true,
                    radius: 24,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    child: Column(
                      children: [
                        RiskGauge(
                          value: result.topCf,
                          color: level.color,
                          trackColor: level.softColor,
                        ),
                        const SizedBox(height: 12),
                        RiskBadge(level: level),
                        const SizedBox(height: 12),
                        Text(
                          top != null
                              ? 'Kemungkinan ${top.conditionName}'
                              : (result.hasDanger
                                  ? 'Ada tanda bahaya yang perlu diperiksakan'
                                  : 'Tidak ada gejala yang terdeteksi'),
                          textAlign: TextAlign.center,
                          style: AppText.h3(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          KnowledgeBase.headline(adviceLevel),
                          textAlign: TextAlign.center,
                          style: AppText.body(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${Fmt.date(result.createdAt)} • ${result.patient.name}',
                          style: AppText.caption(),
                        ),
                      ],
                    ),
                  ),
                  if (hasResult) ...[
                    const SizedBox(height: 16),
                    AppCard(
                      radius: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kondisi Terdeteksi', style: AppText.h3()),
                          const SizedBox(height: 14),
                          for (final c in result.conditions) ...[
                            Row(
                              children: [
                                Expanded(
                                    child: Text(c.conditionName,
                                        style: AppText.bodyMedium())),
                                Text(Fmt.pct(c.cf),
                                    style: AppText.bodyMedium(
                                        color: c.level.color)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            AppProgressBar(value: c.cf, color: c.level.color),
                            const SizedBox(height: 14),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  AppCard(
                    radius: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Langkah yang Disarankan', style: AppText.h3()),
                        const SizedBox(height: 12),
                        for (final entry
                            in KnowledgeBase.recommendations(adviceLevel)
                                .asMap()
                                .entries)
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
                                    '${entry.key + 1}',
                                    style: AppText.caption(
                                            color: AppColors.primaryDark)
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Text(entry.value,
                                        style: AppText.body())),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const InfoBanner(
                    text:
                        'Hasil ini adalah skrining awal dan bukan diagnosis medis.',
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'Hubungi Bidan',
                    icon: Icons.phone_outlined,
                    onPressed: () => ContactService.callMidwife(
                      context,
                      context.read<AuthProvider>().scopeId,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!widget.fromHistory)
                    AppButton(
                      label:
                          _saved ? 'Tersimpan di Riwayat' : 'Simpan ke Riwayat',
                      secondary: true,
                      onPressed: _saved ? null : _save,
                    ),
                  if (hasResult) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 48,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CfDetailScreen(result: result),
                          ),
                        ),
                        child: Text(
                          'Lihat detail perhitungan CF',
                          style: AppText.button(color: AppColors.primaryDark),
                        ),
                      ),
                    ),
                  ],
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
