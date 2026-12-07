class SessionUser {
  const SessionUser({required this.id, required this.role, required this.phone, this.name});

  final int id;
  final String role; // consumer | rider | admin
  final String phone;
  final String? name;

  bool get isConsumer => role == 'consumer';
  bool get isRider => role == 'rider';
  bool get isAdmin => role == 'admin';
}
