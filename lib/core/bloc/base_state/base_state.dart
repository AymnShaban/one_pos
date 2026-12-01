part of "../paginated_bloc/paginated_bloc.dart";

enum Status { initial, loading, success, failure, isLoadingMore, custom }

extension BaseStateX<T> on BaseState<T> {
  bool get isInitial => status == Status.initial;

  bool get isLoading => status == Status.loading;

  bool get isSuccess => status == Status.success;

  bool get isFailure => status == Status.failure;

  bool get isCustom => status == Status.custom;

  bool get isLoadingMore => status == Status.isLoadingMore;

  bool get isEmpty => isSuccess && items.isEmpty;

  bool get hasData => data != null;

  bool get hasLoadMoreError => isSuccess && failure != null && items.isNotEmpty;
}

class BaseState<T> extends Equatable {
  final Status status;
  final String? errorMessage;
  final Failure? failure;
  final T? data;
  final List<T> items;
  final DateTime? lastUpdated;
  final Map<String, dynamic> metadata;
  final List<Map<String, dynamic>> secondaryMetadata;

  const BaseState({
    this.status = Status.initial,
    this.errorMessage,
    this.data,
    this.lastUpdated,
    this.items = const [],
    this.failure,
    this.metadata = const {},
    this.secondaryMetadata = const [],
  });

  BaseState<T> copyWith({
    Status? status,
    String? errorMessage,
    T? data,
    DateTime? lastUpdated,
    List<Map<String, dynamic>>? secondaryMetadata,
    List<T>? items,
    Failure? failure,
    Map<String, dynamic>? metadata,
    bool clearError = false,
    bool clearData = false,
  }) {
    return BaseState<T>(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      data: clearData ? null : (data ?? this.data),
      items: items ?? this.items,
      secondaryMetadata: secondaryMetadata ?? this.secondaryMetadata,
      metadata: metadata ?? this.metadata,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      failure: clearError ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    errorMessage,
    data,
    items,
    metadata,
    secondaryMetadata,
    lastUpdated,
    failure,
  ];
}
