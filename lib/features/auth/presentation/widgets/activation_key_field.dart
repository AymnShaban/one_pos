import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

enum ActivationCodeFieldState { normal, complete, error }

class ActivationCodeSegment {
  const ActivationCodeSegment({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;
  final List<TextInputFormatter>? inputFormatters;
}

class ActivationCodeField extends StatefulWidget {
  const ActivationCodeField({
    super.key,
    required this.segments,
    this.state = ActivationCodeFieldState.normal,
    this.errorSegments = const {},
  });

  static const double height = 58;

  final List<ActivationCodeSegment> segments;
  final ActivationCodeFieldState state;
  final Set<int> errorSegments;

  @override
  State<ActivationCodeField> createState() => _ActivationCodeFieldState();
}

class _ActivationCodeFieldState extends State<ActivationCodeField> {
  late List<FocusNode> _nodes;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(ActivationCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final n in _nodes) {
      n.removeListener(_onFocus);
    }
    _listen();
  }

  void _listen() {
    _nodes = [for (final s in widget.segments) s.focusNode];
    for (final n in _nodes) {
      n.addListener(_onFocus);
    }
  }

  void _onFocus() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.removeListener(_onFocus);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final complete = widget.state == ActivationCodeFieldState.complete;
    final hasError = widget.state == ActivationCodeFieldState.error;
    final children = List.generate(
      widget.segments.length,
      (i) => _segmentWidgets(i, complete, hasError),
    ).expand((w) => w).toList();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: ActivationCodeField.height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: complete ? AppColors.tintGreen : AppColors.authFieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: complete
              ? AppColors.successBorder
              : hasError
              ? AppColors.errorBorder
              : AppColors.authFieldBorder,
          width: 1.2,
        ),
      ),
      child: Row(children: children),
    );
  }

  bool _highlighted(int j, bool hasError) =>
      j >= 0 &&
      j < widget.segments.length &&
      (widget.segments[j].focusNode.hasFocus ||
          (hasError && widget.errorSegments.contains(j)));

  List<Widget> _segmentWidgets(int i, bool complete, bool hasError) {
    final segment = widget.segments[i];
    final segError = hasError && widget.errorSegments.contains(i);
    final focused = segment.focusNode.hasFocus;
    final hideDivider =
        !complete && (focused || segError || _highlighted(i - 1, hasError));
    return [
      if (i > 0)
        Container(
          width: 1,
          height: 30,
          color: hideDivider
              ? AppColors.transparent
              : complete
              ? AppColors.successBorder
              : AppColors.authFieldBorder,
        ),
      Expanded(
        child: _Segment(
          segment: segment,
          focused: focused && !segError && !complete,
          error: segError,
          complete: complete,
        ),
      ),
    ];
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.focused,
    required this.error,
    required this.complete,
  });

  final ActivationCodeSegment segment;
  final bool focused;
  final bool error;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final Color textColor = error
        ? AppColors.errorText
        : complete
        ? AppColors.successText
        : AppColors.textDark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: error
            ? AppColors.redBg.withValues(alpha: 0.55)
            : focused
            ? AppColors.whiteColor
            : AppColors.transparent,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: error
              ? AppColors.errorText
              : focused
              ? AppColors.mainAppColor
              : AppColors.transparent,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: TextFormField(
        controller: segment.controller,
        focusNode: segment.focusNode,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        textCapitalization: TextCapitalization.characters,
        maxLength: segment.inputFormatters == null ? 4 : null,
        inputFormatters: segment.inputFormatters,
        onChanged: segment.onChanged,
        validator: (value) {
          if (value == null || value.trim().length != 4) {
            return '';
          }
          return null;
        },
        cursorColor: AppColors.mainAppColor,
        style: AppTextTheme.body1Bold.copyWith(
          color: textColor,
          fontSize: 16.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
          height: 1.2,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText: segment.hint,
          hintStyle: AppTextTheme.body2.copyWith(
            color: AppColors.textMuted.withValues(alpha: 0.75),
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            height: 1.2,
          ),
          isCollapsed: true,
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          errorStyle: const TextStyle(height: 0, fontSize: 0),
        ),
      ),
    );
  }
}
