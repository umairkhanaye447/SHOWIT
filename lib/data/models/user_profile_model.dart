class UserProfileModel {
  bool? success;
  String? message;
  Data? data;

  UserProfileModel({this.success, this.message, this.data});

  UserProfileModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  User? user;
  List<dynamic>? enrollments;
  WorkStatistics? workStatistics;

  Data({this.user, this.enrollments, this.workStatistics});

  Data.fromJson(Map<String, dynamic> json) {
    user = json['user'] != null ? User.fromJson(json['user']) : null;

    if (json['enrollments'] != null) {
      enrollments = List<dynamic>.from(json['enrollments']);
    }

    workStatistics = json['work_statistics'] != null
        ? WorkStatistics.fromJson(json['work_statistics'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    if (this.enrollments != null) {
      data['enrollments'] = this.enrollments!.map((v) => v.toJson()).toList();
    }
    if (this.workStatistics != null) {
      data['work_statistics'] = this.workStatistics!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  int? followersCount;
  int? followingCount;
  int? pushesRemaining;
  String? studentId;
  String? name;
  String? email;
  String? bio;
  String? profilePhoto;
  String? coverPicture;
  String? accountStatus;
  String? classType;
  String? emailVerifiedAt;
  String? lastLoginAt;
  String? createdAt;
  List<String>? roles;

  User({
    this.id,
    this.followersCount,
    this.followingCount,
    this.pushesRemaining,
    this.studentId,
    this.name,
    this.email,
    this.bio,
    this.profilePhoto,
    this.coverPicture,
    this.accountStatus,
    this.classType,
    this.emailVerifiedAt,
    this.lastLoginAt,
    this.createdAt,
    this.roles,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    followersCount = json['followers_count'];
    followingCount = json['following_count'];
    pushesRemaining = json['pushes_remaining'];
    studentId = json['student_id'];
    name = json['name'];
    email = json['email'];
    bio = json['bio'];
    profilePhoto = json['profile_photo'];
    coverPicture = json['cover_picture'];
    accountStatus = json['account_status'];
    classType = json['class_type'];
    emailVerifiedAt = json['email_verified_at'];
    lastLoginAt = json['last_login_at'];
    createdAt = json['created_at'];
    roles = json['roles'] != null ? List<String>.from(json['roles']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['followers_count'] = this.followersCount;
    data['following_count'] = this.followingCount;
    data['pushes_remaining'] = this.pushesRemaining;
    data['student_id'] = this.studentId;
    data['name'] = this.name;
    data['email'] = this.email;
    data['bio'] = this.bio;
    data['profile_photo'] = this.profilePhoto;
    data['cover_picture'] = this.coverPicture;
    data['account_status'] = this.accountStatus;
    data['class_type'] = this.classType;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['last_login_at'] = this.lastLoginAt;
    data['created_at'] = this.createdAt;
    data['roles'] = this.roles;
    return data;
  }
}

class WorkStatistics {
  int? totalWorks;
  int? totalLikes;
  int? totalComments;

  WorkStatistics({this.totalWorks, this.totalLikes, this.totalComments});

  WorkStatistics.fromJson(Map<String, dynamic> json) {
    totalWorks = json['total_works'];
    totalLikes = json['total_likes'];
    totalComments = json['total_comments'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_works'] = this.totalWorks;
    data['total_likes'] = this.totalLikes;
    data['total_comments'] = this.totalComments;
    return data;
  }
}
