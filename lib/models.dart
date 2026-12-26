<<<<<<< HEAD
import 'package:flutter/material.dart';

import 'theme.dart';

enum RiskLevel { low, medium, high }

/// Ambang batas risiko (keputusan perancangan, berdasarkan istilah nilai CF
/// pada Tabel 1 Aji dkk., 2018, hlm. 2129: mungkin 0,4; kemungkinan besar 0,6):
/// Rendah < 40%, Sedang 40% sampai < 60%, Tinggi >= 60%.
RiskLevel riskLevelFromCf(double cf) {
  if (cf >= 0.6) return RiskLevel.high;
  if (cf >= 0.4) return RiskLevel.medium;
  return RiskLevel.low;
}

extension RiskLevelX on RiskLevel {
  String get label {
    switch (this) {
      case RiskLevel.low:
        return 'Risiko Rendah';
      case RiskLevel.medium:
        return 'Risiko Sedang';
      case RiskLevel.high:
        return 'Risiko Tinggi';
    }
  }

  String get shortLabel {
    switch (this) {
      case RiskLevel.low:
        return 'Rendah';
      case RiskLevel.medium:
        return 'Sedang';
      case RiskLevel.high:
        return 'Tinggi';
    }
  }

  Color get color {
    switch (this) {
      case RiskLevel.low:
        return AppColors.riskLow;
      case RiskLevel.medium:
        return AppColors.riskMedium;
      case RiskLevel.high:
        return AppColors.riskHigh;
    }
  }

  Color get softColor {
    switch (this) {
      case RiskLevel.low:
        return AppColors.riskLowSoft;
      case RiskLevel.medium:
        return AppColors.riskMediumSoft;
      case RiskLevel.high:
        return AppColors.riskHighSoft;
    }
  }
}

class Symptom {
  const Symptom({
    required this.id,
    required this.category,
    required this.shortName,
    required this.question,
    required this.help,
    this.isDanger = false,
  });

  final String id;
  final String category;
  final String shortName;
  final String question;
  final String help;

  /// Gejala yang memicu banner tanda bahaya pada hasil.
  final bool isDanger;
}

class AnswerChoice {
  const AnswerChoice(this.label, this.value);

  final String label;
  final double value;
}

class Condition {
  const Condition({
    required this.id,
    required this.name,
    required this.description,
  });

  final String id;
  final String name;
  final String description;
}

class PatientData {
  const PatientData({
    required this.name,
    required this.age,
    required this.gestationWeeks,
    required this.pregnancyNumber,
  });

  final String name;
  final int age;
  final int gestationWeeks;
  final int pregnancyNumber;

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'gestationWeeks': gestationWeeks,
        'pregnancyNumber': pregnancyNumber,
      };

  factory PatientData.fromJson(Map<String, dynamic> json) => PatientData(
        name: json['name'] as String? ?? '',
        age: (json['age'] as num?)?.toInt() ?? 0,
        gestationWeeks: (json['gestationWeeks'] as num?)?.toInt() ?? 0,
        pregnancyNumber: (json['pregnancyNumber'] as num?)?.toInt() ?? 1,
      );
}

class CfStep {
  const CfStep({
    required this.symptomId,
    required this.symptomName,
    required this.cfExpert,
    required this.cfUser,
    required this.cfHe,
    required this.previous,
    required this.cfCombined,
  });

  final String symptomId;
  final String symptomName;
  final double cfExpert;
  final double cfUser;

  /// CF(H,E) = CF pakar x CF pengguna.
  final double cfHe;

  /// CF gabungan sebelum langkah ini (null pada langkah pertama).
  final double? previous;

  /// CF gabungan setelah langkah ini.
  final double cfCombined;

  Map<String, dynamic> toJson() => {
        'symptomId': symptomId,
        'symptomName': symptomName,
        'cfExpert': cfExpert,
        'cfUser': cfUser,
        'cfHe': cfHe,
        'previous': previous,
        'cfCombined': cfCombined,
      };

  factory CfStep.fromJson(Map<String, dynamic> json) => CfStep(
        symptomId: json['symptomId'] as String,
        symptomName: json['symptomName'] as String,
        cfExpert: (json['cfExpert'] as num).toDouble(),
        cfUser: (json['cfUser'] as num).toDouble(),
        cfHe: (json['cfHe'] as num).toDouble(),
        previous: (json['previous'] as num?)?.toDouble(),
        cfCombined: (json['cfCombined'] as num).toDouble(),
      );
}

