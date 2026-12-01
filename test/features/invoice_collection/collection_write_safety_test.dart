import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/invoice_collection/invoice_collection_imports.dart';

class _Request extends Fake implements CollectionRequestModel {
  _Request([this.missingRequiredKey]);

  @override
  final String? missingRequiredKey;
}

class _Voucher extends Fake implements VoucherResponseModel {}

class _Ds implements InvoiceCollectionDataSource {
  _Ds(this.result);
  final Future<Either<Failure, VoucherResponseModel>> Function() result;
  int adds = 0;
  int edits = 0;

  @override
  Future<Either<Failure, VoucherResponseModel>> addCollection(
    CollectionRequestModel request,
  ) {
    adds++;
    return result();
  }

  @override
  Future<Either<Failure, VoucherResponseModel>> editCollection(
    CollectionRequestModel request,
  ) {
    edits++;
    return result();
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<InvoiceCollectionState> _settle(InvoiceCollectionBloc b) =>
    b.stream.firstWhere(
      (s) =>
          s.submitStatus == Status.success || s.submitStatus == Status.failure,
    );

void main() {
  test('a double tap on "save receipt" sends ONE voucher', () async {
    final gate = Completer<Either<Failure, VoucherResponseModel>>();
    final ds = _Ds(() => gate.future);
    final bloc = InvoiceCollectionBloc(dataSource: ds);
    final done = _settle(bloc);
    bloc.add(SubmitCollection(_Request()));
    bloc.add(SubmitCollection(_Request()));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    gate.complete(Right(_Voucher()));
    await done;
    expect(ds.adds, 1);
    await bloc.close();
  });

  test('a double tap on "edit receipt" sends ONE update', () async {
    final gate = Completer<Either<Failure, VoucherResponseModel>>();
    final ds = _Ds(() => gate.future);
    final bloc = InvoiceCollectionBloc(dataSource: ds);
    final done = _settle(bloc);
    bloc.add(EditCollection(_Request()));
    bloc.add(EditCollection(_Request()));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    gate.complete(Right(_Voucher()));
    await done;
    expect(ds.edits, 1);
    await bloc.close();
  });

  test(
    'no server answer after sending is reported as "result unknown"',
    () async {
      final ds = _Ds(
        () async => Left(ResponseTimeOutFailure(message: 'receive timeout')),
      );
      final bloc = InvoiceCollectionBloc(dataSource: ds);
      final done = _settle(bloc);
      bloc.add(SubmitCollection(_Request()));
      final state = await done;
      expect(state.errorMessage, WriteOutcome.unknownResultKey);
      await bloc.close();
    },
  );

  test('a refusal before sending keeps its own message', () async {
    final ds = _Ds(
      () async => Left(NetworkFailure(message: 'connection_failed')),
    );
    final bloc = InvoiceCollectionBloc(dataSource: ds);
    final done = _settle(bloc);
    bloc.add(SubmitCollection(_Request()));
    final state = await done;
    expect(state.errorMessage, 'connection_failed');
    await bloc.close();
  });

  for (final key in const [
    'invoice_collection.select_branch',
    'invoice_collection.select_customer',
    'invoice_collection.select_payment_method',
  ]) {
    test('an incomplete receipt ($key) is never sent', () async {
      final ds = _Ds(() async => Right(_Voucher()));
      final bloc = InvoiceCollectionBloc(dataSource: ds);
      final done = _settle(bloc);
      bloc.add(SubmitCollection(_Request(key)));
      final state = await done;
      expect(state.errorMessage, key);
      expect(ds.adds, 0);
      await bloc.close();
    });
  }

  test('required fields are derived from the real request', () {
    CollectionRequestModel req({int branch = 1, num ac = 5, int pw = 1}) =>
        CollectionRequestModel(
          branchId: branch,
          creationDateTime: '2026-11-30',
          codePw: pw,
          currencyId: 1,
          currencyRate: 1,
          voucherValue: '1',
          checkNumber: '0',
          checkDueDate: '',
          notes: '',
          voucherType: 0,
          invoiceId: 0,
          invoiceNo: 0,
          acId: ac,
          agreementNo: 0,
          keyNet: 0,
        );
    expect(req().missingRequiredKey, isNull);
    expect(
      req(branch: 0).missingRequiredKey,
      'invoice_collection.select_branch',
    );
    expect(req(ac: 0).missingRequiredKey, 'invoice_collection.select_customer');
    expect(
      req(pw: 0).missingRequiredKey,
      'invoice_collection.select_payment_method',
    );
  });
}
