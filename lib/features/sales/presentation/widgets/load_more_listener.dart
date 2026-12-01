part of '../../sales_imports.dart';

class LoadMoreListener extends StatelessWidget {
  final VoidCallback onLoadMore;
  final Widget child;
  final double threshold;

  const LoadMoreListener({
    super.key,
    required this.onLoadMore,
    required this.child,
    this.threshold = 300,
  });

  bool _onNotification(Notification notification) {
    final ScrollMetrics metrics;
    if (notification is ScrollUpdateNotification && notification.depth == 0) {
      metrics = notification.metrics;
    } else if (notification is ScrollMetricsNotification &&
        notification.depth == 0) {
      metrics = notification.metrics;
    } else {
      return false;
    }
    if (metrics.axis == Axis.vertical && metrics.extentAfter < threshold) {
      onLoadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<Notification>(
      onNotification: _onNotification,
      child: child,
    );
  }
}
