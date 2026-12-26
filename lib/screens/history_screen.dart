<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../providers.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'patient_form_screen.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _filter = 0; // 0 semua, 1 tinggi, 2 sedang, 3 rendah

  RiskLevel? get _level {
    switch (_filter) {
      case 1:
        return RiskLevel.high;
      case 2:
        return RiskLevel.medium;
      case 3:
        return RiskLevel.low;
      default:
        return null;
    }
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: AppText.h3()),
        content: Text(body, style: AppText.body()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',
                style: AppText.bodyMedium(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action,
                style: AppText.bodyMedium(color: AppColors.riskHigh)),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final all = history.items;
    final items =
        _level == null ? all : all.where((e) => e.level == _level).toList();

    return SafeArea(
      bottom: false,
      child: all.isEmpty
          ? _EmptyState(
              onStart: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const PatientFormScreen()),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text('Riwayat Skrining', style: AppText.h1())),
                    IconButton(
                      tooltip: 'Hapus semua riwayat',
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.textMuted),
                      onPressed: () async {
                        final ok = await _confirm(
                          'Hapus semua riwayat?',
                          'Seluruh hasil skrining yang tersimpan akan dihapus.',
                          'Hapus',
                        );
                        if (ok && context.mounted) {
                          await context.read<HistoryProvider>().clear();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _Stat(
                        value: '${history.total}',
                        label: 'Total skrining',
                        color: AppColors.text),
                    const SizedBox(width: 10),
                    _Stat(
                      value: '${history.highCount}',
                      label: 'Risiko tinggi',
                      color: AppColors.riskHigh,
                    ),
                    const SizedBox(width: 10),
                    _Stat(
                      value:
                          all.isEmpty ? '-' : _shortDate(all.first.createdAt),
                      label: 'Terakhir',
                      color: AppColors.primaryDark,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilterChips(
                  labels: const ['Semua', 'Tinggi', 'Sedang', 'Rendah'],
                  selectedIndex: _filter,
                  onSelected: (i) => setState(() => _filter = i),
                ),
                const SizedBox(height: 16),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'Tidak ada riwayat dengan filter ini.',
                        style: AppText.body(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                for (final item in items) ...[
                  Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => _confirm(
                      'Hapus riwayat ini?',
                      'Hasil skrining ${Fmt.date(item.createdAt)} akan dihapus.',
                      'Hapus',
                    ),
                    onDismissed: (_) =>
                        context.read<HistoryProvider>().remove(item.id),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: AppColors.riskHighSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.delete_outline,
                          color: AppColors.riskHigh),
                    ),
                    child: _HistoryCard(result: item),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }

  String _shortDate(DateTime d) => Fmt.date(d).split(' ').take(2).join(' ');
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(value, style: AppText.h2(color: color)),
            Text(label, style: AppText.caption()),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.result});

  final ScreeningResult result;

  @override
  Widget build(BuildContext context) {
    final level = result.level;
    final title = result.top == null
        ? (result.hasDanger
            ? 'Ada tanda bahaya'
            : 'Tidak ada risiko signifikan')
        : '${result.top!.conditionName} • CF ${Fmt.pct(result.topCf)}';

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ResultScreen(result: result, fromHistory: true),
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 5, color: level.color),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 14,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(Fmt.date(result.createdAt),
                                        style: AppText.caption()),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(title, style: AppText.bodyMedium()),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          RiskBadge(level: level),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Riwayat Skrining', style: AppText.h1()),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 148,
                  height: 148,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.assignment_outlined,
                        size: 44, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Belum ada riwayat', style: AppText.h2()),
                const SizedBox(height: 8),
                Text(
                  'Lakukan skrining pertama Bunda. Hasilnya akan tersimpan di sini agar mudah dipantau.',
                  textAlign: TextAlign.center,
                  style: AppText.body(color: AppColors.textMuted),
                ),
                const SizedBox(height: 20),
                AppButton(label: 'Mulai Skrining', onPressed: onStart),
              ],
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

