import 'package:equatable/equatable.dart';

enum ContactType { whatsapp, phone, email }

class ContactChannel extends Equatable {
  final String id;
  final ContactType type;

  /// Country (Kuwait / Egypt) for phone & WhatsApp, or purpose for email.
  final String label;

  /// Raw value: E.164 number (+965...) or an email address.
  final String value;

  /// Pretty value shown in the UI.
  final String display;

  const ContactChannel({
    required this.id,
    required this.type,
    required this.label,
    required this.value,
    required this.display,
  });

  @override
  List<Object?> get props => [id, type, label, value, display];
}
