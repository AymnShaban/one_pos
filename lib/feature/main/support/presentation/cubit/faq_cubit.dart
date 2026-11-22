import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/contact_channel.dart';
import '../../domain/entities/faq_item.dart';
import '../../domain/repositories/support_repository.dart';
import 'faq_state.dart';

class FaqCubit extends Cubit<FaqState> {
  FaqCubit(this._repository) : super(const FaqState());

  final SupportRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: FaqStatus.loading));
    try {
      final results = await Future.wait([
        _repository.getFaqs(),
        _repository.getChannels(),
      ]);
      final items = results[0] as List<FaqItem>;
      final channels = (results[1] as List<ContactChannel>)
          .where((c) => c.type == ContactType.whatsapp)
          .toList();
      emit(state.copyWith(
        status: FaqStatus.loaded,
        items: items,
        quoteChannels: channels,
      ));
    } catch (_) {
      emit(state.copyWith(status: FaqStatus.failure));
    }
  }

  void search(String query) =>
      emit(state.copyWith(query: query, clearExpanded: true));

  void selectCategory(FaqCategory? category) => emit(state.copyWith(
        category: category,
        clearCategory: category == null,
        clearExpanded: true,
      ));

  void toggle(String id) => emit(state.expandedId == id
      ? state.copyWith(clearExpanded: true)
      : state.copyWith(expandedId: id));
}
