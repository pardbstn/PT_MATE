import 'enums.dart';

class User {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String? profileImageUrl;
  final String? gymName;
  final MemberGoal? goal;
  final String? trainerId;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.profileImageUrl,
    this.gymName,
    this.goal,
    this.trainerId,
    required this.createdAt,
  });

  User copyWith({
    String? id,
    String? email,
    String? name,
    UserRole? role,
    String? profileImageUrl,
    String? gymName,
    MemberGoal? goal,
    String? trainerId,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      gymName: gymName ?? this.gymName,
      goal: goal ?? this.goal,
      trainerId: trainerId ?? this.trainerId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role.value,
      'profileImageUrl': profileImageUrl,
      'gymName': gymName,
      'goal': goal?.value,
      'trainerId': trainerId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      role: UserRole.values.firstWhere((e) => e.value == json['role']),
      profileImageUrl: json['profileImageUrl'] as String?,
      gymName: json['gymName'] as String?,
      goal: json['goal'] != null
          ? MemberGoal.values.firstWhere((e) => e.value == json['goal'])
          : null,
      trainerId: json['trainerId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
