import 'package:flutter/foundation.dart' show kDebugMode;
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:equatable/equatable.dart';
import 'package:one_pos/feature/auth/presentation/screens/activation_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
// import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/helper/helper.dart';
import '../../../core/services/service_locator/services_imports.dart';
import '../../../core/permissions/permissions.dart';
import '../../../core/session/session_manager.dart';
import '../../../core/widgets/custom_snack_bar.dart';
import '../../../core/widgets/feedback/feedback.dart';
import '../../auth/bloc/activation_bloc/activation_bloc.dart';
import '../../auth/data_source/auth_data_source.dart';
import '../../auth/models/user_model.dart';
import '../support/presentation/screens/faq_screen.dart';
import '../support/presentation/screens/support_screen.dart';
import '../receipt_designer/presentation/receipt_designer_screen.dart';
part 'presentation/widgets/settings_section.dart';
part 'presentation/widgets/settings_tile.dart';
part 'presentation/widgets/user_profile_card.dart';
part 'presentation/widgets/settings_language_sheet.dart';
part 'presentation/screens/settings_tab.dart';
part 'models/settings_model.dart';
part 'manager/settings_bloc/settings_bloc.dart';
part 'manager/settings_bloc/settings_event.dart';
