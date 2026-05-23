class FollowTalentsModel {
  bool? success;
  String? message;
  Data? data;

  FollowTalentsModel({this.success, this.message, this.data});

  FollowTalentsModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  List<Users>? users;
  int? count;

  Data({this.users, this.count});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['users'] != null) {
      users = <Users>[];
      json['users'].forEach((v) {
        users!.add(Users.fromJson(v));
      });
    }
    count = json['count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (users != null) {
      data['users'] = users!.map((v) => v.toJson()).toList();
    }
    data['count'] = count;
    return data;
  }
}

class Users {
  int? id;
  String? name;
  String? studentId;
  String? profilePhoto;
  int? followersCount;
  bool? isFollowing;

  Users({
    this.id,
    this.name,
    this.studentId,
    this.profilePhoto,
    this.followersCount,
    this.isFollowing,
  });

  Users.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    studentId = json['student_id'];
    profilePhoto = json['profile_photo'];
    followersCount = json['followers_count'];
    isFollowing = json['is_following'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['name'] = name;
    data['student_id'] = studentId;
    data['profile_photo'] = profilePhoto;
    data['followers_count'] = followersCount;
    data['is_following'] = isFollowing;
    return data;
  }
}
