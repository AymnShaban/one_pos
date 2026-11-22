import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';

import 'package:one_pos/feature/barren/presentation/widgets/barcode_scanner_view.dart';

import '../../../../../core/helper/helper.dart';
import '../../../../../core/widgets/custom_snack_bar.dart';
import '../../bloc/activation_bloc/activation_bloc.dart';
import '../../bloc/activation_bloc/activation_event.dart';
import '../../helper/activation_code_parser.dart';
import '../../models/activation_model.dart';
import '../widgets/activation_help_section.dart';
import '../widgets/activation_method_card.dart';
import '../widgets/nfc_activation_sheet.dart';
import 'login_screen.dart';

class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Get device info on startup
    context.read<ActivationBloc>().initDevice(context);
  }

  // ===========================================================================
  // Alternative activation methods (Barcode / NFC)
  //
  // Both feed the SAME manual field + existing activation flow: a scanned/NFC
  // payload is normalized into the canonical code and placed in the key fields
  // for the user to review, then submitted via the existing Confirm button.
  // Scanned content is untrusted — it never bypasses backend validation.
  // ===========================================================================

  Future<void> _scanBarcode() async {
    await BarcodeScannerView.openWithPermission(
      context,
      onBarcodeScanned: _applyScannedCode,
    );
  }

  Future<void> _activateWithNfc() async {
    final code = await NfcActivationSheet.show(context);
    if (!mounted || code == null) return;
    _applyCode(code);
  }

  /// Handles a raw (untrusted) payload from the barcode scanner.
  void _applyScannedCode(String raw) {
    final code = parseActivationCode(raw);
    if (code == null) {
      if (mounted) {
        showCustomSnackBar(context, 'auth.invalid_activation_code'.tr(), type: AppSnackBarType.error);
      }
      return;
    }
    _applyCode(code);
  }

  /// Populates the existing manual key fields with an already-normalized code
  /// and asks the user to review before confirming.
  void _applyCode(String code) {
    context.read<ActivationBloc>().pasteFullCode(code);
    setState(() {});
    showCustomSnackBar(context, 'auth.code_captured'.tr(), type: AppSnackBarType.success);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ActivationBloc>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: BlocListener<ActivationBloc, BaseState<ActivationModel>>(
        listener: (context, state) {
          if (state.status == Status.success) {
            // Config retrieved — go to login
            Navigator.pushReplacement(context, LoginScreen.route());
          }
          if (state.status == Status.failure) {
            showCustomSnackBar(
              context,
              state.errorMessage?.tr() ?? 'common.error'.tr(), type: AppSnackBarType.error);
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 48.h),

                // Logo
                Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    color: AppColors.mainAppColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mainAppColor.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.apps_rounded,
                    color: AppColors.white,
                    size: 40.sp,
                  ),
                ),
                SizedBox(height: 16.h),

                Text(
                  'The One POS',
                  style: AppTextTheme.titleSmallBold
                      .copyWith(color: AppColors.black),
                ),
                Text(
                  'home.pos_subtitle'.tr(),
                  style: AppTextTheme.body2.copyWith(color: AppColors.grey),
                ),
                SizedBox(height: 40.h),

                // Title
                Text(
                  'auth.enter_activation_code'.tr(),
                  style: AppTextTheme.heading2.copyWith(color: AppColors.black),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'auth.activation_hint'.tr(),
                  style: AppTextTheme.body2.copyWith(color: AppColors.grey),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 28.h),

                // 4 key fields (manual activation — unchanged logic)
                Form(
                  key: _formKey,
                  child: Row(
                    children: [
                      _KeyField(
                        controller: bloc.key1Controller,
                        focusNode: bloc.focusNode1,
                        hint: 'KEY 1',
                        inputFormatters: [_ActivationPasteFormatter()],
                        onChanged: (v) {
                          if (v.contains('-')) {
                            bloc.pasteFullCode(v);
                          } else {
                            bloc.moveToNextField(
                                v, bloc.focusNode1, bloc.focusNode2);
                          }
                        },
                      ),
                      _Divider(),
                      _KeyField(
                        controller: bloc.key2Controller,
                        focusNode: bloc.focusNode2,
                        hint: 'KEY 2',
                        onChanged: (v) => bloc.moveToNextField(
                            v, bloc.focusNode2, bloc.focusNode3),
                      ),
                      _Divider(),
                      _KeyField(
                        controller: bloc.key3Controller,
                        focusNode: bloc.focusNode3,
                        hint: 'KEY 3',
                        onChanged: (v) => bloc.moveToNextField(
                            v, bloc.focusNode3, bloc.focusNode4),
                      ),
                      _Divider(),
                      _KeyField(
                        controller: bloc.key4Controller,
                        focusNode: bloc.focusNode4,
                        hint: 'KEY 4',
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 28.h),

                // Confirm button (manual activation — unchanged logic)
                BlocBuilder<ActivationBloc, BaseState<ActivationModel>>(
                  builder: (context, state) {
                    if (state.status == Status.loading) {
                      return CircularProgressIndicator(
                        color: AppColors.mainAppColor,
                      );
                    }
                    return SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: ElevatedButton(
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) {
                            showCustomSnackBar(
                              context,
                              'auth.enter_activation_code'.tr(), type: AppSnackBarType.warning);
                            return;
                          }

                          context.read<ActivationBloc>().add(
                                CheckActivationCode(
                                  key1: bloc.key1Controller.text.trim(),
                                  key2: bloc.key2Controller.text.trim(),
                                  key3: bloc.key3Controller.text.trim(),
                                  key4: bloc.key4Controller.text.trim(),
                                ),
                              );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mainAppColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'common.confirm'.tr(),
                          style: AppTextTheme.body2Bold
                              .copyWith(color: AppColors.white),
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(height: 28.h),

                // "Or activate using" divider
                _OrDivider(label: 'auth.or_activate_using'.tr()),
                SizedBox(height: 20.h),

                // Alternative methods: Barcode + NFC.
                // IntrinsicHeight bounds the Row's cross axis (height) so the
                // equal-height cards can use CrossAxisAlignment.stretch without
                // receiving the unbounded height that SingleChildScrollView ->
                // Column would otherwise pass down.
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ActivationMethodCard(
                        icon: Icons.qr_code_scanner_rounded,
                        titleKey: 'auth.scan_barcode',
                        subtitleKey: 'auth.scan_barcode_subtitle',
                        accent: AppColors.mainAppColor,
                        onTap: _scanBarcode,
                      ),
                      SizedBox(width: 14.w),
                      ActivationMethodCard(
                        icon: Icons.contactless_rounded,
                        titleKey: 'auth.nfc_activation',
                        subtitleKey: 'auth.nfc_activation_subtitle',
                        accent: AppColors.blue,
                        onTap: _activateWithNfc,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24.h),

                // Help & Support (reachable before activation)
                const ActivationHelpSection(),

                SizedBox(height: 16.h),

                // Cancel / exit
                TextButton(
                  onPressed: () => _showExitDialog(context),
                  child: Text(
                    'common.cancel'.tr(),
                    style: AppTextTheme.body2.copyWith(color: AppColors.grey),
                  ),
                ),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.whiteColor,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          'auth.exit_confirmation'.tr(),
          style: AppTextTheme.body2Bold.copyWith(color: AppColors.black),
          textAlign: TextAlign.center,
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.grey),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r)),
                  ),
                  child: Text('common.cancel'.tr(),
                      style: AppTextTheme.caption
                          .copyWith(color: AppColors.grey)),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => SystemNavigator.pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.red,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r)),
                    elevation: 0,
                  ),
                  child: Text('common.confirm'.tr(),
                      style: AppTextTheme.caption
                          .copyWith(color: AppColors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeyField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;
  final List<TextInputFormatter>? inputFormatters;

  const _KeyField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        maxLength: inputFormatters == null ? 4 : null,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.trim().length != 4) {
            return '';
          }
          return null;
        },
        style: AppTextTheme.body2Bold.copyWith(color: AppColors.black),
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle: AppTextTheme.caption.copyWith(color: AppColors.grey),
          filled: true,
          fillColor: AppColors.whiteColor,
          isDense: true,
          contentPadding:
              EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: AppColors.mainAppColor, width: 2),
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Text(
        '-',
        style: AppTextTheme.heading2.copyWith(color: AppColors.grey),
      ),
    );
  }
}

/// Labelled "Or activate using" divider between manual and alternative methods.
class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  Widget _line() => Expanded(
        child: Divider(
          color: AppColors.grey.withValues(alpha: 0.3),
          thickness: 1,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _line(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            label,
            style: AppTextTheme.caption.copyWith(color: AppColors.grey),
          ),
        ),
        _line(),
      ],
    );
  }
}

// Lets a full dashed activation code (e.g. "7283-9D98-F38D-43SA")
// pass through onChanged so the bloc can distribute it across all 4 fields,
// while still capping plain typing at 4 characters.
class _ActivationPasteFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final t = newValue.text;
    if (t.contains('-')) return newValue;
    if (t.length > 4) {
      return TextEditingValue(
        text: t.substring(0, 4),
        selection: const TextSelection.collapsed(offset: 4),
      );
    }
    return newValue;
  }
}
