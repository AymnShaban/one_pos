import 'package:flutter/foundation.dart' show kDebugMode;
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:equatable/equatable.dart';
import 'package:one_pos/features/auth/presentation/screens/activation_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/localization/app_languages.dart';
import '../../core/utils/helper.dart';
import '../../core/di/services_imports.dart';
import '../../core/permissions/permissions.dart';
import '../../core/session/session_manager.dart';
import '../../core/widgets/custom_snack_bar.dart';
import '../../core/widgets/feedback/feedback.dart';
import '../../core/widgets/state_views/state_views.dart';
import '../auth/presentation/manager/activation_bloc/activation_bloc.dart';
import '../auth/data/datasources/auth_data_source.dart';
import '../auth/data/models/user_model.dart';
import '../support/presentation/screens/faq_screen.dart';
import '../support/presentation/screens/support_screen.dart';
import '../receipt_designer/presentation/screens/receipt_designer_screen.dart';
import '../document_printing/document_printing_imports.dart'
    show DocumentPrintSettingsScreen;
part 'presentation/widgets/settings_section.dart';
part 'presentation/widgets/settings_tile.dart';
part 'presentation/widgets/user_profile_card.dart';
part 'presentation/widgets/settings_language_sheet.dart';
part 'presentation/screens/settings_tab.dart';
part 'presentation/widgets/settings_body.dart';
part 'presentation/widgets/settings_app_footer.dart';
part 'presentation/widgets/settings_actions.dart';
part 'data/models/settings_model.dart';
part 'presentation/manager/settings_bloc/settings_bloc.dart';
part 'presentation/manager/settings_bloc/settings_event.dart';
