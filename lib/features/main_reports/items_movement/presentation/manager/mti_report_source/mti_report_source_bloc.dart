import '../../../items_movement_import.dart';

class MTIReportSourceBloc
    extends Bloc<MTIReportSourceEvent, MTIReportSourceState> {
  final ReportsLookupDataSource dataSource;

  MTIReportSourceBloc({required this.dataSource})
    : super(const MTIReportSourceState()) {
    on<LoadMTIReportSources>(_onLoadReportSources);
    on<SelectMTIReportSource>(_onSelectReportSource);
  }

  Future<void> _onLoadReportSources(
    LoadMTIReportSources event,
    Emitter<MTIReportSourceState> emit,
  ) async {
    emit(state.loading());

    final result = await dataSource.getMtiReportSources(
      forceRefresh: event.forceRefresh,
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(status: Status.failure, errorMessage: failure.message),
        );
      },
      (items) {
        emit(
          state.copyWith(
            status: Status.success,
            items: items,
            selection: const {},
            selected: null,
            clearError: true,
          ),
        );
      },
    );
  }

  void _onSelectReportSource(
    SelectMTIReportSource event,
    Emitter<MTIReportSourceState> emit,
  ) {
    final exists = state.items.any((item) => item.name == event.name);

    if (!exists) return;

    final selectedItems = {...state.selectedItems};

    if (selectedItems.contains(event.name)) {
      selectedItems.remove(event.name);
    } else {
      selectedItems.add(event.name);
    }

    emit(state.copyWith(selection: selectedItems, selected: event.name));
  }
}
