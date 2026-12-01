import 'package:easy_localization/easy_localization.dart';

class PriceTypeModel {
  final int id;
  final String name;
  final int? number;

  const PriceTypeModel({required this.id, required this.name, this.number});

  String get label =>
      number == null ? name.tr() : 'price_type.numbered'.tr(args: ['$number']);
}
