import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import '../../core/constants/end_points.dart';
import '../../core/permissions/permission_guards.dart' show guardedPrice;
import '../../core/utils/helper.dart';
import '../../core/widgets/under_construction_screen.dart';
import '../../core/bloc/pagination_helper.dart';
import '../../core/models/pagination_params.dart';
import '../home/presentation/widgets/home_app_bar.dart';
import '../../core/bloc/event_transformers.dart';

part 'presentation/manager/invoices_bloc/invoices_bloc.dart';
part 'presentation/manager/invoices_bloc/invoices_event.dart';
part 'data/models/invoice_model.dart';
part 'presentation/screens/invoices_tab.dart';
part 'presentation/widgets/invoice_card.dart';
part 'presentation/widgets/invoice_filter_bar.dart';
part 'presentation/widgets/invoice_stats_row.dart';
part 'data/datasources/invoices_data_source.dart';
