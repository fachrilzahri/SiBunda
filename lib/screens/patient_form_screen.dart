<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'symptom_screen.dart';

class PatientFormScreen extends StatefulWidget {
  const PatientFormScreen({super.key, this.editOnly = false});

  /// true: hanya memperbarui data kehamilan (tanpa memulai skrining).
  final bool editOnly;

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _weeks = TextEditingController();
  int _pregnancyNo = 1;

  @override
  void initState() {
    super.initState();
    final saved = context.read<PatientProvider>().patient;
    if (saved != null) {
      _name.text = saved.name;
      _age.text = saved.age.toString();
      _weeks.text =
          (context.read<PatientProvider>().currentWeeks ?? saved.gestationWeeks)
              .toString();
      _pregnancyNo = saved.pregnancyNumber;
    } else {
      final fullName = context.read<AuthProvider>().fullName;
      if (fullName.isNotEmpty) _name.text = fullName;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _weeks.dispose();
    super.dispose();
  }

  bool _inRange(String text, int min, int max) {
    final v = int.tryParse(text.trim());
    return v != null && v >= min && v <= max;
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _inRange(_age.text, 10, 60) &&
      _inRange(_weeks.text, 1, 42);

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final data = PatientData(
      name: _name.text.trim(),
      age: int.parse(_age.text.trim()),
      gestationWeeks: int.parse(_weeks.text.trim()),
      pregnancyNumber: _pregnancyNo,
    );
    await context.read<PatientProvider>().save(data);
    if (!mounted) return;

    if (widget.editOnly) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data kehamilan diperbarui.')),
      );
      return;
    }

    context.read<ScreeningProvider>().start(data);
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SymptomScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: widget.editOnly ? 'Data Kehamilan' : 'Data Ibu Hamil',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Form(
                  key: _formKey,
                  onChanged: () => setState(() {}),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!widget.editOnly) ...[
                        const _StepIndicator(current: 0),
                        const SizedBox(height: 20),
                      ],
                      AppTextField(
                        label: 'Nama Lengkap',
                        hint: 'Masukkan nama lengkap',
                        icon: Icons.person_outline,
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Usia Ibu',
                        hint: 'Contoh: 28 (tahun)',
                        icon: Icons.calendar_today_outlined,
                        controller: _age,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                        validator: (v) => _inRange(v ?? '', 10, 60)
                            ? null
                            : 'Usia harus antara 10 dan 60 tahun',
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Usia Kehamilan',
                        hint: 'Contoh: 24 (minggu)',
                        icon: Icons.schedule,
                        controller: _weeks,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        helper:
                            'Dihitung dari hari pertama haid terakhir (HPHT).',
                        validator: (v) => _inRange(v ?? '', 1, 42)
                            ? null
                            : 'Usia kehamilan harus antara 1 dan 42 minggu',
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Kehamilan ke-',
                                style: AppText.bodyMedium(),
                              ),
                            ),
                            _StepperButton(
                              icon: Icons.remove,
                              label: 'Kurangi',
                              filled: false,
                              onTap: _pregnancyNo > 1
                                  ? () => setState(() => _pregnancyNo--)
                                  : null,
                            ),
                            SizedBox(
                              width: 44,
                              child: Text(
                                '$_pregnancyNo',
                                textAlign: TextAlign.center,
                                style: AppText.h3(),
                              ),
                            ),
                            _StepperButton(
                              icon: Icons.add,
                              label: 'Tambah',
                              filled: true,
                              onTap: _pregnancyNo < 15
                                  ? () => setState(() => _pregnancyNo++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const InfoBanner(
                        icon: Icons.shield_outlined,
                        text: 'Data hanya digunakan untuk skrining dan disimpan di perangkat Bunda.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: AppButton(
                label: widget.editOnly ? 'Simpan' : 'Lanjut ke Gejala',
                onPressed: _valid ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: !enabled
            ? AppColors.border
            : (filled ? AppColors.primary : AppColors.primarySoft),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: filled ? AppColors.onPrimary : AppColors.primaryDark,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    const labels = ['Data', 'Gejala', 'Hasil'];
    final children = <Widget>[];
    for (var i = 0; i < labels.length; i++) {
      final active = i <= current;
      children.add(
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.border,
            shape: BoxShape.circle,
          ),
          child: Text(
            '${i + 1}',
            style: AppText.caption(
              color: active ? AppColors.onPrimary : AppColors.textMuted,
            ),
          ),
        ),
      );
      children.add(const SizedBox(width: 6));
      children.add(
        Text(
          labels[i],
          style: AppText.caption(
            color: active ? AppColors.primaryDark : AppColors.textMuted,
          ),
        ),
      );
      if (i < labels.length - 1) {
        children.add(
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: AppColors.border,
            ),
          ),
        );
      }
    }
    return Row(children: children);
  }
}
=======
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'symptom_screen.dart';

