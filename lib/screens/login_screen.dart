<<<<<<< HEAD
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _register = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Memuat riwayat dan data kehamilan milik akun yang baru masuk.
  Future<void> _loadUserData() async {
    final scope = context.read<AuthProvider>().scopeId;
    final history = context.read<HistoryProvider>();
    final patient = context.read<PatientProvider>();
    context.read<ScreeningProvider>().reset();
    await history.loadFor(scope);
    await patient.loadFor(scope);
  }

  void _openShell() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final auth = context.read<AuthProvider>();
    final error = _register
        ? await auth.register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
          )
        : await auth.login(email: _email.text, password: _password.text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }
    await _loadUserData();
    if (!mounted) return;
    _openShell();
  }

  Future<void> _guest() async {
    await context.read<AuthProvider>().continueAsGuest();
    if (!mounted) return;
    await _loadUserData();
    if (!mounted) return;
    _openShell();
  }

  String? _validateEmail(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return 'Kata sandi wajib diisi';
    if (t.length < 8) return 'Kata sandi minimal 8 karakter';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(minHeight: MediaQuery.of(context).size.height),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  24,
                  MediaQuery.of(context).padding.top + 28,
                  24,
                  32,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(40)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.monitor_heart_outlined,
                          size: 36, color: AppColors.primary),
                    ),
                    const SizedBox(height: 10),
                    Text('SiBunda',
                        style: AppText.h1(color: AppColors.onPrimary)),
                    const SizedBox(height: 4),
                    Text(
                      'Skrining dini risiko kehamilan',
                      style: AppText.body(color: AppColors.onPrimary),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_register ? 'Daftar' : 'Masuk', style: AppText.h1()),
                      const SizedBox(height: 4),
                      Text(
                        _register
                            ? 'Buat akun untuk menyimpan riwayat skrining Bunda.'
                            : 'Masuk untuk menyimpan riwayat skrining Bunda.',
                        style: AppText.body(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 20),
                      if (_register) ...[
                        AppTextField(
                          key: const ValueKey('name-field'),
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
                      ],
                      AppTextField(
                        key: const ValueKey('email-field'),
                        label: 'Email',
                        hint: 'nama@email.com',
                        icon: Icons.mail_outline,
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        key: const ValueKey('password-field'),
                        label: 'Kata Sandi',
                        hint: 'Masukkan kata sandi',
                        icon: Icons.lock_outline,
                        controller: _password,
                        obscure: true,
                        textInputAction: _register
                            ? TextInputAction.next
                            : TextInputAction.done,
                        validator: _validatePassword,
                      ),
                      if (_register) ...[
                        const SizedBox(height: 16),
                        AppTextField(
                          key: const ValueKey('confirm-field'),
                          label: 'Konfirmasi Kata Sandi',
                          hint: 'Ulangi kata sandi',
                          icon: Icons.lock_outline,
                          controller: _confirm,
                          obscure: true,
                          textInputAction: TextInputAction.done,
                          validator: (v) {
                            if ((v ?? '').isEmpty) {
                              return 'Ulangi kata sandi Bunda';
                            }
                            if (v != _password.text) {
                              return 'Kata sandi tidak sama';
                            }
                            return null;
                          },
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: AppText.caption(color: AppColors.riskHigh)),
                      ],
                      const SizedBox(height: 20),
                      AppButton(
                        label: _register ? 'Daftar' : 'Masuk',
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Lanjut sebagai Tamu',
                        secondary: true,
                        onPressed: _loading ? null : _guest,
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _register
                                  ? 'Sudah punya akun? '
                                  : 'Belum punya akun? ',
                              style: AppText.body(color: AppColors.textMuted),
                            ),
                            GestureDetector(
                              onTap: () => setState(() {
                                _register = !_register;
                                _error = null;
                                _confirm.clear();
                              }),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  _register ? 'Masuk' : 'Daftar',
                                  style: AppText.bodyMedium(
                                          color: AppColors.primaryDark)
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.shield_outlined,
                              size: 14, color: AppColors.secondary),
                          const SizedBox(width: 6),
                          Text(
                            'Data Bunda tersimpan aman di perangkat',
                            style: AppText.caption(),
                          ),
                        ],
                      ),
                    ],
                  ),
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

