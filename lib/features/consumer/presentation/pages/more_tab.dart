import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/fx.dart';
import '../../../../shared/widgets/product_art.dart';
import '../../../../shared/widgets/settings_sheet.dart';
import '../../../auth/presentation/session_bloc.dart';
import '../bloc/consumer_bloc.dart';
import '../nav.dart';
import 'calendar_page.dart';
import 'complaint_page.dart';
import 'offers_page.dart';
import 'profile_page.dart';
import 'rewards_page.dart';
import 'statement_page.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ConsumerBloc>().state;
    final colors = context.colors;
    void open(Widget page) => openConsumerPage(context, page);
    var n = 0;
    Widget tile(IconData icon, Color color, String title, String sub, VoidCallback onTap) => FadeSlide(
          delayMs: 55 * n++,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Pressable(
              onTap: onTap,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    IconTile(icon: icon, color: color),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(sub, style: TextStyle(color: colors.muted, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                    Icon(Icons.chevron_right_rounded, color: colors.muted),
                  ]),
                ),
              ),
            ),
          ),
        );

    return ListView(padding: const EdgeInsets.all(16), physics: const AlwaysScrollableScrollPhysics(), children: [
      tile(Icons.calendar_month_rounded, const Color(0xFF2563EB), context.tr('more.calendar'), context.tr('more.calendarSub'), () => open(const CalendarPage())),
      tile(Icons.receipt_long_rounded, const Color(0xFF7C3AED), context.tr('more.statement'), context.tr('more.statementSub'), () => open(const StatementPage())),
      tile(Icons.local_fire_department_rounded, const Color(0xFFF59E0B), context.tr('more.rewards'), context.tr('more.rewardsSub', {'days': c.profile!.streak}), () => open(const RewardsPage())),
      tile(Icons.local_offer_rounded, const Color(0xFFEC4899), context.tr('more.offers'), context.tr('more.offersSub', {'count': c.offers.where((o) => o.eligible).length}), () => open(const OffersPage())),
      tile(Icons.report_problem_rounded, const Color(0xFFEF4444), context.tr('more.complaint'), context.tr('more.complaintSub'), () => open(const ComplaintPage())),
      tile(Icons.location_on_rounded, const Color(0xFF14B8A6), context.tr('more.address'), c.profile!.address ?? '', () => open(const ProfilePage())),
      tile(Icons.tune_rounded, const Color(0xFF64748B), context.tr('more.settings'), context.tr('more.settingsSub'), () => showSettingsSheet(context)),
      FadeSlide(
        delayMs: 55 * n,
        child: TextButton.icon(
          onPressed: () async {
            final ok = await confirm(context, title: context.tr('more.signOutTitle'), body: context.tr('more.signOutBody'), yes: context.tr('more.signOut'));
            if (ok && context.mounted) context.read<SessionBloc>().add(const SessionSignedOut());
          },
          icon: Icon(Icons.logout_rounded, color: colors.danger),
          label: Text(context.tr('more.signOut'), style: TextStyle(color: colors.danger, fontWeight: FontWeight.w700)),
        ),
      ),
      const SizedBox(height: 24),
    ]);
  }
}
