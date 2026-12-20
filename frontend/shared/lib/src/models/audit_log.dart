import 'enums.dart';

class AuditLog {
  const AuditLog({
    required this.id,
    required this.createdAt,
    this.userId,
    required this.userName,
    required this.category,
    required this.action,
    required this.detail,
  });

  final int id;
  final DateTime createdAt;
  final int? userId;
  final String userName;
  final AuditCategory category;
  final String action;
  final String detail;

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      userId: json['userId'] as int?,
      userName: json['userName'] as String,
      category: AuditCategory.fromApi(json['category'] as String),
      action: json['action'] as String,
      detail: json['detail'] as String,
    );
  }
}
