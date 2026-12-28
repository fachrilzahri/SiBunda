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
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  int _filter = 0; // 0 semua, 1 tinggi, 2 sedang, 3 rendah
  bool _selecting = false;
  final Set<String> _selectedIds = {};

  /// Menangani tombol/gestur kembali saat mode pilih aktif.
  /// Mengembalikan true jika membatalkan mode pilih sehingga tidak pindah tab.
  bool handleBack() {
    if (!_selecting) return false;
    _exitSelection();
    return true;
  }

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

  List<ScreeningResult> _filtered(List<ScreeningResult> all) {
    final level = _level;
    return level == null ? all : all.where((e) => e.level == level).toList();
  }

  void _enterSelection({String? initialId}) {
    setState(() {
      _selecting = true;
      _selectedIds.clear();
      if (initialId != null) _selectedIds.add(initialId);
    });
  }

  void _exitSelection() {
    setState(() {
      _selecting = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _deleteSelected(List<ScreeningResult> all) async {
    final count = _selectedIds.length;
    if (count == 0) return;

    final String title;
    final String body;
    if (count == 1) {
      final target = all.where((e) => e.id == _selectedIds.first).firstOrNull;
      title = 'Hapus riwayat ini?';
      body = target == null
          ? 'Hasil skrining yang dipilih akan dihapus.'
          : 'Hasil skrining ${Fmt.date(target.createdAt)} akan dihapus.';
    } else {
      title = 'Hapus $count riwayat?';
      body = '$count hasil skrining yang dipilih akan dihapus.';
    }

    final ok = await _confirm(title, body, 'Hapus');
    if (!ok || !mounted) return;

    final ids = Set<String>.from(_selectedIds);
    await context.read<HistoryProvider>().removeMany(ids);
    if (!mounted) return;
    _exitSelection();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count == 1 ? '1 riwayat dihapus.' : '$count riwayat dihapus.',
        ),
      ),
    );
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
    final items = _filtered(all);
    final selectedCount = _selectedIds.length;

    return SafeArea(
      bottom: false,
      child: all.isEmpty
          ? _EmptyState(
              onStart: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const PatientFormScreen()),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selecting
                                  ? (selectedCount == 0
                                      ? 'Pilih Riwayat'
                                      : '$selectedCount dipilih')
                                  : 'Riwayat Skrining',
                              style: AppText.h1(),
                            ),
                          ),
                          if (_selecting)
                            TextButton(
                              onPressed: _exitSelection,
                              child: Text(
                                'Batal',
                                style: AppText.bodyMedium(
                                    color: AppColors.textMuted),
                              ),
                            )
                          else
                            IconButton(
                              tooltip: 'Pilih riwayat untuk dihapus',
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.textMuted),
                              onPressed: _enterSelection,
                            ),
                        ],
                      ),
                      if (_selecting) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Filter lalu ketuk riwayat yang ingin dihapus.',
                          style: AppText.caption(),
                        ),
                      ],
                      const SizedBox(height: 12),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                              value: all.isEmpty
                                  ? '-'
                                  : _shortDate(all.first.createdAt),
                              label: 'Terakhir',
                              color: AppColors.primaryDark,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilterChips(
                        labels: const ['Semua', 'Tinggi', 'Sedang', 'Rendah'],
                        selectedIndex: _filter,
                        onSelected: (i) {
                          setState(() {
                            _filter = i;
                            if (_selecting) {
                              final visibleIds =
                                  _filtered(all).map((e) => e.id).toSet();
                              _selectedIds
                                  .removeWhere((id) => !visibleIds.contains(id));
                            }
                          });
                        },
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
                        if (_selecting)
                          _HistoryCard(
                            result: item,
                            selecting: true,
                            selected: _selectedIds.contains(item.id),
                            onToggleSelect: () => _toggleSelection(item.id),
                          )
                        else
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
                            child: _HistoryCard(
                              result: item,
                              onLongPress: () =>
                                  _enterSelection(initialId: item.id),
                            ),
                          ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
                if (_selecting)
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: SizedBox(
                      height: 52,
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: selectedCount == 0
                            ? null
                            : () => _deleteSelected(all),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.riskHigh,
                          foregroundColor: AppColors.onPrimary,
                          disabledBackgroundColor: AppColors.disabled,
                          disabledForegroundColor: AppColors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 20),
                        label: Text(
                          selectedCount == 0
                              ? 'Hapus Terpilih'
                              : 'Hapus ($selectedCount)',
                          style: AppText.button(),
                        ),
                      ),
                    ),
                  ),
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: AppText.h2(color: color),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: AppText.caption(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.result,
    this.selecting = false,
    this.selected = false,
    this.onToggleSelect,
    this.onLongPress,
  });

  final ScreeningResult result;
  final bool selecting;
  final bool selected;
  final VoidCallback? onToggleSelect;
  final VoidCallback? onLongPress;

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
          color: selected ? AppColors.riskHighSoft : AppColors.surface,
          border: Border.all(
            color: selected ? AppColors.riskHigh : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: selecting
                ? onToggleSelect
                : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ResultScreen(result: result, fromHistory: true),
                      ),
                    ),
            onLongPress: selecting ? null : onLongPress,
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
                          if (selecting) ...[
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: selected
                                    ? AppColors.riskHigh
                                    : Colors.transparent,
                                border: Border.all(
                                  color: selected
                                      ? AppColors.riskHigh
                                      : AppColors.textMuted,
                                  width: 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: selected
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: AppColors.onPrimary,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                          ],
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
                                    Expanded(
                                      child: Text(
                                        Fmt.date(result.createdAt),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.caption(),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    RiskBadge(level: level),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.bodyMedium(),
                                ),
                              ],
                            ),
                          ),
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
