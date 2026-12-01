import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/support_data_source.dart';
import '../../data/models/contact_channel.dart';
import 'faq_event.dart';
import 'faq_state.dart';

export 'faq_event.dart';
export 'faq_state.dart';

class FaqBloc extends Bloc<FaqEvent, FaqState> {
  FaqBloc(this._dataSource) : super(const FaqState()) {
    on<FaqLoadRequested>(_onLoad);
    on<FaqSearchChanged>(_onSearch);
    on<FaqCategorySelected>(_onCategory);
    on<FaqItemToggled>(_onToggle);
  }

  final SupportDataSource _dataSource;

  Future<void> _onLoad(FaqLoadRequested event, Emitter<FaqState> emit) async {
    emit(state.copyWith(status: FaqStatus.loading));
    try {
      final items = await _dataSource.getFaqs();
      final channels = await _dataSource.getChannels();
      emit(
        state.copyWith(
          status: FaqStatus.loaded,
          items: items,
          quoteChannels: channels
              .where((c) => c.type == ContactType.whatsapp)
              .toList(),
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: FaqStatus.failure));
    }
  }

  void _onSearch(FaqSearchChanged event, Emitter<FaqState> emit) =>
      emit(state.copyWith(query: event.query, clearExpanded: true));

  void _onCategory(FaqCategorySelected event, Emitter<FaqState> emit) => emit(
    state.copyWith(
      category: event.category,
      clearCategory: event.category == null,
      clearExpanded: true,
    ),
  );

  void _onToggle(FaqItemToggled event, Emitter<FaqState> emit) => emit(
    state.expandedId == event.id
        ? state.copyWith(clearExpanded: true)
        : state.copyWith(expandedId: event.id),
  );
}
