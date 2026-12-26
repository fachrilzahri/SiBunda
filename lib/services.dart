<<<<<<< HEAD
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'knowledge_base.dart';
import 'models.dart';
import 'theme.dart';

class Fmt {
  Fmt._();

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// 0.854 -> "85,4%"
  static String pct(double cf) =>
      '${(cf * 100).toStringAsFixed(1).replaceAll('.', ',')}%';

  /// 0.64 -> "0,64"
  static String cf2(double v) => v.toStringAsFixed(2).replaceAll('.', ',');

  /// 0.8128 -> "0,8128"
  static String cf4(double v) => v.toStringAsFixed(4).replaceAll('.', ',');

  /// 12 Nov 2026
  static String date(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';
}

class CertaintyFactorService {
  const CertaintyFactorService();

  /// Menghitung CF setiap kondisi.
  ///
  /// CF(H,E)  = CF pakar x CF pengguna
  /// CF gabungan = CF1 + CF2 x (1 - CF1)
  ///
  /// Hasil hanya memuat kondisi yang punya minimal satu gejala terjawab > 0,
  /// terurut dari CF tertinggi.
  List<ConditionResult> evaluate(Map<String, double> answers) {
    final results = <ConditionResult>[];

    for (final condition in KnowledgeBase.conditions) {
      final rules =
          KnowledgeBase.rules[condition.id] ?? const <String, double>{};
      final steps = <CfStep>[];
      double combined = 0;

      rules.forEach((symptomId, cfExpert) {
        final cfUser = answers[symptomId] ?? 0;
        if (cfUser <= 0) return;

        final cfHe = cfExpert * cfUser;
        final previous = steps.isEmpty ? null : combined;
        combined = previous == null ? cfHe : previous + cfHe * (1 - previous);

        steps.add(CfStep(
          symptomId: symptomId,
          symptomName: KnowledgeBase.symptomById(symptomId).shortName,
          cfExpert: cfExpert,
          cfUser: cfUser,
          cfHe: cfHe,
          previous: previous,
          cfCombined: combined,
        ));
      });

      if (steps.isNotEmpty) {
        results.add(ConditionResult(
          conditionId: condition.id,
          conditionName: condition.name,
          cf: combined,
          steps: steps,
        ));
      }
    }

    results.sort((a, b) => b.cf.compareTo(a.cf));
    return results;
  }

  bool hasDanger(Map<String, double> answers) {
    return KnowledgeBase.symptoms
        .where((s) => s.isDanger)
        .any((s) => (answers[s.id] ?? 0) >= 0.6);
  }

  ScreeningResult run({
    required PatientData patient,
    required Map<String, double> answers,
  }) {
    final now = DateTime.now();
    return ScreeningResult(
      id: now.microsecondsSinceEpoch.toString(),
      createdAt: now,
      patient: patient,
      answers: Map<String, double>.unmodifiable(answers),
      conditions: evaluate(answers),
      hasDanger: hasDanger(answers),
    );
  }
}

class HistoryRepository {
  const HistoryRepository();

  /// Riwayat disimpan terpisah untuk setiap akun (scope).
  static String _key(String scope) => 'history_v2_$scope';

  Future<List<ScreeningResult>> load(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(scope));
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ScreeningResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(String scope, List<ScreeningResult> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key(scope), jsonEncode(items.map((e) => e.toJson()).toList()));
  }
}

class ContactService {
  ContactService._();

  /// Nomor disimpan terpisah untuk setiap akun (scope).
  static String _key(String? scope) => 'midwife_phone_${scope ?? 'none'}';

  static Future<String?> savedNumber(String? scope) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key(scope));
  }

  /// Membuka dialer ke nomor bidan/faskes. Jika belum diatur, minta nomor dulu.
  static Future<void> callMidwife(BuildContext context, String? scope) async {
    var phone = await savedNumber(scope);
    if (phone == null || phone.isEmpty) {
      if (!context.mounted) return;
      phone = await editNumber(context, scope);
      if (phone == null || phone.isEmpty) return;
    }
    final launched = await launchUrl(Uri(scheme: 'tel', path: phone));
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi telepon.')),
      );
    }
  }

  /// Dialog untuk mengatur nomor bidan/faskes. Mengembalikan nomor tersimpan.
  static Future<String?> editNumber(BuildContext context, String? scope) async {
    final prefs = await SharedPreferences.getInstance();
    if (!context.mounted) return null;
    final controller =
        TextEditingController(text: prefs.getString(_key(scope)) ?? '');
    final formKey = GlobalKey<FormState>();

    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Nomor Bidan / Faskes', style: AppText.h3()),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.phone,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Contoh: 081234567890'),
            validator: (v) {
              final t = (v ?? '').trim();
              if (!RegExp(r'^\+?[0-9]{3,15}$').hasMatch(t)) {
                return 'Masukkan nomor telepon yang valid';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal',
                style: AppText.bodyMedium(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            child: Text('Simpan',
                style: AppText.bodyMedium(color: AppColors.primaryDark)),
          ),
        ],
      ),
    );

    if (value != null) {
      await prefs.setString(_key(scope), value);
    }
    return value;
  }
}
=======
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'knowledge_base.dart';
import 'models.dart';
import 'theme.dart';

