import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';

import 'package:one_pos/features/stock_taking/presentation/widgets/barcode_scanner_view.dart';

import 'package:one_pos/core/logging/safe_log.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/widgets/custom_snack_bar.dart';
import 'package:one_pos/core/widgets/feedback/app_dialog.dart';
import '../manager/activation_bloc/activation_bloc.dart';
import '../manager/activation_code_parser.dart';
import '../../data/models/activation_model.dart';
import '../widgets/activation/activation_code_card.dart';
import '../widgets/activation/activation_methods_row.dart';
import '../widgets/activation/auth_or_divider.dart';
import '../widgets/activation_help_section.dart';
import '../widgets/activation_instructions_card.dart';
import '../widgets/auth_ui/auth_ui.dart';
import '../widgets/nfc_activation_sheet.dart';
import 'login_screen.dart';

class ActivationScreen extends StatelessWidget {
  const ActivationScreen({super.key});

  static Future<void> _scanBarcode(BuildContext context) async {
    await BarcodeScannerView.openWithPermission(
      context,
      onBarcodeScanned: (raw) => _applyScannedCode(context, raw),
    );
  }

  static Future<void> _activateWithNfc(BuildContext context) async {
    final code = await NfcActivationSheet.show(context);
    if (!context.mounted || code == null) return;
    _applyCode(context, code);
  }

  static void _applyScannedCode(BuildContext context, String raw) {
    if (!context.mounted) return;
    final code = parseActivationCode(raw);
    if (code == null) {
      _showMessage(
        context,
        'auth.invalid_activation_code',
        AppSnackBarType.error,
      );
      return;
    }
    _applyCode(context, code);
  }

  static void _applyCode(BuildContext context, String code) {
    context.read<ActivationBloc>().pasteFullCode(code);
    _showMessage(context, 'auth.code_captured', AppSnackBarType.success);
  }

  static Future<void> _onPasteTap(BuildContext context) async {
    String? text;
    try {
      text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    } catch (_) {
      text = null;
    }
    if (!context.mounted) return;

    final bloc = context.read<ActivationBloc>();
    final pasted = parsePastedActivationCode(text);
    switch (pasted.status) {
      case PastedCodeStatus.empty:
        _showMessage(context, 'auth.paste_empty', AppSnackBarType.warning);
      case PastedCodeStatus.invalidCharacters:
        _showMessage(
          context,
          'auth.paste_invalid_characters',
          AppSnackBarType.error,
        );
      case PastedCodeStatus.tooLong:
        _showMessage(context, 'auth.paste_too_long', AppSnackBarType.error);
      case PastedCodeStatus.incomplete:
        bloc.fillSegments(pasted.groups);
        _showMessage(context, 'auth.paste_incomplete', AppSnackBarType.warning);
      case PastedCodeStatus.complete:
        bloc.pasteFullCode(pasted.groups.join('-'));
    }
  }

  static void _showMessage(
    BuildContext context,
    String key,
    AppSnackBarType type,
  ) {
    showCustomSnackBar(context, key.tr(), type: type);
  }

  static void _submit(BuildContext context) {
    final bloc = context.read<ActivationBloc>();
    if (!bloc.isCodeComplete) {
      SafeLog.info('Activation', 'submit blocked: code incomplete');
      _showMessage(
        context,
        'auth.enter_activation_code',
        AppSnackBarType.warning,
      );
      return;
    }
    if (bloc.submitCurrentCode()) {
      SafeLog.info('Activation', 'submit tapped: code complete');
    }
  }

  static Future<void> _confirmExit(BuildContext context) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'auth.exit_confirmation'.tr(),
      destructive: true,
    );
    if (confirmed) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authPageBg,
      body: BlocListener<ActivationBloc, BaseState<ActivationModel>>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == Status.success,
        listener: (context, _) =>
            Navigator.pushReplacement(context, LoginScreen.route()),
        child: AuthLayout(
          header: AuthHeader(
            leading: const LanguageButton(),
            trailing: HeaderIconButton(
              icon: Icons.close_rounded,
              onTap: () => _confirmExit(context),
            ),
            title: 'The One Ai',
            subtitle: AuthHeaderSubtitle(
              'auth.activation_header_subtitle'.tr(),
            ),
          ),
          card: AuthFloatingCard(
            child: ActivationCodeCard(
              onPaste: () => _onPasteTap(context),
              onSubmit: () => _submit(context),
            ),
          ),
          body: [
            const SizedBox(height: 8),
            const ActivationInstructionsCard(),
            const SizedBox(height: 8),
            AuthOrDivider(label: 'auth.or_activate_using'.tr()),
            const SizedBox(height: 14),
            ActivationMethodsRow(
              onScanBarcode: () => _scanBarcode(context),
              onNfc: () => _activateWithNfc(context),
            ),
          ],
          footer: const ActivationHelpSection(),
        ),
      ),
    );
  }
}
