enum UserRole {
  student,
  institutionAdmin,
  recruiter,
  superAdmin;

  String get displayName {
    switch (this) {
      case UserRole.student:
        return 'Student / Candidate';
      case UserRole.institutionAdmin:
        return 'Institution Admin';
      case UserRole.recruiter:
        return 'Recruiter / Employer';
      case UserRole.superAdmin:
        return 'Platform Administrator';
    }
  }
}

class UserModel {
  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final DateTime createdAt;
  final bool isApproved;
  final String? institutionName;
  final String? companyName;
  final String? profileImageUrl;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    required this.createdAt,
    this.isApproved = true,
    this.institutionName,
    this.companyName,
    this.profileImageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role.name,
      'createdAt': createdAt.toIso8601String(),
      'isApproved': isApproved,
      'institutionName': institutionName,
      'companyName': companyName,
      'profileImageUrl': profileImageUrl,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      role: UserRole.values.byName(json['role'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isApproved: json['isApproved'] as bool? ?? true,
      institutionName: json['institutionName'] as String?,
      companyName: json['companyName'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    UserRole? role,
    DateTime? createdAt,
    bool? isApproved,
    String? institutionName,
    String? companyName,
    String? profileImageUrl,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      isApproved: isApproved ?? this.isApproved,
      institutionName: institutionName ?? this.institutionName,
      companyName: companyName ?? this.companyName,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}
