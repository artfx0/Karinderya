class StaffRegistration {
  final String id;
  final String firstName;
  final String lastName;
  final String gender;
  final String email;
  final String password;
  final bool isApproved;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final String? rejectionReason;

  const StaffRegistration({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.email,
    required this.password,
    this.isApproved = false,
    required this.createdAt,
    this.approvedAt,
    this.rejectionReason,
  });

  String get fullName => '$firstName $lastName'.trim();

  StaffRegistration copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? gender,
    String? email,
    String? password,
    bool? isApproved,
    DateTime? createdAt,
    DateTime? approvedAt,
    String? rejectionReason,
  }) {
    return StaffRegistration(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      email: email ?? this.email,
      password: password ?? this.password,
      isApproved: isApproved ?? this.isApproved,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}
