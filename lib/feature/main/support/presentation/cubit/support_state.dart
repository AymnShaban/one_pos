import 'package:equatable/equatable.dart';

import '../../domain/entities/contact_channel.dart';

enum SupportStatus { loading, loaded, failure }

class SupportState extends Equatable {
  final SupportStatus status;
  final List<ContactChannel> channels;

  const SupportState({
    this.status = SupportStatus.loading,
    this.channels = const [],
  });

  List<ContactChannel> byType(ContactType type) =>
      channels.where((c) => c.type == type).toList();

  SupportState copyWith({SupportStatus? status, List<ContactChannel>? channels}) =>
      SupportState(
        status: status ?? this.status,
        channels: channels ?? this.channels,
      );

  @override
  List<Object?> get props => [status, channels];
}