import '../models.dart';
import '../providers.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'patient_form_screen.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _filter = 0; // 0 semua, 1 tinggi, 2 sedang, 3 rendah

  RiskLevel? get _level {
    switch (_filter) {
      case 1:
        return RiskLevel.high;
      case 2:
        return RiskLevel.medium;
      case 3:
        return RiskLevel.low;
      default:
        return null;
    }
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: AppText.h3()),
        content: Text(body, style: AppText.body()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',
                style: AppText.bodyMedium(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action,
                style: AppText.bodyMedium(color: AppColors.riskHigh)),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final all = history.items;
    final items =
        _level == null ? all : all.where((e) => e.level == _level).toList();

    return SafeArea(
      bottom: false,
      child: all.isEmpty
          ? _EmptyState(
              onStart: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const PatientFormScreen()),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text('Riwayat Skrining', style: AppText.h1())),
                    IconButton(
                      tooltip: 'Hapus semua riwayat',
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.textMuted),
                      onPressed: () async {
                        final ok = await _confirm(
                          'Hapus semua riwayat?',
                          'Seluruh hasil skrining yang tersimpan akan dihapus.',
                          'Hapus',
                        );
                        if (ok && context.mounted) {
                          await context.read<HistoryProvider>().clear();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _Stat(
                        value: '${history.total}',
                        label: 'Total skrining',
                        color: AppColors.text),
                    const SizedBox(width: 10),
                    _Stat(
                      value: '${history.highCount}',
                      label: 'Risiko tinggi',
                      color: AppColors.riskHigh,
                    ),
                    const SizedBox(width: 10),
                    _Stat(
                      value:
                          all.isEmpty ? '-' : _shortDate(all.first.createdAt),
                      label: 'Terakhir',
                      color: AppColors.primaryDark,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilterChips(
                  labels: const ['Semua', 'Tinggi', 'Sedang', 'Rendah'],
                  selectedIndex: _filter,
                  onSelected: (i) => setState(() => _filter = i),
                ),
                const SizedBox(height: 16),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'Tidak ada riwayat dengan filter ini.',
                        style: AppText.body(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                for (final item in items) ...[
                  Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => _confirm(
                      'Hapus riwayat ini?',
                      'Hasil skrining ${Fmt.date(item.createdAt)} akan dihapus.',
                      'Hapus',
                    ),
                    onDismissed: (_) =>
                        context.read<HistoryProvider>().remove(item.id),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: AppColors.riskHighSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.delete_outline,
                          color: AppColors.riskHigh),
                    ),
                    child: _HistoryCard(result: item),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }

  String _shortDate(DateTime d) => Fmt.date(d).split(' ').take(2).join(' ');
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(value, style: AppText.h2(color: color)),
            Text(label, style: AppText.caption()),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.result});

  final ScreeningResult result;

  @override
  Widget build(BuildContext context) {
    final level = result.level;
    final title = result.top == null
        ? (result.hasDanger
            ? 'Ada tanda bahaya'
            : 'Tidak ada risiko signifikan')
        : '${result.top!.conditionName} • CF ${Fmt.pct(result.topCf)}';

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ResultScreen(result: result, fromHistory: true),
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 5, color: level.color),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 14,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(Fmt.date(result.createdAt),
                                        style: AppText.caption()),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(title, style: AppText.bodyMedium()),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          RiskBadge(level: level),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Riwayat Skrining', style: AppText.h1()),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 148,
                  height: 148,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.assignment_outlined,
                        size: 44, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Belum ada riwayat', style: AppText.h2()),
                const SizedBox(height: 8),
                Text(
                  'Lakukan skrining pertama Bunda. Hasilnya akan tersimpan di sini agar mudah dipantau.',
                  textAlign: TextAlign.center,
                  style: AppText.body(color: AppColors.textMuted),
                ),
                const SizedBox(height: 20),
                AppButton(label: 'Mulai Skrining', onPressed: onStart),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
