import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../auth_ui/auth_text_field.dart';

class LoginPasswordField extends StatefulWidget {
  const LoginPasswordField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<LoginPasswordField> createState() => _LoginPasswordFieldState();
}

class _LoginPasswordFieldState extends State<LoginPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: 'auth.password'.tr(),
      controller: widget.controller,
      hint: '••••••••',
      icon: Icons.lock_outline_rounded,
      textInputAction: TextInputAction.done,
      obscure: _obscure,
      suffix: IconButton(
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: AppColors.textSubtle,
          size: 20,
        ),
      ),
    );
  }
}
