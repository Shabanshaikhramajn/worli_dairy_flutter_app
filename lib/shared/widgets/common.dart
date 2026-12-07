import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error/app_exception.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../bloc/async_cubit.dart';
import '../bloc/notice.dart';
import 'fx.dart';
import 'product_art.dart';
import 'shimmer_box.dart';

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// A message that is safe to show: translated for "no internet", the server's own text otherwise.
String errorText(BuildContext context, Object e) {
  if (e is AppException) {
    if (e.isNetwork) return context.tr('error.network');
    if (e.code == 'ADMIN_USES_WEB') return context.tr('error.adminUsesWeb');
    return e.message;
  }
  return context.tr('error.generic');
}

Future<bool> confirm(BuildContext context, {required String title, required String body, required String yes}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.tr('common.cancel'))),
        FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(96, 44)), onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
      ],
    ),
  );
  return r ?? false;
}

/// Shows a [Notice] (success text or a friendly error) as a snack bar.
void showNotice(BuildContext context, Notice n) => toast(context, n.isError ? errorText(context, n.error!) : n.text!);

/// Listens to a bloc and shows each new notice it emits as a snack bar. Wrap a screen with it and have the
/// bloc put a [Notice] in its state after a save: no screen needs to await anything or call setState.
class NoticeListener<B extends StateStreamable<S>, S> extends StatelessWidget {
  const NoticeListener({super.key, required this.pick, required this.child});
  final Notice? Function(S state) pick;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<B, S>(
        listenWhen: (prev, next) => pick(next) != null && pick(prev) != pick(next),
        listener: (context, state) => showNotice(context, pick(state)!),
        child: child,
      );
}

/// Loads something with a use case and shows a shimmer skeleton, then the content (or a retry button).
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.load, required this.builder, this.skeleton});
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final Widget? skeleton;

  @override
  Widget build(BuildContext context) => BlocProvider<AsyncCubit<T>>(
        create: (_) => AsyncCubit<T>(load)..load(),
        child: BlocBuilder<AsyncCubit<T>, AsyncState<T>>(
          builder: (context, state) => switch (state.status) {
            LoadStatus.loading => skeleton ?? const SkeletonList(),
            LoadStatus.error => ErrorView(message: errorText(context, state.error!), onRetry: () => context.read<AsyncCubit<T>>().load()),
            LoadStatus.data => builder(context, state.data as T),
          },
        ),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            IconTile(icon: Icons.cloud_off_rounded, color: context.colors.danger, size: 64),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            SizedBox(width: 180, child: OutlinedButton(onPressed: onRetry, child: Text(context.tr('common.retry')))),
          ]),
        ),
      );
}

enum BannerKind { info, warning, danger, success }

class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.text, this.kind = BannerKind.warning, this.icon});
  final String text;
  final BannerKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, defaultIcon) = switch (kind) {
      BannerKind.info => (c.infoSoft, c.info, Icons.info_outline_rounded),
      BannerKind.warning => (c.warningSoft, c.warning, Icons.schedule_rounded),
      BannerKind.danger => (c.dangerSoft, c.danger, Icons.warning_amber_rounded),
      BannerKind.success => (c.successSoft, c.success, Icons.check_circle_outline_rounded),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon ?? defaultIcon, color: fg, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w600, height: 1.35))),
      ]),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
        child: Row(children: [
          Expanded(child: Text(text, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
          if (trailing != null) trailing!,
        ]),
      );
}

/// A friendly empty state: an icon in a soft circle, a title and an optional hint.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle});
  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => FadeSlide(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(shape: BoxShape.circle, color: context.scheme.primary.withAlpha(24)),
              child: Icon(icon, size: 38, color: context.scheme.primary),
            ),
            const SizedBox(height: 14),
            Text(title, textAlign: TextAlign.center, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(subtitle!, textAlign: TextAlign.center, style: TextStyle(color: context.colors.muted))),
          ]),
        ),
      );
}

/// A +/- quantity control with an animated number.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 20});
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton.filledTonal(onPressed: value > min ? () => onChanged(value - 1) : null, icon: const Icon(Icons.remove_rounded)),
        SizedBox(
          width: 48,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: Text('$value', key: ValueKey(value), textAlign: TextAlign.center, style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          ),
        ),
        IconButton.filledTonal(onPressed: value < max ? () => onChanged(value + 1) : null, icon: const Icon(Icons.add_rounded)),
      ]);
}
