import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/session/session_manager.dart';
import '../../../../core/utils/context_extension.dart';
import '../../../../core/widgets/feedback/app_dialog.dart';
import '../../../document_printing/document_printing_imports.dart';
import '../../../main_reports/live_sales_report/live_sales_report_imports.dart'
    show LiveSalesPrintJob, SalesMovementsReportPage;
import '../../../receipt_designer/data/datasources/receipt_template_store.dart';
import '../../../support/presentation/screens/faq_screen.dart';
import '../../../support/presentation/screens/support_screen.dart';
import '../../data/engine/assistant_actions.dart';
import 'assistant_deactivation.dart';

class AssistantNavigationTargets {
  const AssistantNavigationTargets({this.onSelectTab, this.pages = const {}});

  final void Function(int index)? onSelectTab;

  final Map<String, WidgetBuilder> pages;

  static const Map<AssistantDestination, int> tabs = {
    AssistantDestination.home: 0,
    AssistantDestination.pos: 1,
    AssistantDestination.entries: 2,
    AssistantDestination.employeeAffairs: 3,
    AssistantDestination.settings: 4,
  };

  WidgetBuilder? pageFor(AssistantDestination d) => switch (d) {
    AssistantDestination.support => (_) => const SupportScreen(),
    AssistantDestination.faq => (_) => const FaqScreen(),
    _ => pages[d.titleKey],
  };
}

class AssistantAppActions implements AssistantActionPort {
  AssistantAppActions({required this.context, required this.targets});

  final BuildContext? Function() context;

  final AssistantNavigationTargets targets;

  BuildContext? get _live {
    final c = context();
    return c != null && c.mounted ? c : null;
  }

  @override
  Future<bool> confirm(SensitiveActionRequest request) async {
    final c = _live;
    if (c == null) return false;
    return AppDialog.confirm(
      c,
      title: request.titleKey.tr(),
      message: request.messageKey.tr(),
      confirmLabel: request.confirmKey.tr(),
      cancelLabel: 'common.cancel'.tr(),
      destructive: true,
      icon: Icons.warning_amber_rounded,
      barrierDismissible: false,
    );
  }

  @override
  Future<ActionOutcome> navigate(AssistantDestination destination) async {
    final c = _live;
    if (c == null) return ActionOutcome.unavailable;
    final tab = AssistantNavigationTargets.tabs[destination];
    if (tab != null) {
      final select = targets.onSelectTab;
      if (select == null) return ActionOutcome.unavailable;
      final navigator = Navigator.of(c);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        select(tab);
        navigator.maybePop();
      });
      return ActionOutcome.done;
    }
    final page = targets.pageFor(destination);
    if (page == null) return ActionOutcome.unavailable;
    unawaited(Navigator.of(c).push(MaterialPageRoute<void>(builder: page)));
    return ActionOutcome.done;
  }

  @override
  Future<ActionOutcome> printReport(ReportPrintRequest request) async {
    final c = _live;
    final pages = request.payload;
    if (c == null || pages is! List<SalesMovementsReportPage>) {
      return ActionOutcome.unavailable;
    }
    final job = LiveSalesPrintJob.build(
      DocumentContext.load(
        GetIt.instance<ReceiptTemplateStore>(),
        isAr: c.isArabic,
        rtl: c.isRtl,
      ),
      items: pages,
      filters: LiveSalesPrintJob.filters(
        fromDate: request.from,
        toDate: request.to,
        branches: request.branchNames,
        sellers: const [],
        branchCurrency: false,
        weight: false,
      ),
    );
    unawaited(DocumentPrintSheet.show(c, job));
    return ActionOutcome.done;
  }

  @override
  Future<ActionOutcome> perform(SensitiveActionKind kind) async {
    final c = _live;
    if (c == null) return ActionOutcome.unavailable;
    switch (kind) {
      case SensitiveActionKind.logout:
        final sessions = GetIt.instance;
        if (!sessions.isRegistered<SessionManager>()) {
          return ActionOutcome.unavailable;
        }
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => sessions<SessionManager>().logout(),
        );
        return ActionOutcome.done;
      case SensitiveActionKind.deactivateDevice:
        return AssistantDeactivation.run(Navigator.of(c));
    }
  }
}
