part of '../../../basket_imports.dart';

class BasketBloc extends Bloc<BasketEvent, BaseState<ItemModel>> {
  final BasketDataSource _basketDataSource;
  final DeleteBasketDataSource _deleteBasketDataSource;

  final BasketPricingPolicy Function() _pricingPolicy;

  BasketBloc({
    required BasketDataSource basketDataSource,
    required DeleteBasketDataSource deleteBasketDataSource,
    BasketPricingPolicy Function()? pricingPolicy,
  }) : _basketDataSource = basketDataSource,
       _deleteBasketDataSource = deleteBasketDataSource,
       _pricingPolicy = pricingPolicy ?? BasketPricingPolicy.current,
       super(const BaseState<ItemModel>()) {
    on<FetchBasketItems>(_onFetchBasketItems, transformer: restartable());
    on<DeleteBasketItem>(_onDeleteBasketItem);
    on<RemoveBasketLine>(_onRemoveBasketLine);
    on<ClearBasket>(_onClearBasket);
    on<EditBasketItem>(_onEditBasketItem);
  }

  Future<void> _onEditBasketItem(
    EditBasketItem event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    bool sameLine(ItemModel it) =>
        it.productId == event.item.productId &&
        it.barCode == event.item.barCode &&
        (it.unitValue ?? 1) == (event.item.unitValue ?? 1);

    final before = state.items.where(sameLine).firstOrNull;
    if (before != null && !_pricingPolicy().allowsEdit(before, event.item)) {
      emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: 'pricing_not_allowed',
          metadata: {
            'action': 'edit_denied',
            'productId': event.item.productId,
          },
        ),
      );
      return;
    }

    await _basketDataSource.updateBasketItem(event.item);

    final updatedItems = state.items
        .map((it) => sameLine(it) ? event.item : it)
        .toList();

    emit(
      state.copyWith(
        status: Status.success,
        items: updatedItems,
        metadata: {'action': 'edit', 'productId': event.item.productId},
      ),
    );
  }

  Future<void> _onFetchBasketItems(
    FetchBasketItems event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    emit(state.copyWith(status: Status.loading, metadata: {'action': 'fetch'}));

    final result = await _basketDataSource.getBasketItems();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
          metadata: {'action': 'fetch'},
        ),
      ),
      (items) {
        if (kDebugMode) {
          debugPrint("items for basket ${items.map((e) => e.toJson())}");
        }
        emit(
          state.copyWith(
            status: Status.success,
            items: items,
            metadata: {'action': 'fetch'},
          ),
        );
      },
    );
  }

  Future<void> _onDeleteBasketItem(
    DeleteBasketItem event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    emit(
      state.copyWith(
        status: Status.loading,
        metadata: {'action': 'delete', 'productId': event.productId},
      ),
    );

    final result = await _deleteBasketDataSource.deleteBasketItem(
      event.productId,
      event.productBarcode,
      unitValue: event.unitValue,
      matchUnit: event.matchUnit,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
          metadata: {'action': 'delete', 'productId': event.productId},
        ),
      ),
      (_) {
        final currentItems = state.items;
        bool sameLine(ItemModel item) =>
            item.productId == event.productId &&
            item.barCode == event.productBarcode &&
            (!event.matchUnit ||
                (item.unitValue ?? 1) == (event.unitValue ?? 1));
        final index = currentItems.indexWhere(sameLine);
        if (index >= 0) {
          final currentQuantity = currentItems[index].salesQuantity;
          final newQuantity = (currentQuantity - 1).clamp(0, 100);
          if (newQuantity == 0) {
            emit(
              state.copyWith(
                status: Status.success,
                items: currentItems.where((item) => !sameLine(item)).toList(),
                metadata: {'action': 'delete', 'productId': event.productId},
              ),
            );
          } else {
            final updatedItems = List<ItemModel>.from(currentItems);
            updatedItems[index] = updatedItems[index].copyWith(
              salesQuantity: newQuantity,
            );
            emit(
              state.copyWith(
                status: Status.success,
                items: updatedItems,
                metadata: {'action': 'delete', 'productId': event.productId},
              ),
            );
          }
        }
      },
    );
  }

  Future<void> _onRemoveBasketLine(
    RemoveBasketLine event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    bool sameLine(ItemModel it) =>
        it.productId == event.item.productId &&
        it.barCode == event.item.barCode &&
        (it.unitValue ?? 1) == (event.item.unitValue ?? 1);

    final index = state.items.indexWhere(sameLine);
    if (index < 0) return;
    final removed = state.items[index];
    final metadata = {
      'action': 'remove_line',
      'productId': event.item.productId,
    };
    emit(
      state.copyWith(
        status: Status.success,
        items: state.items.where((it) => !sameLine(it)).toList(),
        metadata: metadata,
      ),
    );

    final result = await _deleteBasketDataSource.removeBasketLine(removed);

    result.fold(
      (failure) {
        final restored = state.items.where((it) => !sameLine(it)).toList();
        restored.insert(index.clamp(0, restored.length), removed);
        emit(
          state.copyWith(
            status: Status.failure,
            failure: failure,
            errorMessage: failure.message,
            items: restored,
            metadata: metadata,
          ),
        );
      },
      (_) => emit(
        state.copyWith(
          status: Status.success,
          items: state.items.where((it) => !sameLine(it)).toList(),
          metadata: metadata,
        ),
      ),
    );
  }

  Future<void> _onClearBasket(
    ClearBasket event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    await _deleteBasketDataSource.clearBasket();
    emit(const BaseState());
  }
}
