import 'package:flutter_bloc/flutter_bloc.dart';

/// Which tab is selected.
class IndexCubit extends Cubit<int> {
  IndexCubit([super.initial = 0]);
  void select(int index) => emit(index);
}

/// The month shown by the calendar and the statement.
class MonthCubit extends Cubit<DateTime> {
  MonthCubit(super.initial);
  void shift(int by) => emit(DateTime.utc(state.year, state.month + by, 1));
}
