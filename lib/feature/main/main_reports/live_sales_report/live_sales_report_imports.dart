import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/helper/helper.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../shared/data/reports_data_source.dart';
import '../shared/data/reports_lookup_data_source.dart';
import '../../invoice_setup/invoice_setup_imports.dart'
    show BranchBloc, BranchModel, LoadBranches;
import 'package:one_pos/core/widgets/feedback/feedback.dart';

// Models
part 'models/sales_movements_report_request.dart';
part 'models/sales_movements_report_response.dart';
part 'models/delegate_model.dart';


// Bloc
part 'manager/live_sales_report_bloc/live_sales_report_bloc.dart';
part 'manager/live_sales_report_bloc/live_sales_report_event.dart';
part 'manager/delegate_bloc/delegate_bloc.dart';
part 'manager/delegate_bloc/delegate_event.dart';

// Screens
part 'presentation/screens/live_sales_report_screen.dart';

// Widgets
part 'presentation/widgets/live_sales_common_widgets.dart';
part 'presentation/widgets/live_sales_selection_cards.dart';
part 'presentation/widgets/live_sales_filter_cards.dart';
part 'presentation/widgets/live_sales_results_section.dart';
part 'presentation/widgets/live_sales_summary_cards.dart';
part 'presentation/widgets/live_sales_report_page_card.dart';
part 'presentation/widgets/live_sales_rows_table.dart';
