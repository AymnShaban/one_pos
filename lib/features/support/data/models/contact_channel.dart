import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

enum ContactType { whatsapp, phone, email }

class ContactChannel extends Equatable {
  final String id;
  final ContactType type;

  final String labelKey;

  final String value;

  final String display;

  const ContactChannel({
    required this.id,
    required this.type,
    required String label,
    required this.value,
    required this.display,
  }) : labelKey = label;

  String get label => labelKey.tr();

  @override
  List<Object?> get props => [id, type, labelKey, value, display];
}
