import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/support_data_source.dart';
import 'support_event.dart';
import 'support_state.dart';

export 'support_event.dart';
export 'support_state.dart';

class SupportBloc extends Bloc<SupportEvent, SupportState> {
  SupportBloc(this._dataSource) : super(const SupportState()) {
    on<SupportLoadRequested>(_onLoad);
  }

  final SupportDataSource _dataSource;

  Future<void> _onLoad(
    SupportLoadRequested event,
    Emitter<SupportState> emit,
  ) async {
    emit(state.copyWith(status: SupportStatus.loading));
    try {
      final channels = await _dataSource.getChannels();
      emit(state.copyWith(status: SupportStatus.loaded, channels: channels));
    } catch (_) {
      emit(state.copyWith(status: SupportStatus.failure));
    }
  }
}
