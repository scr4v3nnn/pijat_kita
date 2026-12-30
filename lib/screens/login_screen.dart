import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../data/auth/auth_store.dart';
import '../data/auth/auth_user.dart';
import '../models/app_role.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/pk_widgets.dart';
import 'reset_password_dialog.dart';

/// 03 — Masuk akun (validasi ke database akun, sesi tersimpan).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.role = AppRole.pelanggan});

  final AppRole role;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _obscure = true;
  bool _busy = false;
  String? _phoneError;
  String? _passwordError;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  String get _digits => _phone.text.trim();

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final String phone = _digits;
    String? phoneErr;
    String? passErr;

    if (phone.isEmpty) {
      phoneErr = 'Nomor handphone wajib diisi.';
    } else if (!isValidPhone(normalizePhone(phone))) {
      phoneErr = 'Nomor handphone harus 9–13 digit angka.';
    }
    if (_password.text.isEmpty) {
      passErr = 'Kata sandi wajib diisi.';
    } else if (_password.text.length < 8) {
      passErr = 'Kata sandi minimal 8 karakter.';
    }

    setState(() {
      _phoneError = phoneErr;
      _passwordError = passErr;
    });
    if (phoneErr != null || passErr != null) return;

    setState(() => _busy = true);
    final AuthError? error = await AuthStore.instance.login(
      phone: phone,
      password: _password.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);

    if (error != null) {
      setState(() {
        if (error.field == AuthField.phone) {
          _phoneError = error.message;
        } else if (error.field == AuthField.password) {
          _passwordError = error.message;
        }
      });
      if (error.field == AuthField.general) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
      return;
    }

    // Route guard juga mengarahkan otomatis; ini memastikan perpindahannya.
    context.go(homePathForRole(AuthStore.instance.role));
  }

  void _openRegister() {
    context.push<bool>('/daftar?role=${widget.role.id}');
  }

  Future<void> _forgotPassword() async {
    final bool? changed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => ResetPasswordDialog(initialPhone: _digits),
    );
    if (!mounted || changed != true) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Kata sandi berhasil diperbarui. Silakan masuk.'),
        ),
      );
  }

  void _biometric() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Masuk biometrik belum tersedia di perangkat ini.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PkColors.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        PkTopBar(
                          title: 'Masuk Akun',
                          trailing: PkRoundIconButton(
                            icon: Icons.headset_mic_rounded,
                            iconColor: PkColors.teal,
                            semanticLabel: 'Bantuan masuk akun',
                            onPressed: () {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Bantuan: hubungi 0812-0000-0000 '
                                      '(24 jam).',
                                    ),
                                  ),
                                );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),

                        // ---- Badge keamanan + peran aktif ----
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: PkChip(
                                  label: 'AKSES TERPERCAYA',
                                  icon: Icons.shield_outlined,
                                  background: PkColors.mintSoft,
                                  foreground: PkColors.teal,
                                  iconColor: PkColors.teal,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            PkRolePill(
                              role: widget.role,
                              onChange: () => context.go('/peran'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        Semantics(
                          header: true,
                          child: const Text(
                            'Selamat Datang Kembali',
                            style: PkTheme.h1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Masukkan nomor HP aktif dan kata sandi Anda untuk '
                          'melanjutkan sesi terapi.',
                          style: PkTheme.lead,
                        ),
                        const SizedBox(height: 22),

                        // ---- Nomor handphone ----
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text('Nomor Handphone', style: PkTheme.fieldLabel),
                            Text(
                              'Wajib',
                              style: TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: PkColors.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        PkField(
                          controller: _phone,
                          icon: Icons.smartphone_rounded,
                          iconColor: PkColors.teal,
                          prefixText: '+62',
                          hintText: '812-3456-7890',
                          keyboardType: TextInputType.phone,
                          autofillHints: const <String>[
                            AutofillHints.telephoneNumber,
                          ],
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(13),
                          ],
                          errorText: _phoneError,
                          textInputAction: TextInputAction.next,
                          semanticLabel: 'Nomor handphone, awalan +62',
                        ),
                        const SizedBox(height: 16),

                        // ---- Kata sandi ----
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            const Text('Kata Sandi', style: PkTheme.fieldLabel),
                            Semantics(
                              button: true,
                              label: 'Lupa kata sandi',
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: _forgotPassword,
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    'Lupa kata sandi?',
                                    style: TextStyle(
                                      fontFamily: PkTheme.fontFamily,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: PkColors.teal,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        PkField(
                          controller: _password,
                          icon: Icons.lock_outline_rounded,
                          hintText: 'Minimal 8 karakter',
                          obscureText: _obscure,
                          suffixIcon: _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          suffixSemanticLabel: _obscure
                              ? 'Tampilkan kata sandi'
                              : 'Sembunyikan kata sandi',
                          onSuffixTap: () =>
                              setState(() => _obscure = !_obscure),
                          errorText: _passwordError,
                          textInputAction: TextInputAction.done,
                          autofillHints: const <String>[AutofillHints.password],
                          onFieldSubmitted: (_) => _submit(),
                          semanticLabel: 'Kata sandi',
                        ),
                        const SizedBox(height: 14),

                        const PkInfoPanel(
                          icon: Icons.volume_up_rounded,
                          text:
                              'Dukungan OTP Suara via WhatsApp & Panggilan '
                              'Suara aktif otomatis.',
                          highlights: <String>['OTP Suara'],
                        ),

                        const Spacer(),

                        const SizedBox(height: 20),
                        PkPrimaryButton(
                          label: 'Masuk',
                          icon: Icons.login_rounded,
                          background: PkColors.teal,
                          busy: _busy,
                          onPressed: _busy ? null : _submit,
                        ),
                        const SizedBox(height: 12),
                        PkSoftButton(
                          label: 'Masuk Cepat dengan Biometrik',
                          icon: Icons.fingerprint_rounded,
                          onPressed: _biometric,
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w400,
                                color: PkColors.inkSoft,
                              ),
                              children: <InlineSpan>[
                                const TextSpan(text: 'Belum punya akun? '),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.baseline,
                                  baseline: TextBaseline.alphabetic,
                                  child: Semantics(
                                    button: true,
                                    label: 'Daftar sekarang',
                                    child: GestureDetector(
                                      onTap: _openRegister,
                                      child: const Text(
                                        'Daftar Sekarang',
                                        style: TextStyle(
                                          fontFamily: PkTheme.fontFamily,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: PkColors.teal,
                                        ),
                                      ),
                                    ),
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
            );
          },
        ),
      ),
    );
  }
}
