import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../core/constants/end_points.dart';
import '../../core/utils/numeric_input.dart';
import '../../core/utils/helper.dart';
import '../../core/widgets/custom_snack_bar.dart';
import '../../core/widgets/feedback/app_dialog.dart';
import '../../core/widgets/state_views/state_views.dart';
import '../basket/basket_imports.dart'
    show CustomerAccountModel, CustomerSearchDialog;
import '../invoice_setup/invoice_setup_imports.dart'
    show SalesBranchBloc, BranchModel, LoadBranches, SelectBranchById;
import '../../core/bloc/event_transformers.dart';

part 'data/models/bond_type_model.dart';
part 'data/models/voucher_response_model.dart';
part 'data/models/collection_request_model.dart';
part 'data/models/collection_invoice_row_model.dart';

part 'data/datasources/invoice_collection_data_source.dart';

part 'presentation/manager/invoice_collection_bloc/invoice_collection_bloc.dart';
part 'presentation/manager/invoice_collection_bloc/invoice_collection_event.dart';
part 'presentation/manager/invoice_collection_bloc/invoice_collection_states.dart';
part 'presentation/manager/invoice_search_bloc/invoice_search_bloc.dart';
part 'presentation/manager/invoice_search_bloc/invoice_search_event.dart';

part 'presentation/screens/invoice_collection_screen.dart';
part 'presentation/screens/invoice_picker_screen.dart';
part 'presentation/widgets/collection_mobile_layout.dart';
part 'presentation/widgets/collection/collection_form_fields.dart';
part 'presentation/widgets/collection/collection_date_button.dart';
part 'presentation/widgets/collection/collection_pickers.dart';
part 'presentation/widgets/collection/collection_setup_fields.dart';
part 'presentation/widgets/collection/collection_header_section.dart';
part 'presentation/widgets/collection/collection_details_section.dart';
part 'presentation/widgets/collection/collection_form_buttons.dart';
