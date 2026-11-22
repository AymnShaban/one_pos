import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/support_repository.dart';
import 'support_state.dart';

class SupportCubit extends Cubit<SupportState> {
  SupportCubit(this._repository) : super(const SupportState());

  final SupportRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: SupportStatus.loading));
    try {
      final channels = await _repository.getChannels();
      emit(state.copyWith(status: SupportStatus.loaded, channels: channels));
    } catch (_) {
      emit(state.copyWith(status: SupportStatus.failure));
    }
  }
}
