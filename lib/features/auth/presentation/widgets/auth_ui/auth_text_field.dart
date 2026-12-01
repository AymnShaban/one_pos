import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.validator,
    this.textInputAction,
    this.onEditingComplete,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;
  final TextInputType? keyboardType;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  final _focusNode = FocusNode();
  static const _radius = BorderRadius.all(Radius.circular(14));

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: _radius,
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final focused = _focusNode.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: AppTextTheme.body2.copyWith(
            color: AppColors.textDark,
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            borderRadius: _radius,
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: AppColors.mainAppColor.withValues(alpha: 0.16),
                      blurRadius: 0,
                      spreadRadius: 4,
                    ),
                  ]
                : const [],
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: widget.obscure,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            onEditingComplete: widget.onEditingComplete,
            validator: widget.validator,
            cursorColor: AppColors.mainAppColor,
            style: AppTextTheme.body2.copyWith(
              color: AppColors.textDark,
              fontSize: 14.sp,
              height: 1.3,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: AppTextTheme.body2.copyWith(
                color: AppColors.textMuted,
                fontSize: 14.sp,
                height: 1.3,
              ),
              prefixIcon: Icon(
                widget.icon,
                color: focused ? AppColors.mainAppColor : AppColors.textMuted,
                size: 20,
              ),
              suffixIcon: widget.suffix,
              filled: true,
              fillColor: focused
                  ? AppColors.whiteColor
                  : AppColors.authFieldFill,
              constraints: const BoxConstraints(minHeight: 54),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: _border(AppColors.authFieldBorder),
              enabledBorder: _border(AppColors.line),
              focusedBorder: _border(AppColors.mainAppColor, 2),
              errorBorder: _border(AppColors.errorText),
              focusedErrorBorder: _border(AppColors.errorText, 2),
              errorStyle: AppTextTheme.caption.copyWith(
                color: AppColors.errorText,
                fontSize: 12.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
