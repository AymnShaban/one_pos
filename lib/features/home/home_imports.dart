import 'dart:math' as math;
import 'dart:ui' as ui;

import '../../core/responsive/capped_screen_size.dart';
import '../../core/utils/money_format.dart' show formatAmount, ltrIsolate;
import '../../core/theme/app_system_ui.dart';
import 'package:flutter/services.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:one_pos/features/basket/basket_imports.dart' hide PayWaysBloc;
import 'package:one_pos/features/home/presentation/widgets/daily_operation_card.dart';
import 'package:one_pos/features/home/presentation/widgets/home_section_card.dart';
import 'package:one_pos/features/home/presentation/widgets/home_section_chip.dart';

import 'package:one_pos/features/settings/settings_imports.dart';
import 'package:one_pos/features/main_reports/invoices_profit/invoice_profit_imports.dart'
    hide LoadCurrencies;

import '../../core/responsive/app_responsive.dart';
import '../../core/widgets/refresh/bouncing_ball_refresh_indicator.dart';

import '../stock_taking/presentation/manager/invoice_bloc/invoice_bloc.dart';
import '../stock_taking/presentation/screens/home_screen.dart'
    show BarrenStockTakingScreen;

import '../employee_affairs/presentation/screens/employee_affairs_screen.dart';
import '../entries/entries_imports.dart';

import '../customer_account_statement/presentation/screens/customer_account_statement_screen.dart'
    show ClientStatementScreen;
import '../invoice_setup/invoice_setup_imports.dart';
import '../main_reports/branch_profit_report/branch_profit_import.dart';
import '../main_reports/expense_analysis/expense_analysis_imports.dart';

import '../main_reports/item_movement_balance/presentation/screens/item_movement_balance_screen.dart';
import '../main_reports/item_profit_report/presentation/screens/item_profit_filters_screen.dart';
import '../main_reports/items_movement/presentation/screens/items_movement_report_screen.dart';
import '../main_reports/live_sales_report/live_sales_report_imports.dart'
    show LiveSalesReportScreen;
import '../main_reports/receipts_and_payments_movement_report/presentation/manager/delivered_to_bloc/delivered_to_bloc.dart';
import '../main_reports/receipts_and_payments_movement_report/presentation/manager/received_from_bloc/received_from_bloc.dart';
import '../main_reports/receipts_and_payments_movement_report/presentation/manager/vouchers_report_bloc/vouchers_bloc.dart';
import '../main_reports/receipts_and_payments_movement_report/presentation/screens/receipts_and_payments_movement_report_filters_screen.dart'
    hide LoadCurrencies;
import '../main_reports/revenue_analysis/revenue_analysis_import.dart';
import '../sales/sales_imports.dart';

import 'presentation/manager/home_bloc/reports_visibility_event.dart';
import 'presentation/manager/today_bills_bloc/daily_operation_bloc.dart';
import 'presentation/manager/today_bills_bloc/daily_operation_event.dart';
import 'data/models/daily_operation_model.dart';
import '../../core/firebase/firebase_bootstrap.dart';
import '../../core/permissions/permission_service.dart';
import '../ai_assistant/data/datasources/assistant_media_source.dart';
import '../ai_assistant/data/engine/assistant_session_factory.dart';
import '../ai_assistant/data/models/assistant_availability.dart';
import '../ai_assistant/presentation/manager/assistant_app_actions.dart'
    show AssistantNavigationTargets;
import '../ai_assistant/presentation/widgets/assistant_entry_button.dart';
part 'data/models/home_stats_model.dart';
part 'data/models/dashboard_balances_model.dart';

part 'data/datasources/dashboard_data_source.dart';
part 'data/datasources/daily_operation_datasource.dart';

part 'presentation/manager/home_bloc/home_bloc.dart';
part 'presentation/manager/home_bloc/home_event.dart';

part 'presentation/manager/bottom_nav_bloc/bottom_nav_bloc.dart';
part 'presentation/manager/bottom_nav_bloc/bottom_nav_event.dart';
part 'presentation/manager/bottom_nav_bloc/bottom_nav_states.dart';

part 'data/models/low_stock_item_model.dart';
part 'data/models/top_selling_item_model.dart';

part 'data/datasources/low_stock_datasource.dart';
part 'data/datasources/top_selling_datasource.dart';
part 'presentation/screens/home_tab.dart';
part 'presentation/screens/main_screen.dart';

part 'presentation/manager/low_stock_bloc/low_stock_bloc.dart';
part 'presentation/manager/low_stock_bloc/low_stock_event.dart';

part 'presentation/manager/top_selling_bloc/top_selling_bloc.dart';
part 'presentation/manager/top_selling_bloc/top_selling_event.dart';

part 'presentation/widgets/low_stock_widget.dart';
part 'presentation/widgets/top_selling_widget.dart';
part 'presentation/widgets/home_collapsible_list.dart';
part 'presentation/widgets/low_stock_item_tile.dart';
part 'presentation/widgets/top_selling_item_tile.dart';
part 'presentation/widgets/home_stats_header.dart';
part 'presentation/widgets/home_report_entries.dart';
part 'presentation/widgets/home_report_card.dart';
part 'presentation/widgets/home_reports_section.dart';
part 'presentation/widgets/home_charts_section.dart';
part 'presentation/widgets/home_weekly_sales_data.dart';
part 'presentation/widgets/home_weekly_sales_card.dart';
part 'presentation/widgets/home_weekly_sales_chart.dart';
part 'presentation/widgets/home_weekly_sales_bar.dart';
