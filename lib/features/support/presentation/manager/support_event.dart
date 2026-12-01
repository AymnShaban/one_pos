import 'package:equatable/equatable.dart';

sealed class SupportEvent extends Equatable {
  const SupportEvent();

  @override
  List<Object?> get props => [];
}

final class SupportLoadRequested extends SupportEvent {
  const SupportLoadRequested();
}