class PatientFormScreen extends StatefulWidget {
  const PatientFormScreen({super.key, this.editOnly = false});

  /// true: hanya memperbarui data kehamilan (tanpa memulai skrining).
  final bool editOnly;

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _weeks = TextEditingController();
  int _pregnancyNo = 1;

  @override
  void initState() {
    super.initState();
    final saved = context.read<PatientProvider>().patient;
    if (saved != null) {
      _name.text = saved.name;
      _age.text = saved.age.toString();
      _weeks.text =
          (context.read<PatientProvider>().currentWeeks ?? saved.gestationWeeks)
              .toString();
      _pregnancyNo = saved.pregnancyNumber;
    } else {
      final fullName = context.read<AuthProvider>().fullName;
      if (fullName.isNotEmpty) _name.text = fullName;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _weeks.dispose();
    super.dispose();
  }

  bool _inRange(String text, int min, int max) {
    final v = int.tryParse(text.trim());
    return v != null && v >= min && v <= max;
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _inRange(_age.text, 10, 60) &&
      _inRange(_weeks.text, 1, 42);

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final data = PatientData(
      name: _name.text.trim(),
      age: int.parse(_age.text.trim()),
      gestationWeeks: int.parse(_weeks.text.trim()),
      pregnancyNumber: _pregnancyNo,
    );
    await context.read<PatientProvider>().save(data);
    if (!mounted) return;

    if (widget.editOnly) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data kehamilan diperbarui.')),
      );
      return;
    }

    context.read<ScreeningProvider>().start(data);
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SymptomScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: widget.editOnly ? 'Data Kehamilan' : 'Data Ibu Hamil',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Form(
                  key: _formKey,
                  onChanged: () => setState(() {}),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!widget.editOnly) ...[
                        const _StepIndicator(current: 0),
                        const SizedBox(height: 20),
                      ],
                      AppTextField(
                        label: 'Nama Lengkap',
                        hint: 'Masukkan nama lengkap',
                        icon: Icons.person_outline,
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Usia Ibu',
                        hint: 'Contoh: 28 (tahun)',
                        icon: Icons.calendar_today_outlined,
                        controller: _age,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                        validator: (v) => _inRange(v ?? '', 10, 60)
                            ? null
                            : 'Usia harus antara 10 dan 60 tahun',
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Usia Kehamilan',
                        hint: 'Contoh: 24 (minggu)',
                        icon: Icons.schedule,
                        controller: _weeks,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        helper:
                            'Dihitung dari hari pertama haid terakhir (HPHT).',
                        validator: (v) => _inRange(v ?? '', 1, 42)
                            ? null
                            : 'Usia kehamilan harus antara 1 dan 42 minggu',
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Kehamilan ke-',
                                style: AppText.bodyMedium(),
                              ),
                            ),
                            _StepperButton(
                              icon: Icons.remove,
                              label: 'Kurangi',
                              filled: false,
                              onTap: _pregnancyNo > 1
                                  ? () => setState(() => _pregnancyNo--)
                                  : null,
                            ),
                            SizedBox(
                              width: 44,
                              child: Text(
                                '$_pregnancyNo',
                                textAlign: TextAlign.center,
                                style: AppText.h3(),
                              ),
                            ),
                            _StepperButton(
                              icon: Icons.add,
                              label: 'Tambah',
                              filled: true,
                              onTap: _pregnancyNo < 15
                                  ? () => setState(() => _pregnancyNo++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const InfoBanner(
                        icon: Icons.shield_outlined,
                        text: 'Data hanya digunakan untuk skrining dan disimpan di perangkat Bunda.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: AppButton(
                label: widget.editOnly ? 'Simpan' : 'Lanjut ke Gejala',
                onPressed: _valid ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: !enabled
            ? AppColors.border
            : (filled ? AppColors.primary : AppColors.primarySoft),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: filled ? AppColors.onPrimary : AppColors.primaryDark,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    const labels = ['Data', 'Gejala', 'Hasil'];
    final children = <Widget>[];
    for (var i = 0; i < labels.length; i++) {
      final active = i <= current;
      children.add(
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.border,
            shape: BoxShape.circle,
          ),
          child: Text(
            '${i + 1}',
            style: AppText.caption(
              color: active ? AppColors.onPrimary : AppColors.textMuted,
            ),
          ),
        ),
      );
      children.add(const SizedBox(width: 6));
      children.add(
        Text(
          labels[i],
          style: AppText.caption(
            color: active ? AppColors.primaryDark : AppColors.textMuted,
          ),
        ),
      );
      if (i < labels.length - 1) {
        children.add(
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: AppColors.border,
            ),
          ),
        );
      }
    }
    return Row(children: children);
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
