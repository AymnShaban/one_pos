import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/services/service_locator/services_imports.dart';
import '../data/models/company_receipt_config.dart';
import '../data/models/receipt_render_data.dart';
import '../data/models/receipt_template.dart';
import '../data/receipt_labels.dart';
import '../manager/receipt_designer_cubit.dart';
import 'element_ui.dart';
import 'widgets/add_element_bar.dart';
import 'widgets/designer_header.dart';
import 'widgets/preview_toolbar.dart';
import 'widgets/protected_branding_tile.dart';
import 'widgets/receipt_paper.dart';
import 'widgets/row_editor_card.dart';
import 'widgets/spacing_control.dart';
import 'widgets/template_receipt_view.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';

class PrintSettingsScreen extends StatelessWidget {
  const PrintSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ReceiptDesignerCubit>()..load(),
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

  DesignerSaveStatus _status(ReceiptDesignerState s) {
    if (_saving) return DesignerSaveStatus.saving;
    if (_failedDraft != null && identical(_failedDraft, s.draft)) {
      return DesignerSaveStatus.failed;
    }
    return s.dirty ? DesignerSaveStatus.unsaved : DesignerSaveStatus.saved;
  }

  Future<void> _save(ReceiptDesignerCubit cubit) async {
    final draft = cubit.state.draft;
    setState(() {
      _saving = true;
      _failedDraft = null;
    });
    try {
      // Save = THE layout every print uses (no separate "apply" step).
      await cubit.save();
      if (mounted) _toast(context, 'receipt_designer.saved_for_printing'.tr());
    } catch (_) {
      if (mounted) {
        _failedDraft = draft;
        _toast(
          context,
          'receipt_designer.save_failed'.tr(),
          type: AppSnackBarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    return BlocBuilder<ReceiptDesignerCubit, ReceiptDesignerState>(
      builder: (context, state) {
        final cubit = context.read<ReceiptDesignerCubit>();
        return PopScope(
          canPop: !state.dirty,
          onPopInvokedWithResult: (didPop, _) async {
            if (!didPop && state.dirty) {
              final leave = await _confirm(
                context,
                'receipt_designer.discard_title',
                'receipt_designer.discard_msg',
              );
              if (leave == true && context.mounted) Navigator.pop(context);
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.backgroundColor,
            appBar: _appBar(context, cubit, state),
            body: !state.loaded
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tab,
                    children: [
                      _elementsTab(context, cubit, state),
                      _previewTab(context, cubit, state, isAr),
                    ],
                  ),
          ),
        );
      },
    );
  }

  // ───────────────────────── Header ─────────────────────────
  PreferredSizeWidget _appBar(
    BuildContext context,
    ReceiptDesignerCubit cubit,
    ReceiptDesignerState s,
  ) {
    final status = _status(s);
    final canSave =
        !_saving && (s.dirty || status == DesignerSaveStatus.failed);
    return AppBar(
      backgroundColor: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 64.h,
      titleSpacing: 0,
      iconTheme: const IconThemeData(color: AppColors.mainAppColor),
      leading: const BackButton(color: AppColors.mainAppColor),
      title: DesignerTitleBlock(status: status),
      actions: [
        _overflowMenu(context, cubit),
        DesignerSaveButton(
          saving: _saving,
          onPressed: canSave ? () => _save(cubit) : null,
        ),
        SizedBox(width: 12.w),
      ],
      bottom: DesignerTabBar(controller: _tab),
    );
  }

  Widget _overflowMenu(BuildContext context, ReceiptDesignerCubit cubit) {
    return PopupMenuButton<String>(
      key: const ValueKey('designer_overflow_menu'),
      icon: const Icon(Icons.more_vert, color: AppColors.textDark),
      onSelected: (v) async {
        if (v == 'reset') {
          final ok = await _confirm(
            context,
            'receipt_designer.reset_title',
            'receipt_designer.reset_msg',
          );
          if (ok == true) await cubit.resetToDefault();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'reset',
          child: Row(
            children: [
              Icon(Icons.restart_alt, size: 18.sp, color: AppColors.textMuted),
              SizedBox(width: 10.w),
              Text('receipt_designer.reset'.tr()),
            ],
          ),
        ),
      ],
    );
  }

  // ───────────────────────── Elements tab ─────────────────────────
  Widget _elementsTab(
    BuildContext context,
    ReceiptDesignerCubit cubit,
    ReceiptDesignerState s,
  ) {
    final rows = s.draft.rows;
    return Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ReorderableListView.builder(
                key: const ValueKey('designer_rows_list'),
                padding: EdgeInsets.all(12.w),
                buildDefaultDragHandles: false,
                itemCount: rows.length,
                // ignore: deprecated_member_use
                onReorder: cubit.reorderRows,
                proxyDecorator: (child, index, anim) =>
                    Material(color: Colors.transparent, child: child),
                header: rows.isEmpty ? _emptyLayout() : null,
                // The protected branding is the list's footer: always last,
                // outside the reorderable items, so it can't be dragged, hidden
                // or have anything dropped after it.
                footer: Padding(
                  padding: EdgeInsets.only(top: 2.h, bottom: 4.h),
                  child: const ProtectedBrandingTile(),
                ),
                itemBuilder: (context, i) => Padding(
                  key: ValueKey(rows[i].id),
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: RowEditorCard(
                    row: rows[i],
                    index: i,
                    selectedId: s.selectedId,
                    cubit: cubit,
                    onEdit: (el) => _openProps(context, cubit, el),
                  ),
                ),
              ),
            ),
          ),
        ),
        AddElementBar(onPressed: () => _openLibrary(context, cubit)),
      ],
    );
  }

  Widget _emptyLayout() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.dashboard_customize_outlined,
            size: 48.sp,
            color: AppColors.textMuted,
          ),
          SizedBox(height: 12.h),
          Text(
            'receipt_designer.empty_layout'.tr(),
            textAlign: TextAlign.center,
            style: AppTextTheme.body2.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _iconSquare(ReceiptElementType t, bool on) {
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: on ? AppColors.backgroundColor2 : AppColors.line,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(
        elIcon(t),
        size: 20.sp,
        color: on ? AppColors.mainAppColor : AppColors.textMuted,
      ),
    );
  }

  // ───────────────────────── Preview tab ─────────────────────────
  Widget _previewTab(
    BuildContext context,
    ReceiptDesignerCubit cubit,
    ReceiptDesignerState s,
    bool isAr,
  ) {
    final paper = s.draft.paperWidth;
    return Column(
      children: [
        PreviewToolbar(
          paper: paper,
          onPaper: cubit.setPaperWidth,
          zoom: _zoom,
          onZoom: (v) => setState(() => _zoom = v.clamp(50, 150)),
        ),
        ReceiptSpacingControl(
          units: s.draft.elementSpacing,
          onChanged: cubit.setElementSpacing,
        ),
        Expanded(
          child: ReceiptPreviewStage(
            paper: paper,
            zoom: _zoom,
            child: TemplateReceiptView(
              template: s.draft,
              data: ReceiptRenderData.sample(
                s.company,
                isAr: isAr,
                labels: buildReceiptLabels(),
                designLabels: buildDesignReceiptLabels(),
                thankYou: buildThankYouLine(s.company.name),
              ),
              isAr: isAr,
              widthDots: paper.dots,
              // Preview-only selection, shared with the elements tab.
              selectedElementId: s.selectedId,
              onElementTap: cubit.select,
            ),
          ),
        ),
      ],
    );
  }

  Color _onSurface(BuildContext c) => AppColors.textDark;

  // ───────────────────────── Component library sheet ─────────────────────────
  void _openLibrary(BuildContext context, ReceiptDesignerCubit cubit) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.whiteColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, controller) => Column(
          children: [
            _sheetGrip(),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 8.h),
              child: Row(
                children: [
                  Text(
                    'receipt_designer.add_element'.tr(),
                    style: AppTextTheme.titleSmallBold.copyWith(
                      color: _onSurface(context),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                children: [
                  for (final t in ReceiptElementType.values)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12.r),
                          onTap: () {
                            cubit.addElement(t);
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundColor,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              children: [
                                _iconSquare(t, true),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    elLabel(t),
                                    style: AppTextTheme.body2.copyWith(
                                      color: _onSurface(context),
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.add_circle_outline,
                                  color: AppColors.mainAppColor,
                                  size: 20.sp,
                                ),
                              ],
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
    );
  }

  // ───────────────────────── Properties sheet ─────────────────────────
  void _openProps(
    BuildContext context,
    ReceiptDesignerCubit cubit,
    ReceiptElement el,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.whiteColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _PropertiesSheet(elementId: el.id),
      ),
    );
  }

  static Future<bool?> _confirm(
    BuildContext context,
    String titleKey,
    String msgKey,
  ) {
    return AppDialog.confirm(
      context,
      title: titleKey.tr(),
      message: msgKey.tr(),
    );
  }

  static void _toast(
    BuildContext context,
    String msg, {
    AppSnackBarType type = AppSnackBarType.success,
  }) {
    AppSnackBar.show(context, msg, type: type);
  }
}

Widget _sheetGrip() => Padding(
  padding: EdgeInsets.only(top: 10.h, bottom: 6.h),
  child: Container(
    width: 44.w,
    height: 4.h,
    decoration: BoxDecoration(
      color: AppColors.grey.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(4.r),
    ),
  ),
);

/// Redesigned element property sheet: grouped cards for visibility+bold,
/// segmented alignment, font size, and (where applicable) the text/company
/// value, logo, or spacing — plus a remove action for the element.
class _PropertiesSheet extends StatelessWidget {
  final String elementId;
  const _PropertiesSheet({required this.elementId});

  Color _fill(BuildContext c) => AppColors.backgroundColor;
  Color _onSurface(BuildContext c) => AppColors.textDark;

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    return BlocBuilder<ReceiptDesignerCubit, ReceiptDesignerState>(
      builder: (context, state) {
        final cubit = context.read<ReceiptDesignerCubit>();
        final el = state.draft.elements
            .where((e) => e.id == elementId)
            .cast<ReceiptElement?>()
            .firstWhere((_) => true, orElse: () => null);
        if (el == null) return const SizedBox.shrink();
        final t = el.type;
        final showAlign =
            t != ReceiptElementType.divider && t != ReceiptElementType.spacer;
        final showFont = showAlign && !t.isLogo;

        return Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 4.h,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sheetGrip(),
                // Header: icon + title (start/right), close (end/left).
                Row(
                  children: [
                    Icon(elIcon(t), color: AppColors.mainAppColor, size: 22.sp),
                    SizedBox(width: 8.w),
                    Text(
                      elLabel(t),
                      style: AppTextTheme.titleSmallBold.copyWith(
                        color: _onSurface(context),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close,
                        color: AppColors.grey,
                        size: 22.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),

                // Visibility + bold
                _card(
                  context,
                  child: Column(
                    children: [
                      _switchRow(
                        context,
                        'receipt_designer.visible'.tr(),
                        el.visible,
                        () => cubit.toggleVisibility(el.id),
                      ),
                      if (showFont) ...[
                        Divider(height: 14.h, color: AppColors.line),
                        _switchRow(
                          context,
                          'receipt_designer.bold'.tr(),
                          el.bold,
                          () => cubit.updateSelected(bold: !el.bold),
                        ),
                      ],
                    ],
                  ),
                ),

                // Alignment
                if (showAlign)
                  _card(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label(context, 'receipt_designer.alignment'.tr()),
                        SizedBox(height: 10.h),
                        _alignSegmented(context, cubit, el, isAr),
                      ],
                    ),
                  ),

                // Font size
                if (showFont)
                  _card(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label(context, 'receipt_designer.font_size'.tr()),
                        Row(
                          children: [
                            Expanded(
                              child: Slider(
                                min: 8,
                                max: 28,
                                divisions: 20,
                                activeColor: AppColors.mainAppColor,
                                value: el.fontSize.clamp(8, 28),
                                onChanged: (v) =>
                                    cubit.updateSelected(fontSize: v),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            SizedBox(
                              width: 28.w,
                              child: Text(
                                el.fontSize.round().toString(),
                                textAlign: TextAlign.center,
                                style: AppTextTheme.body1Bold.copyWith(
                                  color: _onSurface(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                // Logo: picker + height
                if (t.isLogo) _logoCard(context, cubit, state, el),

                // Spacer size
                if (t == ReceiptElementType.spacer)
                  _card(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label(context, 'receipt_designer.spacing'.tr()),
                        Slider(
                          min: 0,
                          max: 10,
                          divisions: 10,
                          activeColor: AppColors.mainAppColor,
                          value: el.spacing.clamp(0, 10).toDouble(),
                          onChanged: (v) =>
                              cubit.updateSelected(spacing: v.round()),
                        ),
                      ],
                    ),
                  ),

                // Text (custom/thank-you) OR company value
                if (_editableText(t) != null)
                  _card(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label(context, 'receipt_designer.custom_text'.tr()),
                        SizedBox(height: 8.h),
                        _textField(context, cubit, state, el),
                      ],
                    ),
                  ),

                SizedBox(height: 4.h),
                TextButton.icon(
                  onPressed: () {
                    cubit.removeElement(el.id);
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.delete_outline,
                    color: AppColors.red,
                    size: 20.sp,
                  ),
                  label: Text(
                    'receipt_designer.remove'.tr(),
                    style: AppTextTheme.body2Bold.copyWith(
                      color: AppColors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Which text value (if any) this element exposes for editing.
  String? _editableText(ReceiptElementType t) {
    if (t.hasCustomText) return 'custom';
    if (t.isCompanyConfig && t != ReceiptElementType.companyLogo) {
      return 'company';
    }
    return null;
  }

  Widget _textField(
    BuildContext context,
    ReceiptDesignerCubit cubit,
    ReceiptDesignerState state,
    ReceiptElement el,
  ) {
    final t = el.type;
    final isCompany = t.isCompanyConfig && !t.isLogo;
    final initial = isCompany
        ? (state.company.textFor(t) ?? '')
        : el.customText;
    return TextFormField(
      key: ValueKey('text_${el.id}'),
      initialValue: initial,
      minLines: 1,
      maxLines: 3,
      style: TextStyle(color: _onSurface(context)),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.whiteColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.mainAppColor),
        ),
      ),
      onChanged: (v) {
        if (isCompany) {
          cubit.updateCompany(_withCompanyField(state.company, t, v));
        } else {
          cubit.updateSelected(customText: v);
        }
      },
    );
  }

  Widget _logoCard(
    BuildContext context,
    ReceiptDesignerCubit cubit,
    ReceiptDesignerState state,
    ReceiptElement el,
  ) {
    final path = state.company.logoPath;
    final hasLogo = path.isNotEmpty && File(path).existsSync();
    return _card(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.line),
                  image: hasLogo
                      ? DecorationImage(
                          image: FileImage(File(path)),
                          fit: BoxFit.contain,
                        )
                      : null,
                ),
                child: hasLogo
                    ? null
                    : Icon(Icons.image_outlined, color: AppColors.grey),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final file = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                    );
                    if (file != null) {
                      cubit.updateCompany(
                        state.company.copyWith(logoPath: file.path),
                      );
                    }
                  },
                  icon: const Icon(Icons.upload_outlined),
                  label: Text('receipt_designer.upload_logo'.tr()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mainAppColor,
                    side: BorderSide(color: AppColors.mainAppColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _label(context, 'receipt_designer.logo_height'.tr()),
          Slider(
            min: 32,
            max: 160,
            divisions: 16,
            activeColor: AppColors.mainAppColor,
            value: el.logoHeight.clamp(32, 160),
            onChanged: (v) => cubit.updateSelected(logoHeight: v),
          ),
        ],
      ),
    );
  }

  Widget _alignSegmented(
    BuildContext context,
    ReceiptDesignerCubit cubit,
    ReceiptElement el,
    bool isAr,
  ) {
    // Logical start/center/end mapped to absolute left/center/right by locale,
    // so "start" is the reading start in both RTL and LTR.
    ReceiptAlign toAlign(String logical) {
      switch (logical) {
        case 'start':
          return isAr ? ReceiptAlign.right : ReceiptAlign.left;
        case 'end':
          return isAr ? ReceiptAlign.left : ReceiptAlign.right;
        default:
          return ReceiptAlign.center;
      }
    }

    String current() {
      if (el.align == ReceiptAlign.center) return 'center';
      final startAbs = isAr ? ReceiptAlign.right : ReceiptAlign.left;
      return el.align == startAbs ? 'start' : 'end';
    }

    final sel = current();
    const options = ['start', 'center', 'end'];
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: options.map((o) {
          final isSel = o == sel;
          return Expanded(
            child: GestureDetector(
              onTap: () => cubit.updateSelected(align: toAlign(o)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: EdgeInsets.symmetric(vertical: 10.h),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSel ? AppColors.mainAppColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Text(
                  'receipt_designer.align_$o'.tr(),
                  style: AppTextTheme.captionBold.copyWith(
                    color: isSel ? Colors.white : _onSurface(context),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _switchRow(
    BuildContext context,
    String label,
    bool value,
    VoidCallback onToggle,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.start,
            style: AppTextTheme.body2.copyWith(color: _onSurface(context)),
          ),
        ),
        Switch(
          value: value,
          onChanged: (_) => onToggle(),
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.mainAppColor,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: AppColors.grey.withValues(alpha: 0.35),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }

  Widget _label(BuildContext context, String text) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      text,
      style: AppTextTheme.caption.copyWith(
        color: AppColors.grey,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _card(BuildContext context, {required Widget child}) => Container(
    margin: EdgeInsets.only(bottom: 12.h),
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: _fill(context),
      borderRadius: BorderRadius.circular(16.r),
    ),
    child: child,
  );

  CompanyReceiptConfig _withCompanyField(
    CompanyReceiptConfig c,
    ReceiptElementType t,
    String v,
  ) {
    switch (t) {
      case ReceiptElementType.companyName:
        return c.copyWith(name: v);
      case ReceiptElementType.companyTagline:
        return c.copyWith(tagline: v);
      case ReceiptElementType.companyAddress:
        return c.copyWith(address: v);
      case ReceiptElementType.companyPhone:
        return c.copyWith(phone: v);
      case ReceiptElementType.companyEmail:
        return c.copyWith(email: v);
      case ReceiptElementType.taxNumber:
        return c.copyWith(taxNumber: v);
      case ReceiptElementType.commercialReg:
        return c.copyWith(commercialReg: v);
      default:
        return c;
    }
  }
}
