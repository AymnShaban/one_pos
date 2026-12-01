import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../core/utils/helper.dart';
import '../../../core/widgets/report/report_widgets.dart';
import '../../../core/widgets/state_views/state_views.dart';
import '../shared/presentation/widgets/report_date_range_fields.dart';
import '../shared/presentation/widgets/report_multi_select_list.dart';
import '../shared/data/datasources/reports_data_source.dart';
import '../shared/data/datasources/reports_lookup_data_source.dart';
import '../../invoice_setup/invoice_setup_imports.dart'
    show SalesBranchBloc, BranchModel, LoadBranches;
import 'package:one_pos/core/widgets/feedback/feedback.dart';
import '../../../core/bloc/event_transformers.dart';
import '../../../core/localization/app_languages.dart';
import '../../document_printing/document_printing_imports.dart';
import '../../receipt_designer/data/datasources/receipt_template_store.dart';

import '../shared/lookups/data/models/delegate_model.dart';
export '../shared/lookups/data/models/delegate_model.dart';

part 'data/models/sales_movements_report_request.dart';
part 'data/models/sales_movements_report_response.dart';

part 'presentation/manager/live_sales_report_bloc/live_sales_report_bloc.dart';
part 'presentation/manager/live_sales_report_bloc/live_sales_report_event.dart';
part 'presentation/manager/delegate_bloc/delegate_bloc.dart';
part 'presentation/manager/delegate_bloc/delegate_event.dart';

part 'presentation/screens/live_sales_report_screen.dart';

part 'presentation/widgets/live_sales_common_widgets.dart';
part 'presentation/widgets/live_sales_selection_cards.dart';
part 'presentation/widgets/live_sales_filter_cards.dart';
part 'presentation/widgets/live_sales_results_section.dart';
part 'presentation/widgets/live_sales_summary_cards.dart';
part 'presentation/widgets/live_sales_report_page_card.dart';
part 'presentation/widgets/live_sales_rows_table.dart';
part 'presentation/printing/live_sales_document_data.dart';
part 'presentation/printing/live_sales_document.dart';
part 'presentation/printing/live_sales_print_job.dart';
