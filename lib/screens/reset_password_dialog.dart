import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/auth/auth_store.dart';
import '../data/auth/auth_user.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/pk_widgets.dart';

/// Dialog atur ulang kata sandi lokal (pengganti alur OTP pada prototipe).
class ResetPasswordDialog extends StatefulWidget {
  const ResetPasswordDialog({super.key, this.initialPhone = ''});

  final String initialPhone;

  @override
  State<ResetPasswordDialog> createState() => ResetPasswordDialogState();
}

class ResetPasswordDialogState extends State<ResetPasswordDialog> {
  late final TextEditingController _phone = TextEditingController(
    text: widget.initialPhone,
  );
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  bool _busy = false;
  bool _obscure = true;
  String? _phoneError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final String phoneKey = normalizePhone(_phone.text);
    String? phoneErr;
    String? passErr;
    String? confirmErr;

    if (_phone.text.trim().isEmpty) {
      phoneErr = 'Nomor HP wajib diisi.';
    } else if (!isValidPhone(phoneKey)) {
      phoneErr = 'Nomor HP harus 9–13 digit angka.';
    }
    if (_password.text.length < 8) {
      passErr = 'Kata sandi baru minimal 8 karakter.';
    }
    if (_confirm.text != _password.text) {
      confirmErr = 'Konfirmasi kata sandi tidak sama.';
    }

    setState(() {
      _phoneError = phoneErr;
      _passwordError = passErr;
      _confirmError = confirmErr;
    });
    if (phoneErr != null || passErr != null || confirmErr != null) return;

    setState(() => _busy = true);
    final AuthError? error = await AuthStore.instance.resetPassword(
      phone: _phone.text,
      newPassword: _password.text,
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
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: PkColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Atur ulang kata sandi',
        style: TextStyle(
          fontFamily: PkTheme.fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: PkColors.ink,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Masukkan nomor HP terdaftar dan kata sandi baru. Kata sandi '
              'lama akan langsung diganti.',
              style: TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 13.5,
                height: 1.45,
                color: PkColors.inkSoft,
              ),
            ),
            const SizedBox(height: 14),
            PkField(
              controller: _phone,
              icon: Icons.smartphone_rounded,
              iconColor: PkColors.teal,
              prefixText: '+62',
              hintText: '812-3456-7890',
              keyboardType: TextInputType.phone,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(13),
              ],
              errorText: _phoneError,
              semanticLabel: 'Nomor HP terdaftar',
            ),
            const SizedBox(height: 12),
            PkField(
              controller: _password,
              icon: Icons.lock_outline_rounded,
              hintText: 'Kata sandi baru (min. 8)',
              obscureText: _obscure,
              suffixIcon: _obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              suffixSemanticLabel: _obscure
                  ? 'Tampilkan kata sandi'
                  : 'Sembunyikan kata sandi',
              onSuffixTap: () => setState(() => _obscure = !_obscure),
              errorText: _passwordError,
              semanticLabel: 'Kata sandi baru',
            ),
            const SizedBox(height: 12),
            PkField(
              controller: _confirm,
              icon: Icons.lock_reset_rounded,
              hintText: 'Ulangi kata sandi baru',
              obscureText: _obscure,
              errorText: _confirmError,
              semanticLabel: 'Ulangi kata sandi baru',
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: const Text(
            'Batal',
            style: TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontWeight: FontWeight.w700,
              color: PkColors.inkSoft,
            ),
          ),
        ),
        TextButton(
          onPressed: _busy ? null : _save,
          child: Text(
            _busy ? 'Menyimpan…' : 'Simpan',
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontWeight: FontWeight.w700,
              color: PkColors.teal,
            ),
          ),
        ),
      ],
    );
  }
}
