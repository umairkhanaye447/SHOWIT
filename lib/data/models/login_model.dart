class LoginModel {
  bool? success;
  String? message;
  Data? data;

  LoginModel({this.success, this.message, this.data});

  LoginModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
}

class Data {
  User? user;
  String? token;
  String? tokenType;

  Data({this.user, this.token, this.tokenType});

  Data.fromJson(Map<String, dynamic> json) {
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    token = json['token'];
    tokenType = json['token_type'];
  }
}

class User {
  int? id;
  String? studentId;
  String? status;
  String? name;
  String? email;
  String? profilePhoto;
  String? emailVerifiedAt;
  List<String>? roles;
  int? pushesCount;
  String? createdAt;

  User({
    this.id,
    this.studentId,
    this.status,
    this.name,
    this.email,
    this.profilePhoto,
    this.emailVerifiedAt,
    this.roles,
    this.pushesCount,
    this.createdAt,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    studentId = json['student_id'];
    status = json['status'];
    name = json['name'];
    email = json['email'];
    profilePhoto = json['profile_photo'];
    emailVerifiedAt = json['email_verified_at'];
    roles = json['roles'] != null ? List<String>.from(json['roles']) : [];
    pushesCount = json['pushes_count'];
    createdAt = json['created_at'];
  }
}
