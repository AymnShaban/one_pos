import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/services_imports.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../../data/models/receipt_template.dart';
import '../manager/receipt_designer_bloc.dart';
import '../widgets/designer_app_bar.dart';
import '../widgets/designer_elements_tab.dart';
import '../widgets/designer_preview_tab.dart';
import '../widgets/temporary_storage_banner.dart';

class PrintSettingsScreen extends StatelessWidget {
  const PrintSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<ReceiptDesignerBloc>()..add(ReceiptDesignerLoadRequested()),
      child: const ReceiptDesignerView(),
    );
  }
}

class ReceiptDesignerView extends StatefulWidget {
  const ReceiptDesignerView({super.key});

  @override
  State<ReceiptDesignerView> createState() => _ReceiptDesignerViewState();
}

class _ReceiptDesignerViewState extends State<ReceiptDesignerView>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);
  int _zoom = 100;
  bool _saving = false;
  ReceiptTemplate? _failedDraft;

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final bloc = context.read<ReceiptDesignerBloc>();
    final draft = bloc.state.draft;
    setState(() {
      _saving = true;
      _failedDraft = null;
    });
    try {
      await bloc.dispatch(ReceiptDesignerSaveRequested());
      if (mounted) {
        AppSnackBar.show(
          context,
          'receipt_designer.saved_for_printing'.tr(),
          type: AppSnackBarType.success,
        );
      }
    } catch (_) {
      if (mounted) {
        _failedDraft = draft;
        AppSnackBar.show(
          context,
          'receipt_designer.save_failed'.tr(),
          type: AppSnackBarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _reset() async {
    final bloc = context.read<ReceiptDesignerBloc>();
    final ok = await _confirm(
      'receipt_designer.reset_title',
      'receipt_designer.reset_msg',
    );
    if (ok == true) await bloc.dispatch(ReceiptDesignerResetRequested());
  }

  Future<void> _onPopBlocked() async {
    if (!context.read<ReceiptDesignerBloc>().state.dirty) return;
    final leave = await _confirm(
      'receipt_designer.discard_title',
      'receipt_designer.discard_msg',
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  Future<bool?> _confirm(String titleKey, String msgKey) =>
      AppDialog.confirm(context, title: titleKey.tr(), message: msgKey.tr());

  @override
  Widget build(BuildContext context) {
    final storageIsTemporary = context
        .read<ReceiptDesignerBloc>()
        .storageIsTemporary;
    return BlocSelector<ReceiptDesignerBloc, ReceiptDesignerState, bool>(
      selector: (s) => s.dirty,
      builder: (context, dirty) => PopScope(
        canPop: !dirty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _onPopBlocked();
        },
        child: Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: DesignerAppBar(
            tabController: _tab,
            saving: _saving,
            failedDraft: _failedDraft,
            onSave: _save,
            onReset: _reset,
          ),
          body: BlocSelector<ReceiptDesignerBloc, ReceiptDesignerState, bool>(
            selector: (s) => s.loaded,
            builder: (context, loaded) => !loaded
                ? const AppLoadingView()
                : Column(
                    children: [
                      if (storageIsTemporary) const TemporaryStorageBanner(),
                      Expanded(
                        child: TabBarView(
                          controller: _tab,
                          children: [
                            const DesignerElementsTab(),
                            DesignerPreviewTab(
                              zoom: _zoom,
                              onZoom: (v) =>
                                  setState(() => _zoom = v.clamp(50, 150)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