class ConditionResult {
  const ConditionResult({
    required this.conditionId,
    required this.conditionName,
    required this.cf,
    required this.steps,
  });

  final String conditionId;
  final String conditionName;
  final double cf;
  final List<CfStep> steps;

  RiskLevel get level => riskLevelFromCf(cf);

  Map<String, dynamic> toJson() => {
        'conditionId': conditionId,
        'conditionName': conditionName,
        'cf': cf,
        'steps': steps.map((s) => s.toJson()).toList(),
      };

  factory ConditionResult.fromJson(Map<String, dynamic> json) =>
      ConditionResult(
        conditionId: json['conditionId'] as String,
        conditionName: json['conditionName'] as String,
        cf: (json['cf'] as num).toDouble(),
        steps: (json['steps'] as List<dynamic>)
            .map((e) => CfStep.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ScreeningResult {
  const ScreeningResult({
    required this.id,
    required this.createdAt,
    required this.patient,
    required this.answers,
    required this.conditions,
    required this.hasDanger,
  });

  final String id;
  final DateTime createdAt;
  final PatientData patient;
  final Map<String, double> answers;

  /// Terurut dari CF tertinggi.
  final List<ConditionResult> conditions;
  final bool hasDanger;

  ConditionResult? get top => conditions.isEmpty ? null : conditions.first;
  double get topCf => top?.cf ?? 0;
  RiskLevel get level => riskLevelFromCf(topCf);

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'patient': patient.toJson(),
        'answers': answers,
        'conditions': conditions.map((c) => c.toJson()).toList(),
        'hasDanger': hasDanger,
      };

  factory ScreeningResult.fromJson(Map<String, dynamic> json) =>
      ScreeningResult(
        id: json['id'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        patient: PatientData.fromJson(json['patient'] as Map<String, dynamic>),
        answers: (json['answers'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
        conditions: (json['conditions'] as List<dynamic>)
            .map((e) => ConditionResult.fromJson(e as Map<String, dynamic>))
            .toList(),
        hasDanger: json['hasDanger'] as bool? ?? false,
      );
}
=======
import 'package:flutter/material.dart';

import 'theme.dart';

enum RiskLevel { low, medium, high }

/// Ambang batas risiko (keputusan perancangan, berdasarkan istilah nilai CF
/// pada Tabel 1 Aji dkk., 2018, hlm. 2129: mungkin 0,4; kemungkinan besar 0,6):
/// Rendah < 40%, Sedang 40% sampai < 60%, Tinggi >= 60%.
RiskLevel riskLevelFromCf(double cf) {
  if (cf >= 0.6) return RiskLevel.high;
  if (cf >= 0.4) return RiskLevel.medium;
  return RiskLevel.low;
}

extension RiskLevelX on RiskLevel {
  String get label {
    switch (this) {
      case RiskLevel.low:
        return 'Risiko Rendah';
      case RiskLevel.medium:
        return 'Risiko Sedang';
      case RiskLevel.high:
        return 'Risiko Tinggi';
    }
  }

  String get shortLabel {
    switch (this) {
      case RiskLevel.low:
        return 'Rendah';
      case RiskLevel.medium:
        return 'Sedang';
      case RiskLevel.high:
        return 'Tinggi';
    }
  }

  Color get color {
    switch (this) {
      case RiskLevel.low:
        return AppColors.riskLow;
      case RiskLevel.medium:
        return AppColors.riskMedium;
      case RiskLevel.high:
        return AppColors.riskHigh;
    }
  }

  Color get softColor {
    switch (this) {
      case RiskLevel.low:
        return AppColors.riskLowSoft;
      case RiskLevel.medium:
        return AppColors.riskMediumSoft;
      case RiskLevel.high:
        return AppColors.riskHighSoft;
    }
  }
}

class Symptom {
  const Symptom({
    required this.id,
    required this.category,
    required this.shortName,
    required this.question,
    required this.help,
    this.isDanger = false,
  });

  final String id;
  final String category;
  final String shortName;
  final String question;
  final String help;

  /// Gejala yang memicu banner tanda bahaya pada hasil.
  final bool isDanger;
}

class AnswerChoice {
  const AnswerChoice(this.label, this.value);

  final String label;
  final double value;
}

class Condition {
  const Condition({
    required this.id,
    required this.name,
    required this.description,
  });

  final String id;
  final String name;
  final String description;
}

class PatientData {
  const PatientData({
    required this.name,
    required this.age,
    required this.gestationWeeks,
    required this.pregnancyNumber,
  });

  final String name;
  final int age;
  final int gestationWeeks;
  final int pregnancyNumber;

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'gestationWeeks': gestationWeeks,
        'pregnancyNumber': pregnancyNumber,
      };

  factory PatientData.fromJson(Map<String, dynamic> json) => PatientData(
        name: json['name'] as String? ?? '',
        age: (json['age'] as num?)?.toInt() ?? 0,
        gestationWeeks: (json['gestationWeeks'] as num?)?.toInt() ?? 0,
        pregnancyNumber: (json['pregnancyNumber'] as num?)?.toInt() ?? 1,
      );
}

class CfStep {
  const CfStep({
    required this.symptomId,
    required this.symptomName,
    required this.cfExpert,
    required this.cfUser,
    required this.cfHe,
    required this.previous,
    required this.cfCombined,
  });

  final String symptomId;
  final String symptomName;
  final double cfExpert;
  final double cfUser;

  /// CF(H,E) = CF pakar x CF pengguna.
  final double cfHe;

  /// CF gabungan sebelum langkah ini (null pada langkah pertama).
  final double? previous;

  /// CF gabungan setelah langkah ini.
  final double cfCombined;

  Map<String, dynamic> toJson() => {
        'symptomId': symptomId,
        'symptomName': symptomName,
        'cfExpert': cfExpert,
        'cfUser': cfUser,
        'cfHe': cfHe,
        'previous': previous,
        'cfCombined': cfCombined,
      };

  factory CfStep.fromJson(Map<String, dynamic> json) => CfStep(
        symptomId: json['symptomId'] as String,
        symptomName: json['symptomName'] as String,
        cfExpert: (json['cfExpert'] as num).toDouble(),
        cfUser: (json['cfUser'] as num).toDouble(),
        cfHe: (json['cfHe'] as num).toDouble(),
        previous: (json['previous'] as num?)?.toDouble(),
        cfCombined: (json['cfCombined'] as num).toDouble(),
      );
}

class ConditionResult {
  const ConditionResult({
    required this.conditionId,
    required this.conditionName,
    required this.cf,
    required this.steps,
  });

  final String conditionId;
  final String conditionName;
  final double cf;
  final List<CfStep> steps;

  RiskLevel get level => riskLevelFromCf(cf);

  Map<String, dynamic> toJson() => {
        'conditionId': conditionId,
        'conditionName': conditionName,
        'cf': cf,
        'steps': steps.map((s) => s.toJson()).toList(),
      };

  factory ConditionResult.fromJson(Map<String, dynamic> json) =>
      ConditionResult(
        conditionId: json['conditionId'] as String,
        conditionName: json['conditionName'] as String,
        cf: (json['cf'] as num).toDouble(),
        steps: (json['steps'] as List<dynamic>)
            .map((e) => CfStep.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ScreeningResult {
  const ScreeningResult({
    required this.id,
    required this.createdAt,
    required this.patient,
    required this.answers,
    required this.conditions,
    required this.hasDanger,
  });

  final String id;
  final DateTime createdAt;
  final PatientData patient;
  final Map<String, double> answers;

  /// Terurut dari CF tertinggi.
  final List<ConditionResult> conditions;
  final bool hasDanger;

  ConditionResult? get top => conditions.isEmpty ? null : conditions.first;
  double get topCf => top?.cf ?? 0;
  RiskLevel get level => riskLevelFromCf(topCf);

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'patient': patient.toJson(),
        'answers': answers,
        'conditions': conditions.map((c) => c.toJson()).toList(),
        'hasDanger': hasDanger,
      };

  factory ScreeningResult.fromJson(Map<String, dynamic> json) =>
      ScreeningResult(
        id: json['id'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        patient: PatientData.fromJson(json['patient'] as Map<String, dynamic>),
        answers: (json['answers'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
        conditions: (json['conditions'] as List<dynamic>)
            .map((e) => ConditionResult.fromJson(e as Map<String, dynamic>))
            .toList(),
        hasDanger: json['hasDanger'] as bool? ?? false,
      );
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
