import '../../../invoice_setup/invoice_setup_imports.dart'
    show BranchDataSource, BranchModel;
import '../../../main_reports/live_sales_report/live_sales_report_imports.dart'
    show SalesMovementsReportRequest, SalesMovementsReportResponse;
import '../../../main_reports/shared/data/datasources/reports_data_source.dart';
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../../../../core/localization/app_languages.dart';
import '../engine/assistant_tool.dart';
import 'tool_dates.dart';
import 'tool_support.dart';

class SalesReportFetch {
  const SalesReportFetch({
    required this.range,
    required this.branches,
    required this.response,
  });

  final ToolDateRange range;
  final List<BranchModel> branches;
  final SalesMovementsReportResponse response;
}

class SalesReportQuery {
  const SalesReportQuery(this._reports, this._branches, this._lookup);

  final MainReportsDataSource _reports;
  final BranchDataSource _branches;
  final ReportsLookupDataSource _lookup;

  static const Map<String, Object?> branchProperty = {
    'type': 'string',
    'description': 'Optional branch name (or part of it).',
    'maxLength': 60,
  };

  Future<SalesReportFetch> fetch(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.today);
    final filter = args['branch_name'] as String?;
    final all = ToolSupport.unwrap(await _branches.getBranches())
        .where(
          (b) => !b.deactivated && ctx.principal.isBranchAllowed(b.branchId),
        )
        .toList();
    if (all.isEmpty) throw const ToolError(ToolErrorCode.branchNotAllowed);
    final chosen = filter == null
        ? all
        : [
            pickOne(
              all,
              filter,
              parameter: 'branch_name',
              names: (b) => [b.branchArName, b.branchEnName],
              code: (b) => b.branchCode,
              label: (b) => ToolSupport.name(
                b.branchArName,
                b.branchEnName,
                ctx.languageCode,
              ),
            ),
          ];
    final delegates = (await _lookup.getDelegates()).fold(
      (_) => const <int>[],
      (l) => [for (final d in l) d.empId],
    );
    final res = ToolSupport.unwrap(
      await _reports.getLiveSalesReport(
        SalesMovementsReportRequest(
          fromDate: r.from,
          toDate: r.to,
          branchIds: [for (final b in chosen) b.branchId],
          delegateIds: delegates,
          allBranchesChecked: chosen.length == all.length,
          allSalesManChecked: true,
          showSalesManChecked: false,
          weightChecked: false,
          showByBranchCurrencyChecked: false,
          cultureName: AppLanguages.backendCode(ctx.languageCode),
        ),
      ),
    );
    return SalesReportFetch(range: r, branches: chosen, response: res);
  }
}
