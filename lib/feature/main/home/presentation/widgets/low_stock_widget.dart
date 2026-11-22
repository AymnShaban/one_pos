part of '../../home_imports.dart';

class LowStockWidget extends StatefulWidget {
  final int top;

  const LowStockWidget({
    super.key,
    this.top = 5,
  });

  @override
  State<LowStockWidget> createState() => _LowStockWidgetState();
}

class _LowStockWidgetState extends State<LowStockWidget> {
  bool _showItems = true;
  static const int _initialDisplayCount = 5;

  void _toggleItems() => setState(() => _showItems = !_showItems);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LowStockBloc, BaseState<List<LowStockItemModel>>>(
      builder: (context, state) {
        if (state.status == Status.loading) {
          return const SizedBox.shrink();
        }

        if (state.status == Status.failure) {
          return HomeSectionErrorCard(
            title: 'low_stock'.tr(),
            message: state.errorMessage ?? 'error_loading'.tr(),
            onRetry: () => context.read<LowStockBloc>().add(
                  LoadLowStockItems(top: widget.top),
                ),
          );
        }

        final items = state.data;
        if (items == null || items.isEmpty) {
          return HomeSectionEmptyCard(
            title: 'low_stock'.tr(),
            message: 'no_low_stock'.tr(),
            icon: Icons.inventory,
          );
        }

        return _buildContent(items);
      },
    );
  }

  Widget _buildContent(List<LowStockItemModel> items) {
    final visibleCount = _showItems
        ? (items.length < _initialDisplayCount
            ? items.length
            : _initialDisplayCount)
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: 'low_stock'.tr(),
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
            itemBuilder: (context, index) => LowStockItemTile(
              item: items[index],
            ),
          ),
      ],
    );
  }
}
