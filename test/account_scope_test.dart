import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sibunda/models.dart';
import 'package:sibunda/providers.dart';

ScreeningResult _dummy(String id) => ScreeningResult(
      id: id,
      createdAt: DateTime(2026, 12, 22),
      patient: const PatientData(
        name: 'Uji',
        age: 25,
        gestationWeeks: 20,
        pregnancyNumber: 1,
      ),
      answers: const {},
      conditions: const [],
      hasDanger: false,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Riwayat terpisah untuk setiap akun', () async {
    final h = HistoryProvider();
    await h.loadFor('u_novi');
    await h.add(_dummy('1'));
    expect(h.total, 1);

    await h.loadFor('u_elvara');
    expect(h.total, 0);

    await h.loadFor('u_novi');
    expect(h.total, 1);

    await h.loadFor(null);
    expect(h.total, 0);
  });

  test('Data kehamilan terpisah untuk setiap akun', () async {
    final p = PatientProvider();
    await p.loadFor('u_novi');
    await p.save(const PatientData(
      name: 'Novi',
      age: 28,
      gestationWeeks: 24,
      pregnancyNumber: 2,
    ));
    expect(p.patient?.name, 'Novi');

    await p.loadFor('u_elvara');
    expect(p.patient, isNull);

    await p.loadFor('u_novi');
    expect(p.patient?.name, 'Novi');
  });

  test('Tiap akun punya scope berbeda dan email ganda ditolak', () async {
    final a = AuthProvider();
    await a.load();

    expect(
      await a.register(
          name: 'Novi', email: 'novi@mail.com', password: '12345678'),
      isNull,
    );
    final novi = a.scopeId;
    await a.logout();

    expect(
      await a.register(
          name: 'Elvara', email: 'elvara@mail.com', password: '12345678'),
      isNull,
    );
    expect(a.scopeId, isNot(novi));
    await a.logout();

    expect(await a.login(email: 'novi@mail.com', password: '12345678'), isNull);
    expect(a.scopeId, novi);
    expect(a.fullName, 'Novi');
    await a.logout();

    expect(
      await a.register(
          name: 'Lain', email: 'novi@mail.com', password: '12345678'),
      isNotNull,
    );
    expect(await a.login(email: 'novi@mail.com', password: 'salahsalah'),
        isNotNull);
  });

  test('Tamu memakai scope sendiri', () async {
    final a = AuthProvider();
    await a.load();
    await a.continueAsGuest();
    expect(a.scopeId, 'guest');
    expect(a.isGuest, isTrue);
  });
}
