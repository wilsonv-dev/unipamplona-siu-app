import 'dart:convert';

class UserModel {
  final int id;
  final String code;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String status;

  // Campos extra que vienen en las listas del admin
  final String? program;
  final int? currentSemester;
  final String? title; // título del docente (Mag., Dr., etc.)
  final String? department;

  const UserModel({
    required this.id,
    required this.code,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.status,
    this.program,
    this.currentSemester,
    this.title,
    this.department,
  });

  String get fullName => '$firstName $lastName';
  bool get isActive => status == 'ACTIVE';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final student = json['student'];
    final teacher = json['teacher'];
    return UserModel(
      id: json['id'] != null ? json['id'] as int : 0,
      code: json['code'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      status: json['status'] ?? '',
      program: student?['program']?['name'],
      currentSemester: student?['currentSemester'],
      title: teacher?['title'],
      department: teacher?['department']?['name'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'role': role,
    'status': status,
  };

  String toJsonString() => jsonEncode(toJson());

  factory UserModel.fromJsonString(String str) =>
      UserModel.fromJson(jsonDecode(str));
}
