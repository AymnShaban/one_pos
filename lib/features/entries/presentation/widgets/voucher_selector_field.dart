import '../../../../core/widgets/filters/filter_field.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../../entries_imports.dart';
import 'voucher_form_elements.dart';

class VoucherSelectorField extends StatelessWidget {
  const VoucherSelectorField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.icon,
    required this.options,
    required this.onChanged,
    required this.onClear,
    this.value,
    this.isSelected = false,
    this.isRequired = false,
    this.isLoading = false,
    this.emptyMessage,
    this.boxedEmptyMessage = false,
    this.enableSearch = true,
    this.searchHint,
    this.validationMessage,
  });

  final String label;
  final String placeholder;
  final IconData icon;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  final VoidCallback onClear;
  final String? value;
  final bool isSelected;
  final bool isRequired;
  final bool isLoading;
  final String? emptyMessage;
  final bool boxedEmptyMessage;
  final bool enableSearch;
  final String? searchHint;
  final String? validationMessage;

  @override
  Widget build(BuildContext context) {
    return VoucherLabeledField(
      label: label,
      isRequired: isRequired,
      validationMessage: validationMessage,
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (isLoading) return const AppLoadingField();
    if (options.isEmpty && emptyMessage != null) {
      return VoucherEmptyHint(message: emptyMessage!, boxed: boxedEmptyMessage);
    }
    return FilterField(
      label: label,
      value: value,
      placeholder: placeholder,
      isSelected: isSelected,
      icon: icon,
      options: options,
      enableSearch: enableSearch,
      searchHint: searchHint,
      onChanged: onChanged,
      onClear: onClear,
    );
  }
}
