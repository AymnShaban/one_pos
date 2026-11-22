import 'package:easy_localization/easy_localization.dart';

import '../../../main/main_reports/shared/store/data/models/store_model.dart';

extension StoreDisplayName on StoreModel {
  String get displayName {
    final name = branchName.trim();
    if (name.isNotEmpty) return name;

    final arabicName = codeAndArabicName.trim();
    if (arabicName.isNotEmpty) return arabicName;

    return 'stock_taking.store_without_name'.tr();
  }

  String get displaySubtitle {
    final englishName = branchEName.trim();
    if (englishName.isNotEmpty) return englishName;

    return codeAndEnglishName.trim();
  }
}
