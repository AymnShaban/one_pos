import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/widgets/state_views/state_views.dart';
import '../../../invoices_profit/presentation/manager/employees/bloc/employees_bloc.dart';
import '../../../invoices_profit/presentation/manager/employees/bloc/employees_event.dart';
import '../../../invoices_profit/presentation/widget/report_filter_layout.dart';
import '../../../shared/branches/presentation/manager/bloc/branches_bloc.dart';
import '../../../shared/branches/presentation/manager/bloc/branches_event.dart';
import '../../receipts_and_payments_movement_report_import.dart';
import '../widget/vouchers_basic_filters_form.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';

export '../../../shared/shared_imports.dart';

class VouchersBasicFiltersScreen extends StatefulWidget {
  const VouchersBasicFiltersScreen({super.key});

  @override
  State<VouchersBasicFiltersScreen> createState() =>
      _VouchersBasicFiltersScreenState();
}

class _VouchersBasicFiltersScreenState
    extends State<VouchersBasicFiltersScreen> {
  static final DateFormat _apiDateFormat = DateFormat('yyyy-MM-dd');

  // UI-004: default to the current month (was a fixed demo range).
  DateTime fromDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime toDate = DateTime.now();
  String exchangeRate = "1";

  bool showReceipts = true;
  bool showPayments = true;
  bool showNetVoucher = true;
  bool showPosted = true;
  bool showUnposted = true;
  bool repByClient = true;
  int sortIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAllLookups());
  }

  void _loadAllLookups() {
    context.read<ReceivedFromBloc>().add(const LoadReceivedFrom());
    context.read<DeliveredToBloc>().add(const LoadDeliveredTo());
    context.read<ReportSourceBloc>().add(LoadReportSources());
    context.read<EmployeesBloc>().add(const LoadEmployees());
    context.read<CostCentersBloc>().add(LoadCostCenters());
    context.read<CurrenciesBloc>().add(LoadCurrencies());
    context.read<BranchesBloc>().add(LoadBranches());
  }

  void _resetFilters() {
    setState(() {
      showReceipts = false;
      showPayments = false;
      showNetVoucher = false;
      showPosted = false;
      showUnposted = false;
      repByClient = false;
      sortIndex = 0;
      exchangeRate = "1";
    });
    _loadAllLookups();
    context.read<VouchersBloc>().add(ClearVouchersReport());
  }

  Future<void> _openAdvancedFilters() async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => const ReceiptsAndPaymentsMovementReportAdvancedFiltersScreen(
          initialSelectedCount: 0,
        ),
      ),
    );
    if (result == null) return;
    showReceipts = result['showReceipts'] ?? false;
    showPayments = result['showPayments'] ?? false;
    showNetVoucher = result['showNetVoucher'] ?? false;
    showPosted = result['showPosted'] ?? false;
    showUnposted = result['showUnposted'] ?? false;
    repByClient = result['repByClient'] ?? false;
    sortIndex = result['sortIndex'] ?? 0;
  }

  void _applyFilters() {
    final reportSourceState = context.read<ReportSourceBloc>().state;
    final employeesState = context.read<EmployeesBloc>().state;
    final selectedEntries = <EtMovementSelectedEntry>[
      if (reportSourceState.selectedItem != null)
        EtMovementSelectedEntry(
          id: reportSourceState.selectedItem!,
          status: true,
        ),
    ];

    final request = EtMovementReportRequestModel(
      request: EtMovementRequest(
        startDate: _apiDateFormat.format(fromDate),
        endDate: _apiDateFormat.format(toDate),
        orderByCode: sortIndex == 1,
        isArabic: context.locale.languageCode == 'ar',
        costCenter: context
            .read<CostCentersBloc>()
            .state
            .selectedCostCenter
            ?.codeAndArabicName,
        employeeId: employeesState.selectedEmployeeId != null
            ? int.tryParse(employeesState.selectedEmployeeId!)
            : null,
        companyBranch: context.read<BranchesBloc>().state.selectedBranch?.braName,
        showPosted: showPosted,
        showNotPosted: showUnposted,
        showEntryNet: showNetVoucher,
        checksFilter: null,
        accountFilter: null,
        receivedFrom: context.read<ReceivedFromBloc>().state.selectedItem,
        deliveredTo: context.read<DeliveredToBloc>().state.selectedItem,
        employeeAccordingToCustomer: repByClient,
        currencyRate: double.tryParse(exchangeRate) ?? 1.0,
      ),
      selectedEntries: selectedEntries,
    );

    context.read<VouchersBloc>().add(LoadVouchersReport(request: request));
  }

  void _onReportStateChanged(BuildContext context, VouchersState state) {
    if (state.status == Status.success && state.data != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReceiptsAndPaymentsMovementReportResultsScreen(
            reportData: state.data!,
          ),
        ),
      );
    } else if (state.status == Status.failure) {
      AppSnackBar.show(context, state.errorMessage ?? "error_occurred".tr(),
          type: AppSnackBarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VouchersBloc, VouchersState>(
      listener: _onReportStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.slateBg,
        appBar: GradientAppBar(
          title: "vouchers_movement".tr(),
          subtitle: "basic_filters".tr(),
          onBack: () => Navigator.of(context).maybePop(),
          accentIcon: ReportAccentIcon(
            icon: Icons.compare_arrows,
            color: AppColors.white,
          ),
        ),
        body: Stack(
          children: [
            VouchersBasicFiltersForm(
              fromDate: fromDate,
              toDate: toDate,
              exchangeRate: exchangeRate,
              onFromDateChanged: (d) => setState(() => fromDate = d),
              onToDateChanged: (d) => setState(() => toDate = d),
              onAdvancedTap: _openAdvancedFilters,
            ),
            BlocBuilder<VouchersBloc, VouchersState>(
              buildWhen: (p, c) =>
                  (p.status == Status.loading) != (c.status == Status.loading),
              builder: (_, state) => state.status == Status.loading
                  ? const Positioned.fill(child: AppLoadingOverlay())
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        bottomNavigationBar: FilterBottomBar(
          primaryLabel: "view_report".tr(),
          secondaryLabel: "reset".tr(),
          onSecondary: _resetFilters,
          onPrimary: _applyFilters,
        ),
      ),
    );
  }
}
