import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum LoadStatus { loading, data, error }

class AsyncState<T> extends Equatable {
  const AsyncState({this.status = LoadStatus.loading, this.data, this.error});
  final LoadStatus status;
  final T? data;
  final Object? error;

  @override
  List<Object?> get props => [status, data, error];
}

/// Loads one thing (a calendar month, the notifications, a ledger) and exposes loading / data / error.
/// [load] with `silent: true` refreshes in the background and keeps showing the old data meanwhile.
class AsyncCubit<T> extends Cubit<AsyncState<T>> {
  AsyncCubit(this._fetch) : super(const AsyncState());
  final Future<T> Function() _fetch;

  Future<void> load({bool silent = false}) async {
    if (!silent || state.data == null) emit(const AsyncState());
    try {
      final data = await _fetch();
      if (!isClosed) emit(AsyncState(status: LoadStatus.data, data: data));
    } catch (e) {
      if (!isClosed) emit(AsyncState(status: LoadStatus.error, error: e, data: state.data));
    }
  }
}
