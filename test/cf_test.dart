import 'package:flutter_test/flutter_test.dart';
import 'package:sibunda/knowledge_base.dart';
import 'package:sibunda/models.dart';
import 'package:sibunda/services.dart';

ConditionResult _cond(List<ConditionResult> r, String id) =>
    r.firstWhere((c) => c.conditionId == id);

void main() {
  const service = CertaintyFactorService();

  test('CF(H,E) = CF pakar x CF pengguna', () {
    // Pusing: preeklamsia 0,6 (Aji 2018) x 0,8
    final p01 = _cond(service.evaluate({'G01': 0.8}), 'P01');
    expect(p01.steps.single.cfHe, closeTo(0.48, 1e-9));
    expect(p01.cf, closeTo(0.48, 1e-9));
  });

  test('Preeklamsia sama dengan contoh hitung Aji dkk. (2018): 0,98656', () {
    // Lima gejala dengan keyakinan pengguna 1,0: 0,6; 0,58; 0,6; 0,5; 0,6
    final p01 = _cond(
      service.evaluate(
          {'G01': 1.0, 'G02': 1.0, 'G05': 1.0, 'G06': 1.0, 'G07': 1.0}),
      'P01',
    );
    expect(p01.cf, closeTo(0.98656, 1e-9));
    expect(p01.steps.length, 5);
  });

  test('Anemia: CF = MB - MD lalu digabung', () {
    // G08: 0,8 - 0,05 = 0,75; G09: 0,75 - 0,1 = 0,65
    final r = service.evaluate({'G08': 1.0, 'G09': 1.0});
    expect(r.length, 1);
    final p02 = _cond(r, 'P02');
    expect(p02.steps[0].cfHe, closeTo(0.75, 1e-9));
    expect(p02.cf, closeTo(0.75 + 0.65 * (1 - 0.75), 1e-9)); // 0,9125
  });

  test('Diabetes gestasional: bobot Insani dkk. (2018)', () {
    // G14 sering haus 0,7; G22 gula darah > 140 mg/dl 0,9
    final r = service.evaluate({'G14': 1.0, 'G22': 1.0});
    expect(r.length, 1);
    expect(_cond(r, 'P03').cf, closeTo(0.7 + 0.9 * (1 - 0.7), 1e-9)); // 0,97
  });

  test('Gejala bersama dihitung pada setiap kondisi terkait', () {
    // G01 Pusing ada di P01 (0,6), P02 (0,55), dan P03 (0,1)
    final r = service.evaluate({'G01': 1.0});
    expect(_cond(r, 'P01').cf, closeTo(0.6, 1e-9));
    expect(_cond(r, 'P02').cf, closeTo(0.55, 1e-9));
    expect(_cond(r, 'P03').cf, closeTo(0.1, 1e-9));
  });

  test('Hasil kosong jika semua jawaban 0', () {
    expect(service.evaluate({'G01': 0.0, 'G08': 0.0}), isEmpty);
  });

  test('Hasil terurut dari CF tertinggi', () {
    final r = service.evaluate({'G01': 1.0, 'G08': 1.0});
    for (var i = 1; i < r.length; i++) {
      expect(r[i - 1].cf >= r[i].cf, isTrue);
    }
    expect(r.first.conditionId, 'P02');
  });

  test('Hanya tiga kondisi diagnosis', () {
    final all = service.evaluate({
      for (final s in KnowledgeBase.symptoms) s.id: 1.0,
    });
    expect(
      all.map((r) => r.conditionName).toSet(),
      {'Preeklamsia', 'Anemia kehamilan', 'Diabetes gestasional'},
    );
  });

  test('Setiap gejala pada aturan terdaftar di daftar gejala', () {
    final ids = KnowledgeBase.symptoms.map((s) => s.id).toSet();
    for (final rules in KnowledgeBase.rules.values) {
      expect(ids.containsAll(rules.keys), isTrue);
    }
  });

  test('Kategori risiko sesuai ambang', () {
    expect(riskLevelFromCf(0.39), RiskLevel.low);
    expect(riskLevelFromCf(0.4), RiskLevel.medium);
    expect(riskLevelFromCf(0.59), RiskLevel.medium);
    expect(riskLevelFromCf(0.6), RiskLevel.high);
  });

  test('Tanda bahaya terdeteksi dan tidak menghasilkan diagnosis', () {
    expect(service.hasDanger({'G23': 0.8}), isTrue);
    expect(service.hasDanger({'G24': 0.6}), isTrue);
    expect(service.hasDanger({'G05': 1.0}), isTrue); // kejang
    expect(service.hasDanger({'G23': 0.4}), isFalse);
    expect(service.hasDanger({'G01': 1.0}), isFalse);
    expect(service.evaluate({'G23': 1.0, 'G24': 1.0}), isEmpty);
  });
}
