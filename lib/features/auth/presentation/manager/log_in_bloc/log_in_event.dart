import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

class LoginSubmitted extends LoginEvent {
  final String phone;
  final String password;

  final bool rememberMe;

  const LoginSubmitted({
    required this.phone,
    required this.password,
    required this.rememberMe,
  });

  @override
  List<Object?> get props => [phone, password, rememberMe];
}