class Fmt {
  Fmt._();

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// 0.854 -> "85,4%"
  static String pct(double cf) =>
      '${(cf * 100).toStringAsFixed(1).replaceAll('.', ',')}%';

  /// 0.64 -> "0,64"
  static String cf2(double v) => v.toStringAsFixed(2).replaceAll('.', ',');

  /// 0.8128 -> "0,8128"
  static String cf4(double v) => v.toStringAsFixed(4).replaceAll('.', ',');

  /// 12 Nov 2026
  static String date(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';
}

class CertaintyFactorService {
  const CertaintyFactorService();

  /// Menghitung CF setiap kondisi.
  ///
  /// CF(H,E)  = CF pakar x CF pengguna
  /// CF gabungan = CF1 + CF2 x (1 - CF1)
  ///
  /// Hasil hanya memuat kondisi yang punya minimal satu gejala terjawab > 0,
  /// terurut dari CF tertinggi.
  List<ConditionResult> evaluate(Map<String, double> answers) {
    final results = <ConditionResult>[];

    for (final condition in KnowledgeBase.conditions) {
      final rules =
          KnowledgeBase.rules[condition.id] ?? const <String, double>{};
      final steps = <CfStep>[];
      double combined = 0;

      rules.forEach((symptomId, cfExpert) {
        final cfUser = answers[symptomId] ?? 0;
        if (cfUser <= 0) return;

        final cfHe = cfExpert * cfUser;
        final previous = steps.isEmpty ? null : combined;
        combined = previous == null ? cfHe : previous + cfHe * (1 - previous);

        steps.add(CfStep(
          symptomId: symptomId,
          symptomName: KnowledgeBase.symptomById(symptomId).shortName,
          cfExpert: cfExpert,
          cfUser: cfUser,
          cfHe: cfHe,
          previous: previous,
          cfCombined: combined,
        ));
      });

      if (steps.isNotEmpty) {
        results.add(ConditionResult(
          conditionId: condition.id,
          conditionName: condition.name,
          cf: combined,
          steps: steps,
        ));
      }
    }

    results.sort((a, b) => b.cf.compareTo(a.cf));
    return results;
  }

  bool hasDanger(Map<String, double> answers) {
    return KnowledgeBase.symptoms
        .where((s) => s.isDanger)
        .any((s) => (answers[s.id] ?? 0) >= 0.6);
  }

  ScreeningResult run({
    required PatientData patient,
    required Map<String, double> answers,
  }) {
    final now = DateTime.now();
    return ScreeningResult(
      id: now.microsecondsSinceEpoch.toString(),
      createdAt: now,
      patient: patient,
      answers: Map<String, double>.unmodifiable(answers),
      conditions: evaluate(answers),
      hasDanger: hasDanger(answers),
    );
  }
}

class HistoryRepository {
  const HistoryRepository();

  /// Riwayat disimpan terpisah untuk setiap akun (scope).
  static String _key(String scope) => 'history_v2_$scope';

  Future<List<ScreeningResult>> load(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(scope));
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ScreeningResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(String scope, List<ScreeningResult> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key(scope), jsonEncode(items.map((e) => e.toJson()).toList()));
  }
}

class ContactService {
  ContactService._();

  /// Nomor disimpan terpisah untuk setiap akun (scope).
  static String _key(String? scope) => 'midwife_phone_${scope ?? 'none'}';

  static Future<String?> savedNumber(String? scope) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key(scope));
  }

  /// Membuka dialer ke nomor bidan/faskes. Jika belum diatur, minta nomor dulu.
  static Future<void> callMidwife(BuildContext context, String? scope) async {
    var phone = await savedNumber(scope);
    if (phone == null || phone.isEmpty) {
      if (!context.mounted) return;
      phone = await editNumber(context, scope);
      if (phone == null || phone.isEmpty) return;
    }
    final launched = await launchUrl(Uri(scheme: 'tel', path: phone));
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi telepon.')),
      );
    }
  }

  /// Dialog untuk mengatur nomor bidan/faskes. Mengembalikan nomor tersimpan.
  static Future<String?> editNumber(BuildContext context, String? scope) async {
    final prefs = await SharedPreferences.getInstance();
    if (!context.mounted) return null;
    final controller =
        TextEditingController(text: prefs.getString(_key(scope)) ?? '');
    final formKey = GlobalKey<FormState>();

    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Nomor Bidan / Faskes', style: AppText.h3()),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.phone,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Contoh: 081234567890'),
            validator: (v) {
              final t = (v ?? '').trim();
              if (!RegExp(r'^\+?[0-9]{3,15}$').hasMatch(t)) {
                return 'Masukkan nomor telepon yang valid';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal',
                style: AppText.bodyMedium(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            child: Text('Simpan',
                style: AppText.bodyMedium(color: AppColors.primaryDark)),
          ),
        ],
      ),
    );

    if (value != null) {
      await prefs.setString(_key(scope), value);
    }
    return value;
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
