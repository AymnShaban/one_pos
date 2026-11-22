part of '../../live_sales_report_imports.dart';

class _ResultsSection extends StatelessWidget {
  final List<String> sellerHeaders;

  const _ResultsSection({this.sellerHeaders = const []});

  void _onStateChanged(
    BuildContext context,
    BaseState<SalesMovementsReportPage> state,
  ) {
    if (state.status != Status.success || state.items.isEmpty) return;

    final branchPages = state.items
        .where((p) => p.cardHeaderText.isNotEmpty || p.rows.isNotEmpty)
        .toList();
    final pagesForTotals = branchPages.isNotEmpty ? branchPages : state.items;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LiveSalesResultsSheet(
        branchPages: branchPages,
        totals: _SalesTotals.fromPages(pagesForTotals),
        sellerHeaders: sellerHeaders,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LiveSalesReportBloc,
        BaseState<SalesMovementsReportPage>>(
      listener: _onStateChanged,
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        switch (state.status) {
          case Status.loading:
            return AppLoadingView(
              padding: EdgeInsets.symmetric(vertical: 32.h),
            );
          case Status.failure:
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              padding: EdgeInsets.symmetric(vertical: 24.h),
            );
          default:
            return const SizedBox.shrink();
        }
      },
    );
  }
}

class _LiveSalesResultsSheet extends StatelessWidget {
  final List<SalesMovementsReportPage> branchPages;
  final _SalesTotals totals;
  final List<String> sellerHeaders;

  const _LiveSalesResultsSheet({
    required this.branchPages,
    required this.totals,
    required this.sellerHeaders,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              const _SheetHeader(),
              Expanded(
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      sliver: SliverList.list(
                        children: [
                          _SummaryCards(totals: totals),
                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 20.h),
                      sliver: SliverList.builder(
                        itemCount: branchPages.length,
                        itemBuilder: (context, index) => Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: _ReportPageCard(
                            page: branchPages[index],
                            headerOverride: index < sellerHeaders.length
                                ? sellerHeaders[index]
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(top: 10.h),
          width: 40.w,
          height: 4.h,
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 24),
              Text(
                'live_sales_report.title'.tr(),
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                  color: _liveSalesNavyText,
                ),
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    size: 24.w,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
