import 'package:equatable/equatable.dart';

/// A one-off message a bloc wants the screen to show (a snack bar). Every notice gets a new [id], so two
/// identical messages in a row are still two different states and both get shown.
class Notice extends Equatable {
  Notice.success(String this.text)
      : id = _next++,
        error = null;
  Notice.failure(Object this.error)
      : id = _next++,
        text = null;

  static int _next = 0;
  final int id;
  final String? text;
  final Object? error;

  bool get isError => error != null;

  @override
  List<Object?> get props => [id];
}
