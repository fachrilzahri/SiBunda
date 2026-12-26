<<<<<<< HEAD
import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';

class CfDetailScreen extends StatefulWidget {
  const CfDetailScreen({super.key, required this.result});

  final ScreeningResult result;

  @override
  State<CfDetailScreen> createState() => _CfDetailScreenState();
}

class _CfDetailScreenState extends State<CfDetailScreen> {
  int _selected = 0;

  Widget _tableRow(
    String a,
    String b,
    String c,
    String d, {
    bool header = false,
  }) {
    final style = header ? AppText.caption() : AppText.body();
    final bold = AppText.bodyMedium(color: AppColors.primaryDark)
        .copyWith(fontWeight: FontWeight.w600);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(a, style: style)),
        SizedBox(
          width: 46,
          child: Text(b, textAlign: TextAlign.right, style: style),
        ),
        SizedBox(
          width: 46,
          child: Text(c, textAlign: TextAlign.right, style: style),
        ),
        SizedBox(
          width: 46,
          child: Text(
            d,
            textAlign: TextAlign.right,
            style: header ? style : bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final conditions = widget.result.conditions;
    final selected = conditions.isEmpty ? null : conditions[_selected];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Detail Perhitungan'),
            Expanded(
              child: selected == null
                  ? Center(
                      child: Text(
                        'Tidak ada perhitungan untuk ditampilkan.',
                        style: AppText.body(color: AppColors.textMuted),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      children: [
                        if (conditions.length > 1) ...[
                          FilterChips(
                            labels: conditions
                                .map((c) => c.conditionName)
                                .toList(),
                            selectedIndex: _selected,
                            onSelected: (i) => setState(() => _selected = i),
                          ),
                          const SizedBox(height: 16),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Kondisi: ${selected.conditionName}',
                                style: AppText.h3(),
                              ),
                            ),
                            RiskBadge(level: selected.level),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rumus Certainty Factor',
                                style: AppText.caption(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'CF(H,E) = CF pakar × CF pengguna',
                                style: AppText.bodyMedium(),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'CF gabungan = CF1 + CF2 × (1 − CF1)',
                                style: AppText.bodyMedium(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppCard(
                          radius: 20,
                          child: Column(
                            children: [
                              _tableRow(
                                'Gejala',
                                'Pakar',
                                'User',
                                'CF',
                                header: true,
                              ),
                              const SizedBox(height: 12),
                              for (final s in selected.steps) ...[
                                _tableRow(
                                  '${s.symptomId} ${s.symptomName}',
                                  Fmt.cf2(s.cfExpert),
                                  Fmt.cf2(s.cfUser),
                                  Fmt.cf2(s.cfHe),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppCard(
                          radius: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Kombinasi CF', style: AppText.h3()),
                              const SizedBox(height: 10),
                              for (final s in selected.steps) ...[
                                Text(
                                  s.previous == null
                                      ? '${s.symptomId}: ${Fmt.cf2(s.cfExpert)} × ${Fmt.cf2(s.cfUser)} = ${Fmt.cf4(s.cfHe)}'
                                      : '${Fmt.cf4(s.previous!)} + ${Fmt.cf4(s.cfHe)} × (1 − ${Fmt.cf4(s.previous!)}) = ${Fmt.cf4(s.cfCombined)}',
                                  style: AppText.body(),
                                ),
                                const SizedBox(height: 8),
                              ],
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: selected.level.softColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'CF akhir',
                                        style: AppText.bodyMedium(
                                          color: selected.level.color,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${Fmt.cf4(selected.cf)} = ${Fmt.pct(selected.cf)}',
                                      style: AppText.h3(
                                        color: selected.level.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        AppButton(
                          label: 'Kembali ke Hasil',
                          onPressed: () => Navigator.of(context).pop(),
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

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';

class CfDetailScreen extends StatefulWidget {
  const CfDetailScreen({super.key, required this.result});

  final ScreeningResult result;

  @override
  State<CfDetailScreen> createState() => _CfDetailScreenState();
}

class _CfDetailScreenState extends State<CfDetailScreen> {
  int _selected = 0;

  Widget _tableRow(
    String a,
    String b,
    String c,
    String d, {
    bool header = false,
  }) {
    final style = header ? AppText.caption() : AppText.body();
    final bold = AppText.bodyMedium(color: AppColors.primaryDark)
        .copyWith(fontWeight: FontWeight.w600);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(a, style: style)),
        SizedBox(
          width: 46,
          child: Text(b, textAlign: TextAlign.right, style: style),
        ),
        SizedBox(
          width: 46,
          child: Text(c, textAlign: TextAlign.right, style: style),
        ),
        SizedBox(
          width: 46,
          child: Text(
            d,
            textAlign: TextAlign.right,
            style: header ? style : bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final conditions = widget.result.conditions;
    final selected = conditions.isEmpty ? null : conditions[_selected];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Detail Perhitungan'),
            Expanded(
              child: selected == null
                  ? Center(
                      child: Text(
                        'Tidak ada perhitungan untuk ditampilkan.',
                        style: AppText.body(color: AppColors.textMuted),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      children: [
                        if (conditions.length > 1) ...[
                          FilterChips(
                            labels: conditions
                                .map((c) => c.conditionName)
                                .toList(),
                            selectedIndex: _selected,
                            onSelected: (i) => setState(() => _selected = i),
                          ),
                          const SizedBox(height: 16),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Kondisi: ${selected.conditionName}',
                                style: AppText.h3(),
                              ),
                            ),
                            RiskBadge(level: selected.level),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rumus Certainty Factor',
                                style: AppText.caption(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'CF(H,E) = CF pakar × CF pengguna',
                                style: AppText.bodyMedium(),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'CF gabungan = CF1 + CF2 × (1 − CF1)',
                                style: AppText.bodyMedium(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppCard(
                          radius: 20,
                          child: Column(
                            children: [
                              _tableRow(
                                'Gejala',
                                'Pakar',
                                'User',
                                'CF',
                                header: true,
                              ),
                              const SizedBox(height: 12),
                              for (final s in selected.steps) ...[
                                _tableRow(
                                  '${s.symptomId} ${s.symptomName}',
                                  Fmt.cf2(s.cfExpert),
                                  Fmt.cf2(s.cfUser),
                                  Fmt.cf2(s.cfHe),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppCard(
                          radius: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Kombinasi CF', style: AppText.h3()),
                              const SizedBox(height: 10),
                              for (final s in selected.steps) ...[
                                Text(
                                  s.previous == null
                                      ? '${s.symptomId}: ${Fmt.cf2(s.cfExpert)} × ${Fmt.cf2(s.cfUser)} = ${Fmt.cf4(s.cfHe)}'
                                      : '${Fmt.cf4(s.previous!)} + ${Fmt.cf4(s.cfHe)} × (1 − ${Fmt.cf4(s.previous!)}) = ${Fmt.cf4(s.cfCombined)}',
                                  style: AppText.body(),
                                ),
                                const SizedBox(height: 8),
                              ],
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: selected.level.softColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'CF akhir',
                                        style: AppText.bodyMedium(
                                          color: selected.level.color,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${Fmt.cf4(selected.cf)} = ${Fmt.pct(selected.cf)}',
                                      style: AppText.h3(
                                        color: selected.level.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        AppButton(
                          label: 'Kembali ke Hasil',
                          onPressed: () => Navigator.of(context).pop(),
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
