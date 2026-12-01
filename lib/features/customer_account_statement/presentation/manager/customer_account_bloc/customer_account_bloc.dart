import '../../../../../core/utils/helper.dart';
import '../../../data/datasources/customer_statement_report_datasource.dart';
import '../../../data/models/customer_account_response_model.dart';
import 'customer_account_event.dart';
import '../../../../../core/bloc/event_transformers.dart';

class CustomerStatementReportBloc
    extends
        Bloc<
          CustomerStatementReportEvent,
          BaseState<List<CustomerAccountStatementResponseModel>>
        > {
  final CustomerStatementDataSource dataSource;

  CustomerStatementReportBloc({required this.dataSource})
    : super(const BaseState<List<CustomerAccountStatementResponseModel>>()) {
    on<LoadCustomerStatementReport>(
      _onLoadCustomerStatementReport,
      transformer: restartable(),
    );

    on<ClearCustomerStatementReport>(_onClearCustomerStatementReport);
  }

  Future<void> _onLoadCustomerStatementReport(
    LoadCustomerStatementReport event,
    Emitter<BaseState<List<CustomerAccountStatementResponseModel>>> emit,
  ) async {
    emit(state.copyWith(status: Status.loading, clearError: true));

    final result = await dataSource.getReport(event.request);

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: Status.failure,
            errorMessage: failure.message,
            failure: failure,
          ),
        );
      },
      (report) {
        emit(
          state.copyWith(
            status: Status.success,
            data: report,
            clearError: true,
          ),
        );
      },
    );
  }

  void _onClearCustomerStatementReport(
    ClearCustomerStatementReport event,
    Emitter<BaseState<List<CustomerAccountStatementResponseModel>>> emit,
  ) {
    emit(
      const BaseState<List<CustomerAccountStatementResponseModel>>(
        status: Status.initial,
      ),
    );
  }
}
