import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/receipt_template.dart';
import '../manager/receipt_designer_bloc.dart';
import 'designer_header.dart';

class DesignerAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DesignerAppBar({
    super.key,
    required this.tabController,
    required this.saving,
    required this.failedDraft,
    required this.onSave,
    required this.onReset,
  });

  final TabController tabController;
  final bool saving;
  final ReceiptTemplate? failedDraft;
  final VoidCallback onSave;
  final VoidCallback onReset;

  @override
  Size get preferredSize => Size.fromHeight(64.h + 46.h + 1);

  DesignerSaveStatus _status(ReceiptDesignerState s) {
    if (saving) return DesignerSaveStatus.saving;
    if (failedDraft != null && identical(failedDraft, s.draft)) {
      return DesignerSaveStatus.failed;
    }
    return s.dirty ? DesignerSaveStatus.unsaved : DesignerSaveStatus.saved;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReceiptDesignerBloc, ReceiptDesignerState>(
      buildWhen: (p, c) => p.dirty != c.dirty || p.draft != c.draft,
      builder: (context, s) {
        final status = _status(s);
        final canSave =
            !saving && (s.dirty || status == DesignerSaveStatus.failed);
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
            _DesignerOverflowMenu(onReset: onReset),
            DesignerSaveButton(
              saving: saving,
              onPressed: canSave ? onSave : null,
            ),
            SizedBox(width: 12.w),
          ],
          bottom: DesignerTabBar(controller: tabController),
        );
      },
    );
  }
}

class _DesignerOverflowMenu extends StatelessWidget {
  const _DesignerOverflowMenu({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      key: const ValueKey('designer_overflow_menu'),
      icon: const Icon(Icons.more_vert, color: AppColors.textDark),
      onSelected: (v) {
        if (v == 'reset') onReset();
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
}
