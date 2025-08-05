import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel {
  @HiveField(0)
  final String fullName;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String username;

  @HiveField(3)
  final String password;

  @HiveField(4)
  final DateTime createdAt;
  
  @HiveField(5)
  final String? stripeCustomerId;

  @HiveField(6)
  final String? subscriptionId;

  @HiveField(7)
  final String? subscriptionStatus;

  @HiveField(8)
  final DateTime? subscriptionExpiry;

  UserModel({
    required this.fullName,
    required this.email,
    required this.username,
    required this.password,
    required this.createdAt,
    this.stripeCustomerId,
    this.subscriptionId,
    this.subscriptionStatus,
    this.subscriptionExpiry,
  });

  UserModel copyWith({
    String? fullName,
    String? email,
    String? username,
    String? password,
    DateTime? createdAt,
    String? stripeCustomerId,
    String? subscriptionId,
    String? subscriptionStatus,
    DateTime? subscriptionExpiry,
  }) {
    return UserModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      username: username ?? this.username,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
      stripeCustomerId: stripeCustomerId ?? this.stripeCustomerId,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
    );
  }

  @override
  String toString() {
    return 'UserModel(fullName: $fullName, email: $email, username: $username)';
  }
}