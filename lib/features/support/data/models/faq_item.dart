import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

enum FaqCategory { language, operation, integration, support, security }

class FaqItem extends Equatable {
  final String id;
  final String questionKey;
  final String answerKey;
  final FaqCategory category;

  const FaqItem({
    required this.id,
    required String question,
    required String answer,
    required this.category,
  }) : questionKey = question,
       answerKey = answer;

  String get question => questionKey.tr();

  String get answer => answerKey.tr();

  @override
  List<Object?> get props => [id, questionKey, answerKey, category];
}
