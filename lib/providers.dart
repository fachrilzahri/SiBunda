<<<<<<< HEAD
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'knowledge_base.dart';
import 'models.dart';
import 'services.dart';

/// Autentikasi lokal (tanpa server): satu akun per perangkat.
class AuthProvider extends ChangeNotifier {
  static const _kAccounts =
      'auth_accounts'; // JSON: {email: {name, email, hash}}
  static const _kLegacyAccount = 'auth_account';
  static const _kSession = 'auth_session'; // 'user' | 'guest'
  static const _kSessionEmail = 'auth_session_email';
  static const _kOnboarding = 'onboarding_done';

  bool _loaded = false;
  bool _onboardingDone = false;
  String? _session;
  String? _sessionEmail;
  Map<String, Map<String, dynamic>> _accounts = {};

  Map<String, dynamic>? get _current =>
      _sessionEmail == null ? null : _accounts[_sessionEmail];

  bool get onboardingDone => _onboardingDone;
  bool get hasSession => _session != null;
  bool get isGuest => _session == 'guest';

  /// Pengenal penyimpanan data: riwayat dan data kehamilan dipisah per akun.
  /// Tamu memakai scope sendiri ('guest'). Null jika belum ada sesi.
  String? get scopeId {
    if (_session == 'guest') return 'guest';
    final e = _sessionEmail;
    if (_session == 'user' && e != null) {
      return 'u_${sha256.convert(utf8.encode(e)).toString().substring(0, 16)}';
    }
    return null;
  }

  String get fullName {
    if (_session == 'user') {
      return (_current?['name'] as String?)?.trim() ?? '';
    }
    return '';
  }

  String get displayName {
    final name = fullName;
    return name.isEmpty ? 'Bunda' : name.split(' ').first;
  }

  String get email =>
      _session == 'user' ? (_current?['email'] as String? ?? '') : '';

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _onboardingDone = prefs.getBool(_kOnboarding) ?? false;
    _session = prefs.getString(_kSession);
    _sessionEmail = prefs.getString(_kSessionEmail);

    final raw = prefs.getString(_kAccounts);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _accounts =
            map.map((k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)));
      } catch (_) {
        _accounts = {};
      }
    }

    // Migrasi dari versi lama yang hanya menyimpan satu akun.
    final legacy = prefs.getString(_kLegacyAccount);
    if (legacy != null) {
      try {
        final acc = Map<String, dynamic>.from(jsonDecode(legacy) as Map);
        final email = acc['email'] as String;
        _accounts.putIfAbsent(email, () => acc);
        if (_session == 'user' && _sessionEmail == null) {
          _sessionEmail = email;
        }
        await prefs.setString(_kAccounts, jsonEncode(_accounts));
        if (_sessionEmail != null) {
          await prefs.setString(_kSessionEmail, _sessionEmail!);
        }
      } catch (_) {}
      await prefs.remove(_kLegacyAccount);
    }

    if (_session == 'user' && (_sessionEmail == null || _current == null)) {
      _session = null;
      _sessionEmail = null;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboarding, true);
    _onboardingDone = true;
    notifyListeners();
  }

  String _hash(String email, String password) {
    return sha256
        .convert(utf8.encode('${email.toLowerCase()}::$password'))
        .toString();
  }

  Future<void> _saveAccounts(SharedPreferences prefs) =>
      prefs.setString(_kAccounts, jsonEncode(_accounts));

  Future<void> _startUserSession(SharedPreferences prefs, String email) async {
    await prefs.setString(_kSession, 'user');
    await prefs.setString(_kSessionEmail, email);
    _session = 'user';
    _sessionEmail = email;
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }
    final prefs = await SharedPreferences.getInstance();
    _accounts[key] = {
      'name': name.trim(),
      'email': key,
      'hash': _hash(key, password),
    };
    await _saveAccounts(prefs);
    await _startUserSession(prefs, key);
    return null;
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> login(
      {required String email, required String password}) async {
    final key = email.trim().toLowerCase();
    final account = _accounts[key];
    if (account == null) {
      return 'Akun belum terdaftar di perangkat ini. Silakan daftar terlebih dahulu.';
    }
    if ((account['hash'] as String) != _hash(key, password)) {
      return 'Email atau kata sandi salah.';
    }
    final prefs = await SharedPreferences.getInstance();
    await _startUserSession(prefs, key);
    return null;
  }

  Future<void> continueAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSession, 'guest');
    await prefs.remove(_kSessionEmail);
    _session = 'guest';
    _sessionEmail = null;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSession);
    await prefs.remove(_kSessionEmail);
    _session = null;
    _sessionEmail = null;
    notifyListeners();
  }
}

