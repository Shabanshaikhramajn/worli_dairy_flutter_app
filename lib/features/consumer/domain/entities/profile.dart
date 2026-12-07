import 'subscription.dart';
import 'wallet.dart';

class RewardBadge {
  const RewardBadge({required this.days, required this.label, required this.rewardPaise, required this.earned, required this.remainingDays});

  final int days;
  final String label;
  final int rewardPaise;
  final bool earned;
  final int remainingDays;
}

class ConsumerProfile {
  const ConsumerProfile({
    required this.phone,
    this.name,
    this.address,
    this.instructions,
    this.lat,
    this.lng,
    required this.window,
    required this.wallet,
    required this.streak,
    required this.badges,
    required this.bottlesDue,
    required this.unreadNotifications,
  });

  final String phone;
  final String? name;
  final String? address;
  final String? instructions;
  final double? lat;
  final double? lng;
  final EditWindow window;
  final WalletStatus wallet;
  final int streak;
  final List<RewardBadge> badges;
  final int bottlesDue;
  final int unreadNotifications;

  bool get isComplete => (name ?? '').trim().isNotEmpty && (address ?? '').trim().isNotEmpty;
}
