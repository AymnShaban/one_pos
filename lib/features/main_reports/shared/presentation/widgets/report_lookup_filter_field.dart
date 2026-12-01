import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/widgets/filters/filter_field.dart';
import 'package:one_pos/core/widgets/state_views/state_views.dart';

class ReportLookupFilterField<T> extends StatelessWidget {
  const ReportLookupFilterField({
    super.key,
    required this.items,
    required this.nameOf,
    required this.selected,
    required this.label,
    required this.placeholder,
    required this.searchHint,
    required this.icon,
    required this.onSelected,
    required this.onClear,
  });

  final List<T> items;
  final String Function(T item) nameOf;
  final T? selected;
  final String label;
  final String placeholder;
  final String searchHint;
  final IconData icon;
  final ValueChanged<T> onSelected;
  final VoidCallback onClear;

  void _handleChanged(String? value) {
    if (value == null) return;
    final match = items.firstWhere(
      (item) => nameOf(item) == value,
      orElse: () => items.first,
    );
    onSelected(match);
  }

  @override
  Widget build(BuildContext context) {
    final current = selected;
    return FilterField(
      label: label,
      value: current == null ? null : nameOf(current),
      placeholder: placeholder,
      isSelected: current != null,
      icon: icon,
      options: items.map(nameOf).toList(growable: false),
      enableSearch: true,
      searchHint: searchHint,
      onChanged: _handleChanged,
      onClear: current != null ? onClear : null,
    );
  }
}

class ReportLookupStateSwitcher extends StatelessWidget {
  const ReportLookupStateSwitcher({
    super.key,
    required this.status,
    required this.errorMessage,
    required this.onRetry,
    required this.builder,
  });

  final Status status;
  final String errorMessage;
  final VoidCallback onRetry;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    if (status == Status.loading) return const AppLoadingField();
    if (status == Status.failure) {
      return AppErrorField(message: errorMessage, onRetry: onRetry);
    }
    return builder(context);
  }
}