class PatientProvider extends ChangeNotifier {
  static const _kPatient = 'patient_profile';
  static const _kSavedAt = 'patient_saved_at';

  String? _scope;
  PatientData? _patient;
  DateTime? _savedAt;

  PatientData? get patient => _patient;

  /// Usia kehamilan saat ini: nilai yang diisi + minggu yang telah berlalu.
  int? get currentWeeks {
    final p = _patient;
    final at = _savedAt;
    if (p == null || at == null) return null;
    final elapsedWeeks = DateTime.now().difference(at).inDays ~/ 7;
    return math.min(42, p.gestationWeeks + elapsedWeeks);
  }

  int? get trimester {
    final w = currentWeeks;
    if (w == null) return null;
    if (w <= 13) return 1;
    if (w <= 27) return 2;
    return 3;
  }

  String _key(String base) => '${base}_$_scope';

  /// Memuat data kehamilan milik akun [scope]. Scope null mengosongkan data.
  Future<void> loadFor(String? scope) async {
    _scope = scope;
    _patient = null;
    _savedAt = null;
    if (scope != null) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(_kPatient));
      final at = prefs.getString(_key(_kSavedAt));
      if (raw != null && at != null) {
        try {
          _patient =
              PatientData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
          _savedAt = DateTime.tryParse(at);
        } catch (_) {
          _patient = null;
          _savedAt = null;
        }
      }
    }
    notifyListeners();
  }

  Future<void> save(PatientData data) async {
    final now = DateTime.now();
    _patient = data;
    _savedAt = now;
    notifyListeners();
    if (_scope == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(_kPatient), jsonEncode(data.toJson()));
    await prefs.setString(_key(_kSavedAt), now.toIso8601String());
  }
}

class HistoryProvider extends ChangeNotifier {
  HistoryProvider({HistoryRepository repository = const HistoryRepository()})
      : _repository = repository;

  final HistoryRepository _repository;
  String? _scope;
  List<ScreeningResult> _items = [];

  List<ScreeningResult> get items => List.unmodifiable(_items);
  int get total => _items.length;
  int get highCount => _items.where((e) => e.level == RiskLevel.high).length;
  ScreeningResult? get latest => _items.isEmpty ? null : _items.first;

  bool contains(String id) => _items.any((e) => e.id == id);

  /// Memuat riwayat milik akun [scope]. Scope null mengosongkan riwayat.
  Future<void> loadFor(String? scope) async {
    _scope = scope;
    _items = scope == null ? [] : await _repository.load(scope);
    notifyListeners();
  }

  Future<void> _persist() async {
    final scope = _scope;
    if (scope != null) {
      await _repository.save(scope, _items);
    }
  }

  Future<void> add(ScreeningResult result) async {
    if (contains(result.id)) return;
    _items = [result, ..._items];
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    _items = _items.where((e) => e.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _items = [];
    notifyListeners();
    await _persist();
  }
}

class ScreeningProvider extends ChangeNotifier {
  ScreeningProvider(
      {CertaintyFactorService service = const CertaintyFactorService()})
      : _service = service;

  final CertaintyFactorService _service;

  PatientData? _patient;
  final Map<String, double> _answers = {};
  int _index = 0;

  List<Symptom> get symptoms => KnowledgeBase.symptoms;
  int get total => symptoms.length;
  int get index => _index;
  Symptom get current => symptoms[_index];
  bool get isFirst => _index == 0;
  bool get isLast => _index == total - 1;
  double get progress => (_index + 1) / total;
  double? get currentAnswer => _answers[current.id];
  bool get hasAnswer => _answers.containsKey(current.id);

  void start(PatientData patient) {
    _patient = patient;
    _answers.clear();
    _index = 0;
    notifyListeners();
  }

  void answer(double value) {
    _answers[current.id] = value;
    notifyListeners();
  }

  void next() {
    if (_index < total - 1) {
      _index++;
      notifyListeners();
    }
  }

  void previous() {
    if (_index > 0) {
      _index--;
      notifyListeners();
    }
  }

  ScreeningResult finish() {
    final patient = _patient;
    if (patient == null) {
      throw StateError('Data ibu hamil belum diisi.');
    }
    return _service.run(patient: patient, answers: _answers);
  }