import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _register = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Memuat riwayat dan data kehamilan milik akun yang baru masuk.
  Future<void> _loadUserData() async {
    final scope = context.read<AuthProvider>().scopeId;
    final history = context.read<HistoryProvider>();
    final patient = context.read<PatientProvider>();
    context.read<ScreeningProvider>().reset();
    await history.loadFor(scope);
    await patient.loadFor(scope);
  }

  void _openShell() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final auth = context.read<AuthProvider>();
    final error = _register
        ? await auth.register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
          )
        : await auth.login(email: _email.text, password: _password.text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }
    await _loadUserData();
    if (!mounted) return;
    _openShell();
  }

  Future<void> _guest() async {
    await context.read<AuthProvider>().continueAsGuest();
    if (!mounted) return;
    await _loadUserData();
    if (!mounted) return;
    _openShell();
  }

  String? _validateEmail(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return 'Kata sandi wajib diisi';
    if (t.length < 8) return 'Kata sandi minimal 8 karakter';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(minHeight: MediaQuery.of(context).size.height),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  24,
                  MediaQuery.of(context).padding.top + 28,
                  24,
                  32,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(40)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.monitor_heart_outlined,
                          size: 36, color: AppColors.primary),
                    ),
                    const SizedBox(height: 10),
                    Text('SiBunda',
                        style: AppText.h1(color: AppColors.onPrimary)),
                    const SizedBox(height: 4),
                    Text(
                      'Skrining dini risiko kehamilan',
                      style: AppText.body(color: AppColors.onPrimary),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_register ? 'Daftar' : 'Masuk', style: AppText.h1()),
                      const SizedBox(height: 4),
                      Text(
                        _register
                            ? 'Buat akun untuk menyimpan riwayat skrining Bunda.'
                            : 'Masuk untuk menyimpan riwayat skrining Bunda.',
                        style: AppText.body(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 20),
                      if (_register) ...[
                        AppTextField(
                          key: const ValueKey('name-field'),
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
                      ],
                      AppTextField(
                        key: const ValueKey('email-field'),
                        label: 'Email',
                        hint: 'nama@email.com',
                        icon: Icons.mail_outline,
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        key: const ValueKey('password-field'),
                        label: 'Kata Sandi',
                        hint: 'Masukkan kata sandi',
                        icon: Icons.lock_outline,
                        controller: _password,
                        obscure: true,
                        textInputAction: _register
                            ? TextInputAction.next
                            : TextInputAction.done,
                        validator: _validatePassword,
                      ),
                      if (_register) ...[
                        const SizedBox(height: 16),
                        AppTextField(
                          key: const ValueKey('confirm-field'),
                          label: 'Konfirmasi Kata Sandi',
                          hint: 'Ulangi kata sandi',
                          icon: Icons.lock_outline,
                          controller: _confirm,
                          obscure: true,
                          textInputAction: TextInputAction.done,
                          validator: (v) {
                            if ((v ?? '').isEmpty) {
                              return 'Ulangi kata sandi Bunda';
                            }
                            if (v != _password.text) {
                              return 'Kata sandi tidak sama';
                            }
                            return null;
                          },
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: AppText.caption(color: AppColors.riskHigh)),
                      ],
                      const SizedBox(height: 20),
                      AppButton(
                        label: _register ? 'Daftar' : 'Masuk',
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Lanjut sebagai Tamu',
                        secondary: true,
                        onPressed: _loading ? null : _guest,
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _register
                                  ? 'Sudah punya akun? '
                                  : 'Belum punya akun? ',
                              style: AppText.body(color: AppColors.textMuted),
                            ),
                            GestureDetector(
                              onTap: () => setState(() {
                                _register = !_register;
                                _error = null;
                                _confirm.clear();
                              }),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  _register ? 'Masuk' : 'Daftar',
                                  style: AppText.bodyMedium(
                                          color: AppColors.primaryDark)
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.shield_outlined,
                              size: 14, color: AppColors.secondary),
                          const SizedBox(width: 6),
                          Text(
                            'Data Bunda tersimpan aman di perangkat',
                            style: AppText.caption(),
                          ),
                        ],
                      ),
                    ],
                  ),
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
