enum UserRole { student, organizer, admin }

enum UserStatus { active, suspended }

class UserModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  UserStatus status;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.status = UserStatus.active,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      name: json['name'] as String,
      email: json['email'] as String,
      role: UserRole.values.firstWhere(
        (r) => r.name == json['role'],
        orElse: () => UserRole.student,
      ),
      status: UserStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => UserStatus.active,
      ),
    );
  }

  String get displayRole {
    switch (role) {
      case UserRole.student:
        return 'Student';
      case UserRole.organizer:
        return 'Organizer';
      case UserRole.admin:
        return 'Admin';
    }
  }

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