  void reset() {
    _patient = null;
    _answers.clear();
    _index = 0;
    notifyListeners();
  }
}
=======
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'knowledge_base.dart';
import 'models.dart';
import 'services.dart';

/// Autentikasi lokal (tanpa server): satu akun per perangkat.
class AuthProvider extends ChangeNotifier {
  static const _kAccounts =
      'auth_accounts'; // JSON: {email: {name, email, hash}}
  static const _kLegacyAccount = 'auth_account';
  static const _kSession = 'auth_session'; // 'user' | 'guest'
  static const _kSessionEmail = 'auth_session_email';
  static const _kOnboarding = 'onboarding_done';

  bool _loaded = false;
  bool _onboardingDone = false;
  String? _session;
  String? _sessionEmail;
  Map<String, Map<String, dynamic>> _accounts = {};

  Map<String, dynamic>? get _current =>
      _sessionEmail == null ? null : _accounts[_sessionEmail];

  bool get onboardingDone => _onboardingDone;
  bool get hasSession => _session != null;
  bool get isGuest => _session == 'guest';

  /// Pengenal penyimpanan data: riwayat dan data kehamilan dipisah per akun.
  /// Tamu memakai scope sendiri ('guest'). Null jika belum ada sesi.
  String? get scopeId {
    if (_session == 'guest') return 'guest';
    final e = _sessionEmail;
    if (_session == 'user' && e != null) {
      return 'u_${sha256.convert(utf8.encode(e)).toString().substring(0, 16)}';
    }
    return null;
  }

  String get fullName {
    if (_session == 'user') {
      return (_current?['name'] as String?)?.trim() ?? '';
    }
    return '';
  }

  String get displayName {
    final name = fullName;
    return name.isEmpty ? 'Bunda' : name.split(' ').first;
  }

  String get email =>
      _session == 'user' ? (_current?['email'] as String? ?? '') : '';

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _onboardingDone = prefs.getBool(_kOnboarding) ?? false;
    _session = prefs.getString(_kSession);
    _sessionEmail = prefs.getString(_kSessionEmail);

    final raw = prefs.getString(_kAccounts);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _accounts =
            map.map((k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)));
      } catch (_) {
        _accounts = {};
      }
    }

    // Migrasi dari versi lama yang hanya menyimpan satu akun.
    final legacy = prefs.getString(_kLegacyAccount);
    if (legacy != null) {
      try {
        final acc = Map<String, dynamic>.from(jsonDecode(legacy) as Map);
        final email = acc['email'] as String;
        _accounts.putIfAbsent(email, () => acc);
        if (_session == 'user' && _sessionEmail == null) {
          _sessionEmail = email;
        }
        await prefs.setString(_kAccounts, jsonEncode(_accounts));
        if (_sessionEmail != null) {
          await prefs.setString(_kSessionEmail, _sessionEmail!);
        }
      } catch (_) {}
      await prefs.remove(_kLegacyAccount);
    }

    if (_session == 'user' && (_sessionEmail == null || _current == null)) {
      _session = null;
      _sessionEmail = null;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboarding, true);
    _onboardingDone = true;
    notifyListeners();
  }

  String _hash(String email, String password) {
    return sha256
        .convert(utf8.encode('${email.toLowerCase()}::$password'))
        .toString();
  }

  Future<void> _saveAccounts(SharedPreferences prefs) =>
      prefs.setString(_kAccounts, jsonEncode(_accounts));

  Future<void> _startUserSession(SharedPreferences prefs, String email) async {
    await prefs.setString(_kSession, 'user');
    await prefs.setString(_kSessionEmail, email);
    _session = 'user';
    _sessionEmail = email;
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }
    final prefs = await SharedPreferences.getInstance();
    _accounts[key] = {
      'name': name.trim(),
      'email': key,
      'hash': _hash(key, password),
    };
    await _saveAccounts(prefs);
    await _startUserSession(prefs, key);
    return null;
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> login(
      {required String email, required String password}) async {
    final key = email.trim().toLowerCase();
    final account = _accounts[key];
    if (account == null) {
      return 'Akun belum terdaftar di perangkat ini. Silakan daftar terlebih dahulu.';
    }
    if ((account['hash'] as String) != _hash(key, password)) {
      return 'Email atau kata sandi salah.';
    }
    final prefs = await SharedPreferences.getInstance();
    await _startUserSession(prefs, key);
    return null;
  }

  Future<void> continueAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSession, 'guest');
    await prefs.remove(_kSessionEmail);
    _session = 'guest';
    _sessionEmail = null;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSession);
    await prefs.remove(_kSessionEmail);
    _session = null;
    _sessionEmail = null;
    notifyListeners();
  }
}

