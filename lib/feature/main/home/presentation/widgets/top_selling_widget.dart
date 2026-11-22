part of '../../home_imports.dart';

class TopSellingWidget extends StatefulWidget {
  final int top;

  const TopSellingWidget({
    super.key,
    this.top = 5,
  });

  @override
  State<TopSellingWidget> createState() => _TopSellingWidgetState();
}

class _TopSellingWidgetState extends State<TopSellingWidget> {
  bool _showItems = true;
  static const int _initialDisplayCount = 5;

  void _toggleItems() => setState(() => _showItems = !_showItems);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TopSellingBloc, BaseState<List<TopSellingItemModel>>>(
      builder: (context, state) {
        if (state.status == Status.loading) {
          return const SizedBox.shrink();
        }

        if (state.status == Status.failure) {
          return HomeSectionErrorCard(
            title: 'top_selling'.tr(),
            message: state.errorMessage ?? 'error_loading'.tr(),
            onRetry: () => context.read<TopSellingBloc>().add(
                  LoadTopSellingItems(top: widget.top),
                ),
          );
        }

        return _buildContent(state.data ?? const []);
      },
    );
  }

  Widget _buildContent(List<TopSellingItemModel> items) {
    final visibleCount = _showItems
        ? (items.length < _initialDisplayCount
            ? items.length
            : _initialDisplayCount)
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: 'top_selling'.tr(),
          trailing: HomeSectionCountToggle(
            count: items.length,
            expanded: _showItems,
            onToggle: _toggleItems,
          ),
        ),
        SizedBox(height: 8.h),
        if (visibleCount > 0)
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleCount,
            padding: EdgeInsets.zero,
            separatorBuilder: (_, __) => Divider(
              height: 4.h,
              color: AppColors.line.withValues(alpha: 0.3),
            ),
            itemBuilder: (context, index) => TopSellingItemTile(
              item: items[index],
              rank: index,
            ),
          ),
      ],
    );
  }
}
