import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../data/auth/auth_store.dart';
import '../data/auth/auth_user.dart';
import '../models/app_role.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/pk_widgets.dart';

/// 03b — Daftar akun baru (tambahan, mengikuti bahasa desain layar Masuk).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.role = AppRole.pelanggan});

  final AppRole role;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _org = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _agree = false;
  bool _busy = false;

  String? _nameError;
  String? _phoneError;
  String? _orgError;
  String? _passwordError;
  String? _confirmError;
  String? _agreeError;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _org.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final String name = _name.text.trim();
    final String phone = _phone.text.trim();
    final String org = _org.text.trim();
    final String pass = _password.text;
    final String confirm = _confirm.text;

    String? nameErr;
    String? phoneErr;
    String? orgErr;
    String? passErr;
    String? confirmErr;
    String? agreeErr;

    if (name.isEmpty) {
      nameErr = 'Nama lengkap wajib diisi.';
    } else if (name.length < 3) {
      nameErr = 'Nama lengkap minimal 3 karakter.';
    }
    if (phone.isEmpty) {
      phoneErr = 'Nomor handphone wajib diisi.';
    } else if (!isValidPhone(normalizePhone(phone))) {
      phoneErr = 'Nomor handphone harus 9–13 digit angka.';
    }
    if (widget.role.needsOrganization && org.isEmpty) {
      orgErr = 'Nama organisasi wajib diisi untuk akun mitra.';
    }
    if (pass.isEmpty) {
      passErr = 'Kata sandi wajib diisi.';
    } else if (pass.length < 8) {
      passErr = 'Kata sandi minimal 8 karakter.';
    }
    if (confirm.isEmpty) {
      confirmErr = 'Konfirmasi kata sandi wajib diisi.';
    } else if (confirm != pass) {
      confirmErr = 'Konfirmasi kata sandi tidak sama.';
    }
    if (!_agree) {
      agreeErr = 'Anda harus menyetujui syarat & ketentuan.';
    }

    setState(() {
      _nameError = nameErr;
      _phoneError = phoneErr;
      _orgError = orgErr;
      _passwordError = passErr;
      _confirmError = confirmErr;
      _agreeError = agreeErr;
    });
    if (nameErr != null ||
        phoneErr != null ||
        orgErr != null ||
        passErr != null ||
        confirmErr != null ||
        agreeErr != null) {
      return;
    }

    setState(() => _busy = true);
    final AuthError? error = await AuthStore.instance.register(
      name: name,
      phone: phone,
      password: pass,
      role: widget.role,
      orgName: org,
    );
    if (!mounted) return;
    setState(() => _busy = false);

    if (error != null) {
      setState(() {
        switch (error.field) {
          case AuthField.name:
            _nameError = error.message;
          case AuthField.phone:
            _phoneError = error.message;
          case AuthField.org:
            _orgError = error.message;
          case AuthField.password:
            _passwordError = error.message;
          case AuthField.general:
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(error.message)));
        }
      });
      return;
    }

    // Akun tersimpan & otomatis masuk — guard router membawa ke beranda peran.
    final String firstName = name.split(' ').first;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Akun berhasil dibuat. Selamat datang, $firstName!'),
        ),
      );
    context.go(AuthStore.instance.homePath);
  }

  void _openTerms() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Syarat & Ketentuan serta Kebijakan Privasi PijatKita.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PkColors.bg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PkTopBar(
                title: 'Daftar Akun',
                trailing: PkRoundIconButton(
                  icon: Icons.headset_mic_rounded,
                  iconColor: PkColors.teal,
                  semanticLabel: 'Bantuan pendaftaran',
                  onPressed: () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Bantuan pendaftaran: 0812-0000-0000.'),
                        ),
                      );
                  },
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: <Widget>[
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PkChip(
                        label: 'PENDAFTARAN AMAN',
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
                child: const Text('Buat Akun Baru', style: PkTheme.h1),
              ),
              const SizedBox(height: 8),
              Text(
                'Lengkapi data diri Anda untuk mendaftar sebagai '
                '${widget.role.fieldNoun} PijatKita.',
                style: PkTheme.lead,
              ),
              const SizedBox(height: 22),

              // ---- Nama lengkap ----
              const Text('Nama Lengkap', style: PkTheme.fieldLabel),
              const SizedBox(height: 8),
              PkField(
                controller: _name,
                icon: Icons.person_outline_rounded,
                iconColor: PkColors.muted,
                hintText: 'Sesuai KTP atau identitas resmi',
                textCapitalization: TextCapitalization.words,
                autofillHints: const <String>[AutofillHints.name],
                errorText: _nameError,
                semanticLabel: 'Nama lengkap',
              ),
              const SizedBox(height: 16),

              // ---- Nomor handphone ----
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text('Nomor Handphone', style: PkTheme.fieldLabel),
                  const Text(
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
                autofillHints: const <String>[AutofillHints.telephoneNumber],
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(13),
                ],
                errorText: _phoneError,
                semanticLabel: 'Nomor handphone, awalan +62',
              ),
              const SizedBox(height: 16),

              // ---- Organisasi (khusus mitra) ----
              if (widget.role.needsOrganization) ...<Widget>[
                const Text(
                  'Nama Organisasi / Komunitas',
                  style: PkTheme.fieldLabel,
                ),
                const SizedBox(height: 8),
                PkField(
                  controller: _org,
                  icon: Icons.apartment_rounded,
                  iconColor: PkColors.indigo,
                  hintText: 'Contoh: Yayasan Mitra Netra',
                  textCapitalization: TextCapitalization.words,
                  errorText: _orgError,
                  semanticLabel: 'Nama organisasi atau komunitas',
                ),
                const SizedBox(height: 16),
              ],

              // ---- Kata sandi ----
              const Text('Kata Sandi', style: PkTheme.fieldLabel),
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
                onSuffixTap: () => setState(() => _obscure = !_obscure),
                autofillHints: const <String>[AutofillHints.newPassword],
                errorText: _passwordError,
                semanticLabel: 'Kata sandi',
              ),
              const SizedBox(height: 16),

              // ---- Konfirmasi kata sandi ----
              const Text('Konfirmasi Kata Sandi', style: PkTheme.fieldLabel),
              const SizedBox(height: 8),
              PkField(
                controller: _confirm,
                icon: Icons.lock_reset_rounded,
                hintText: 'Ulangi kata sandi',
                obscureText: _obscureConfirm,
                suffixIcon: _obscureConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                suffixSemanticLabel: _obscureConfirm
                    ? 'Tampilkan konfirmasi kata sandi'
                    : 'Sembunyikan konfirmasi kata sandi',
                onSuffixTap: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                errorText: _confirmError,
                semanticLabel: 'Konfirmasi kata sandi',
              ),
              const SizedBox(height: 12),

              const PkInfoPanel(
                icon: Icons.volume_up_rounded,
                text:
                    'Kode verifikasi OTP Suara dikirim via '
                    'WhatsApp & Panggilan Suara setelah mendaftar.',
                highlights: <String>['OTP Suara'],
              ),
              const SizedBox(height: 12),

              // ---- Persetujuan ----
              Semantics(
                checked: _agree,
                label:
                    'Saya setuju dengan Syarat & Ketentuan serta '
                    'Kebijakan Privasi PijatKita',
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _agree,
                        onChanged: (bool? v) => setState(() {
                          _agree = v ?? false;
                          if (_agree) _agreeError = null;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _agree = !_agree),
                        child: Text.rich(
                          TextSpan(
                            style: const TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 13,
                              height: 1.45,
                              color: PkColors.inkSoft,
                            ),
                            children: <InlineSpan>[
                              const TextSpan(text: 'Saya setuju dengan '),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.baseline,
                                baseline: TextBaseline.alphabetic,
                                child: GestureDetector(
                                  onTap: _openTerms,
                                  child: const Text(
                                    'Syarat & Ketentuan',
                                    style: TextStyle(
                                      fontFamily: PkTheme.fontFamily,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: PkColors.teal,
                                    ),
                                  ),
                                ),
                              ),
                              const TextSpan(text: ' dan '),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.baseline,
                                baseline: TextBaseline.alphabetic,
                                child: GestureDetector(
                                  onTap: _openTerms,
                                  child: const Text(
                                    'Kebijakan Privasi',
                                    style: TextStyle(
                                      fontFamily: PkTheme.fontFamily,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: PkColors.teal,
                                    ),
                                  ),
                                ),
                              ),
                              const TextSpan(text: ' PijatKita.'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_agreeError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    _agreeError!,
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PkColors.danger,
                    ),
                  ),
                ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _RegisterBottomBar(
        busy: _busy,
        onSubmit: _busy ? null : _submit,
        onLogin: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

/// Bar bawah tethered: CTA & tautan masuk selalu terlihat.
class _RegisterBottomBar extends StatelessWidget {
  const _RegisterBottomBar({
    required this.busy,
    required this.onSubmit,
    required this.onLogin,
  });

  final bool busy;
  final VoidCallback? onSubmit;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: PkColors.bg,
        border: Border(top: BorderSide(color: PkColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PkPrimaryButton(
                label: 'Daftar Sekarang',
                icon: Icons.arrow_forward_rounded,
                background: PkColors.teal,
                busy: busy,
                onPressed: onSubmit,
              ),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w400,
                    color: PkColors.inkSoft,
                  ),
                  children: <InlineSpan>[
                    const TextSpan(text: 'Sudah punya akun? '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: Semantics(
                        button: true,
                        label: 'Masuk ke akun',
                        child: GestureDetector(
                          onTap: onLogin,
                          child: const Text(
                            'Masuk',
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
            ],
          ),
        ),
      ),
    );
  }
}