class PatientProvider extends ChangeNotifier {
  static const _kPatient = 'patient_profile';
  static const _kSavedAt = 'patient_saved_at';

  String? _scope;
  PatientData? _patient;
  DateTime? _savedAt;

  PatientData? get patient => _patient;

  /// Usia kehamilan saat ini: nilai yang diisi + minggu yang telah berlalu.
  int? get currentWeeks {
    final p = _patient;
    final at = _savedAt;
    if (p == null || at == null) return null;
    final elapsedWeeks = DateTime.now().difference(at).inDays ~/ 7;
    return math.min(42, p.gestationWeeks + elapsedWeeks);
  }

  int? get trimester {
    final w = currentWeeks;
    if (w == null) return null;
    if (w <= 13) return 1;
    if (w <= 27) return 2;
    return 3;
  }

  String _key(String base) => '${base}_$_scope';

  /// Memuat data kehamilan milik akun [scope]. Scope null mengosongkan data.
  Future<void> loadFor(String? scope) async {
    _scope = scope;
    _patient = null;
    _savedAt = null;
    if (scope != null) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(_kPatient));
      final at = prefs.getString(_key(_kSavedAt));
      if (raw != null && at != null) {
        try {
          _patient =
              PatientData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
          _savedAt = DateTime.tryParse(at);
        } catch (_) {
          _patient = null;
          _savedAt = null;
        }
      }
    }
    notifyListeners();
  }

  Future<void> save(PatientData data) async {
    final now = DateTime.now();
    _patient = data;
    _savedAt = now;
    notifyListeners();
    if (_scope == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(_kPatient), jsonEncode(data.toJson()));
    await prefs.setString(_key(_kSavedAt), now.toIso8601String());
  }
}

class HistoryProvider extends ChangeNotifier {
  HistoryProvider({HistoryRepository repository = const HistoryRepository()})
      : _repository = repository;

  final HistoryRepository _repository;
  String? _scope;
  List<ScreeningResult> _items = [];

  List<ScreeningResult> get items => List.unmodifiable(_items);
  int get total => _items.length;
  int get highCount => _items.where((e) => e.level == RiskLevel.high).length;
  ScreeningResult? get latest => _items.isEmpty ? null : _items.first;

  bool contains(String id) => _items.any((e) => e.id == id);

  /// Memuat riwayat milik akun [scope]. Scope null mengosongkan riwayat.
  Future<void> loadFor(String? scope) async {
    _scope = scope;
    _items = scope == null ? [] : await _repository.load(scope);
    notifyListeners();
  }

  Future<void> _persist() async {
    final scope = _scope;
    if (scope != null) {
      await _repository.save(scope, _items);
    }
  }

  Future<void> add(ScreeningResult result) async {
    if (contains(result.id)) return;
    _items = [result, ..._items];
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    _items = _items.where((e) => e.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _items = [];
    notifyListeners();
    await _persist();
  }
}

class ScreeningProvider extends ChangeNotifier {
  ScreeningProvider(
      {CertaintyFactorService service = const CertaintyFactorService()})
      : _service = service;

  final CertaintyFactorService _service;

  PatientData? _patient;
  final Map<String, double> _answers = {};
  int _index = 0;

  List<Symptom> get symptoms => KnowledgeBase.symptoms;
  int get total => symptoms.length;
  int get index => _index;
  Symptom get current => symptoms[_index];
  bool get isFirst => _index == 0;
  bool get isLast => _index == total - 1;
  double get progress => (_index + 1) / total;
  double? get currentAnswer => _answers[current.id];
  bool get hasAnswer => _answers.containsKey(current.id);

  void start(PatientData patient) {
    _patient = patient;
    _answers.clear();
    _index = 0;
    notifyListeners();
  }

  void answer(double value) {
    _answers[current.id] = value;
    notifyListeners();
  }

  void next() {
    if (_index < total - 1) {
      _index++;
      notifyListeners();
    }
  }

  void previous() {
    if (_index > 0) {
      _index--;
      notifyListeners();
    }
  }

  ScreeningResult finish() {
    final patient = _patient;
    if (patient == null) {
      throw StateError('Data ibu hamil belum diisi.');
    }
    return _service.run(patient: patient, answers: _answers);
  }

  void reset() {
    _patient = null;
    _answers.clear();
    _index = 0;
    notifyListeners();
  }
}
>>>>>>> 4700eb57301b64c09ade0d180cee905834cd562e
