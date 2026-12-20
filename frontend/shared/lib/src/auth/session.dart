import '../models/enums.dart';
import '../models/user.dart';

class Session {
  const Session({
    required this.user,
    required this.token,
    this.expiresAt,
  });

  final User user;
  final String token;
  final DateTime? expiresAt;

  UserRole get role => user.role;

  bool get isExpired =>
      expiresAt != null && DateTime.now().toUtc().isAfter(expiresAt!.toUtc());

  bool get isValid => token.isNotEmpty && !isExpired;
}
