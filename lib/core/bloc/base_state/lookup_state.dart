part of "../paginated_bloc/paginated_bloc.dart";

class LookupState<T, K> extends BaseState<T> {
  final K? selected;
  final Set<K> selection;
  final bool allSelected;

  const LookupState({
    super.status,
    super.errorMessage,
    super.failure,
    super.items,
    super.lastUpdated,
    this.selected,
    this.selection = const {},
    this.allSelected = false,
  });

  @override
  LookupState<T, K> copyWith({
    Status? status,
    String? errorMessage,
    T? data,
    DateTime? lastUpdated,
    List<Map<String, dynamic>>? secondaryMetadata,
    List<T>? items,
    Failure? failure,
    Map<String, dynamic>? metadata,
    bool clearError = false,
    bool clearData = false,
    K? selected,
    Set<K>? selection,
    bool? allSelected,
    bool clearSelection = false,
  }) {
    return LookupState<T, K>(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      failure: clearError ? null : (failure ?? this.failure),
      items: items ?? this.items,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      selected: clearSelection ? null : (selected ?? this.selected),
      selection: clearSelection ? const {} : (selection ?? this.selection),
      allSelected: allSelected ?? this.allSelected,
    );
  }

  LookupState<T, K> loading() =>
      copyWith(status: Status.loading, clearError: true);

  LookupState<T, K> failed(Failure failure) => copyWith(
    status: Status.failure,
    errorMessage: failure.message,
    failure: failure,
  );

  LookupState<T, K> loaded(
    List<T> items, {
    bool keepSelection = false,
    K? selected,
    bool allSelected = false,
  }) {
    final base = copyWith(
      status: Status.success,
      items: items,
      clearError: true,
      lastUpdated: DateTime.now(),
      clearSelection: !keepSelection,
    );
    if (selected == null && !allSelected) return base;
    return base.copyWith(selected: selected, allSelected: allSelected);
  }

  LookupState<T, K> select(K key) =>
      copyWith(selected: key, selection: {key}, allSelected: false);

  T? selectedWhere(K? Function(T item) keyOf) {
    final key = selected;
    if (key == null) return null;
    for (final item in items) {
      if (keyOf(item) == key) return item;
    }
    return null;
  }

  @override
  List<Object?> get props => [...super.props, selected, selection, allSelected];
}
