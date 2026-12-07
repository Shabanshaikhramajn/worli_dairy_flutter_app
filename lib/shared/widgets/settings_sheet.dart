import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/locale_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_cubit.dart';
import 'product_art.dart';

/// Language and appearance. Used from the login screen, the home header and the More tab.
Future<void> showSettingsSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _SettingsSheet(),
    );

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final locale = context.read<LocaleCubit>();
    final theme = context.read<ThemeCubit>();
    final mode = context.watch<ThemeCubit>().state;
    final code = context.watch<LocaleCubit>().state.languageCode;
    final colors = context.colors;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(gradient: brandGradient(), borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.tune_rounded, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Text(context.tr('settings.title'), style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 24),
          _Label(icon: Icons.translate_rounded, text: context.tr('settings.language')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _Choice(selected: code == 'en', onTap: () => locale.set(const Locale('en')), badge: 'Aa', title: 'English')),
            const SizedBox(width: 12),
            Expanded(child: _Choice(selected: code == 'hi', onTap: () => locale.set(const Locale('hi')), badge: 'अ', title: 'हिन्दी')),
          ]),
          const SizedBox(height: 24),
          _Label(icon: Icons.palette_outlined, text: context.tr('settings.appearance')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _Choice(selected: mode == ThemeMode.system, onTap: () => theme.set(ThemeMode.system), icon: Icons.brightness_auto_rounded, title: context.tr('settings.system'), preview: const _ThemePreview.split())),
            const SizedBox(width: 10),
            Expanded(child: _Choice(selected: mode == ThemeMode.light, onTap: () => theme.set(ThemeMode.light), icon: Icons.light_mode_rounded, title: context.tr('settings.light'), preview: const _ThemePreview(dark: false))),
            const SizedBox(width: 10),
            Expanded(child: _Choice(selected: mode == ThemeMode.dark, onTap: () => theme.set(ThemeMode.dark), icon: Icons.dark_mode_rounded, title: context.tr('settings.dark'), preview: const _ThemePreview(dark: true))),
          ]),
          const SizedBox(height: 4),
          Divider(color: colors.border, height: 28),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(120, 48)), onPressed: () => Navigator.pop(context), child: Text(context.tr('settings.done'))),
          ),
        ]),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 20, color: context.colors.muted),
        const SizedBox(width: 8),
        Text(text, style: context.text.titleSmall?.copyWith(color: context.colors.muted, fontWeight: FontWeight.w700)),
      ]);
}

/// A big tappable option card. The chosen one gets a coloured border, a tinted fill and a check badge.
class _Choice extends StatelessWidget {
  const _Choice({required this.selected, required this.onTap, required this.title, this.icon, this.badge, this.preview});
  final bool selected;
  final VoidCallback onTap;
  final String title;
  final IconData? icon;
  final String? badge;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = context.scheme.primary;
    return GestureDetector(
      onTap: () {
        if (!selected) HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
        decoration: BoxDecoration(
          color: selected ? primary.withAlpha(26) : colors.surfaceAlt,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? primary : Colors.transparent, width: 2),
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          Column(mainAxisSize: MainAxisSize.min, children: [
            if (preview != null) ...[preview!, const SizedBox(height: 10)],
            if (badge != null)
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: selected ? primary : colors.surface, borderRadius: BorderRadius.circular(16)),
                child: Text(badge!, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: selected ? Colors.white : colors.muted)),
              ),
            if (badge != null) const SizedBox(height: 10),
            Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 18, color: selected ? primary : colors.muted), const SizedBox(width: 6)],
              Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: selected ? primary : null))),
            ]),
          ]),
          Positioned(
            right: -4,
            top: -6,
            child: AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.elasticOut,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: primary, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// A tiny drawing of a phone screen in light, dark, or half and half.
class _ThemePreview extends StatelessWidget {
  const _ThemePreview({this.dark = false}) : split = false;
  const _ThemePreview.split() : dark = false, split = true;
  final bool dark;
  final bool split;

  @override
  Widget build(BuildContext context) {
    Widget half(AppColors c, {required bool left}) => Container(
          color: c.background,
          padding: const EdgeInsets.all(8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(height: 9, width: 30, decoration: BoxDecoration(gradient: brandGradient(), borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 6),
            Container(height: 22, decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(6), border: Border.all(color: c.border))),
            const SizedBox(height: 5),
            Container(height: 6, width: 24, decoration: BoxDecoration(color: c.muted.withAlpha(120), borderRadius: BorderRadius.circular(3))),
          ]),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 74,
        width: double.infinity,
        child: split
            ? Row(children: [Expanded(child: half(AppColors.light, left: true)), Expanded(child: half(AppColors.dark, left: false))])
            : half(dark ? AppColors.dark : AppColors.light, left: true),
      ),
    );
  }
}
