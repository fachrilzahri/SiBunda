<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../knowledge_base.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'result_screen.dart';

class SymptomScreen extends StatelessWidget {
  const SymptomScreen({super.key});

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Tekanan darah':
        return Icons.monitor_heart_outlined;
      case 'Anemia':
        return Icons.water_drop_outlined;
      case 'Tanda bahaya':
        return Icons.warning_amber_rounded;
      case 'Gula darah':
        return Icons.restaurant_outlined;
      default:
        return Icons.fact_check_outlined;
    }
  }

  Future<void> _handleBack(BuildContext context) async {
    final provider = context.read<ScreeningProvider>();
    if (!provider.isFirst) {
      provider.previous();
      return;
    }
    final exit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Keluar dari skrining?', style: AppText.h3()),
        content: Text('Jawaban Bunda akan hilang.', style: AppText.body()),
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
    if (exit == true && context.mounted) {
      provider.reset();
      Navigator.of(context).pop();
    }
  }

  void _showSymptomHelp(BuildContext context, String title, String body) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.h3()),
            const SizedBox(height: 8),
            Text(body, style: AppText.body(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  void _showScaleHelp(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cara menjawab', style: AppText.h3()),
            const SizedBox(height: 8),
            Text(
              'Pilih seberapa yakin Bunda mengalami gejala tersebut. Angka di sebelah kanan adalah nilai keyakinan yang dipakai dalam perhitungan Certainty Factor.',
              style: AppText.body(color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            for (final c in KnowledgeBase.choices)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${c.label}: ${c.value.toStringAsFixed(1).replaceAll('.', ',')}',
                  style: AppText.body(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _finish(BuildContext context) {
    final provider = context.read<ScreeningProvider>();
    final result = provider.finish();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => ResultScreen(result: result)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScreeningProvider>();
    final symptom = p.current;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Skrining Gejala',
                onBack: () => _handleBack(context),
                trailing: RoundIconButton(
                  icon: Icons.help_outline,
                  semanticLabel: 'Bantuan cara menjawab',
                  onTap: () => _showScaleHelp(context),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey('scroll-${p.index}'),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Gejala ${p.index + 1} dari ${p.total}',
                              style: AppText.bodyMedium(),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              symptom.category,
                              style:
                                  AppText.caption(color: AppColors.secondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppProgressBar(value: p.progress, animate: false),
                      const SizedBox(height: 16),
                      AppCard(
                        elevated: true,
                        radius: 20,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(_categoryIcon(symptom.category),
                                      color: AppColors.primary),
                                ),
                                const SizedBox(width: 12),
                                Text(symptom.id, style: AppText.caption()),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(symptom.question, style: AppText.h3()),
                            const SizedBox(height: 10),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => _showSymptomHelp(
                                  context, symptom.shortName, symptom.help),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.info_outline,
                                        size: 16, color: AppColors.primaryDark),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Apa maksud gejala ini?',
                                      style: AppText.caption(
                                          color: AppColors.primaryDark),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Seberapa yakin Bunda mengalaminya?',
                          style: AppText.caption()),
                      const SizedBox(height: 8),
                      for (final c in KnowledgeBase.choices) ...[
                        OptionTile(
                          label: c.label,
                          value:
                              c.value.toStringAsFixed(1).replaceAll('.', ','),
                          selected: p.currentAnswer == c.value,
                          onTap: () => p.answer(c.value),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Sebelumnya',
                        secondary: true,
                        onPressed: () => _handleBack(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: p.isLast ? 'Lihat Hasil' : 'Selanjutnya',
                        onPressed: p.hasAnswer
                            ? () => p.isLast ? _finish(context) : p.next()
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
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

import '../knowledge_base.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'result_screen.dart';

class SymptomScreen extends StatelessWidget {
  const SymptomScreen({super.key});

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Tekanan darah':
        return Icons.monitor_heart_outlined;
      case 'Anemia':
        return Icons.water_drop_outlined;
      case 'Tanda bahaya':
        return Icons.warning_amber_rounded;
      case 'Gula darah':
        return Icons.restaurant_outlined;
      default:
        return Icons.fact_check_outlined;
    }
  }

  Future<void> _handleBack(BuildContext context) async {
    final provider = context.read<ScreeningProvider>();
    if (!provider.isFirst) {
      provider.previous();
      return;
    }
    final exit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Keluar dari skrining?', style: AppText.h3()),
        content: Text('Jawaban Bunda akan hilang.', style: AppText.body()),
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
    if (exit == true && context.mounted) {
      provider.reset();
      Navigator.of(context).pop();
    }
  }

  void _showSymptomHelp(BuildContext context, String title, String body) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.h3()),
            const SizedBox(height: 8),
            Text(body, style: AppText.body(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  void _showScaleHelp(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cara menjawab', style: AppText.h3()),
            const SizedBox(height: 8),
            Text(
              'Pilih seberapa yakin Bunda mengalami gejala tersebut. Angka di sebelah kanan adalah nilai keyakinan yang dipakai dalam perhitungan Certainty Factor.',
              style: AppText.body(color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            for (final c in KnowledgeBase.choices)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${c.label}: ${c.value.toStringAsFixed(1).replaceAll('.', ',')}',
                  style: AppText.body(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _finish(BuildContext context) {
    final provider = context.read<ScreeningProvider>();
    final result = provider.finish();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => ResultScreen(result: result)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScreeningProvider>();
    final symptom = p.current;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Skrining Gejala',
                onBack: () => _handleBack(context),
                trailing: RoundIconButton(
                  icon: Icons.help_outline,
                  semanticLabel: 'Bantuan cara menjawab',
                  onTap: () => _showScaleHelp(context),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey('scroll-${p.index}'),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Gejala ${p.index + 1} dari ${p.total}',
                              style: AppText.bodyMedium(),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              symptom.category,
                              style:
                                  AppText.caption(color: AppColors.secondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppProgressBar(value: p.progress, animate: false),
                      const SizedBox(height: 16),
                      AppCard(
                        elevated: true,
                        radius: 20,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(_categoryIcon(symptom.category),
                                      color: AppColors.primary),
                                ),
                                const SizedBox(width: 12),
                                Text(symptom.id, style: AppText.caption()),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(symptom.question, style: AppText.h3()),
                            const SizedBox(height: 10),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => _showSymptomHelp(
                                  context, symptom.shortName, symptom.help),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.info_outline,
                                        size: 16, color: AppColors.primaryDark),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Apa maksud gejala ini?',
                                      style: AppText.caption(
                                          color: AppColors.primaryDark),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Seberapa yakin Bunda mengalaminya?',
                          style: AppText.caption()),
                      const SizedBox(height: 8),
                      for (final c in KnowledgeBase.choices) ...[
                        OptionTile(
                          label: c.label,
                          value:
                              c.value.toStringAsFixed(1).replaceAll('.', ','),
                          selected: p.currentAnswer == c.value,
                          onTap: () => p.answer(c.value),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Sebelumnya',
                        secondary: true,
                        onPressed: () => _handleBack(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: p.isLast ? 'Lihat Hasil' : 'Selanjutnya',
                        onPressed: p.hasAnswer
                            ? () => p.isLast ? _finish(context) : p.next()
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
