part of '../../home_imports.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  Future<void> _onRefresh(BuildContext context) async {
    context.read<HomeBloc>().add(const InitHome());
    context.read<TopSellingBloc>().add(const LoadTopSellingItems());
    context.read<LowStockBloc>().add(const LoadLowStockItems());
    context.read<DailyOperationsBloc>().add(const LoadDailyOperations());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportsVisibilityBloc(),
      child: Scaffold(
        backgroundColor: const Color(0xffF0F2F8),
        body: CustomRefreshIndicator(
          onRefresh: () => _onRefresh(context),
          trigger: IndicatorTrigger.leadingEdge,
          builder: _buildRefreshIndicator,
          child: const _HomeScrollView(),
        ),
      ),
    );
  }

  Widget _buildRefreshIndicator(
    BuildContext context,
    Widget child,
    IndicatorController controller,
  ) {
    return Stack(
      children: [
        child,
        if (controller.value > 0)
          Positioned(
            top: 60.h,
            left: 0,
            right: 0,
            child: Center(
              child: BouncingBallRefreshIndicator(
                progress: controller.value.clamp(0.0, 1.0),
                isRefreshing: controller.isLoading,
              ),
            ),
          ),
      ],
    );
  }
}

class _HomeScrollView extends StatelessWidget {
  const _HomeScrollView();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        const SliverToBoxAdapter(child: HomeStatsHeaderSection()),
        const ReportsSection(),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
          sliver: const SliverToBoxAdapter(child: TopSellingWidget()),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
          sliver: const SliverToBoxAdapter(child: LowStockWidget()),
        ),
        const SliverToBoxAdapter(child: DailyOperationList()),
        const SliverToBoxAdapter(child: HomeChartsSection()),
        const SliverToBoxAdapter(
          child: SizedBox(height: kFloatingActionButtonMargin * 2 + 56),
        ),
      ],
    );
  }
}
