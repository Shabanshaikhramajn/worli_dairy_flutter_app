import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/consumer_bloc.dart';

/// Pages and sheets are pushed on the Navigator, which sits above the screen that owns the [ConsumerBloc],
/// so the bloc is handed down explicitly.
Future<T?> openConsumerPage<T>(BuildContext context, Widget page) {
  final bloc = context.read<ConsumerBloc>();
  return Navigator.push<T>(context, MaterialPageRoute(builder: (_) => BlocProvider.value(value: bloc, child: page)));
}

Future<T?> openConsumerSheet<T>(BuildContext context, Widget sheet) {
  final bloc = context.read<ConsumerBloc>();
  return showModalBottomSheet<T>(context: context, isScrollControlled: true, builder: (_) => BlocProvider.value(value: bloc, child: sheet));
}
