class MyWorksModel {
  bool? success;
  String? message;
  Data? data;

  MyWorksModel({this.success, this.message, this.data});

  MyWorksModel.fromJson(Map<String, dynamic> json) {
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
  List<Works>? works;
  Pagination? pagination;

  Data({this.works, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['works'] != null) {
      works = <Works>[];
      json['works'].forEach((v) {
        works!.add(new Works.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.works != null) {
      data['works'] = this.works!.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    return data;
  }
}

class Works {
  int? id;
  String? title;
  String? description;
  String? mediaType;
  String? fileUrl;
  String? thumbnailUrl;
  int? fileSize;
  String? duration;
  String? visibility;
  bool? isFeatured;
  int? viewsCount;
  int? likesCount;
  int? commentsCount;
  int? pushesCount;
  bool? isLiked;
  bool? isPushed;
  String? createdAt;
  User? user;
  Stats? stats;

  Works(
      {this.id,
        this.title,
        this.description,
        this.mediaType,
        this.fileUrl,
        this.thumbnailUrl,
        this.fileSize,
        this.duration,
        this.visibility,
        this.isFeatured,
        this.viewsCount,
        this.likesCount,
        this.commentsCount,
        this.pushesCount,
        this.isLiked,
        this.isPushed,
        this.createdAt,
        this.user,
        this.stats});

  Works.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    mediaType = json['media_type'];
    fileUrl = json['file_url'];
    thumbnailUrl = json['thumbnail_url'];
    fileSize = json['file_size'];
    duration = json['duration'];
    visibility = json['visibility'];
    isFeatured = json['is_featured'];
    viewsCount = json['views_count'];
    likesCount = json['likes_count'];
    commentsCount = json['comments_count'];
    pushesCount = json['pushes_count'];
    isLiked = json['is_liked'];
    isPushed = json['is_pushed'];
    createdAt = json['created_at'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    stats = json['stats'] != null ? new Stats.fromJson(json['stats']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['description'] = this.description;
    data['media_type'] = this.mediaType;
    data['file_url'] = this.fileUrl;
    data['thumbnail_url'] = this.thumbnailUrl;
    data['file_size'] = this.fileSize;
    data['duration'] = this.duration;
    data['visibility'] = this.visibility;
    data['is_featured'] = this.isFeatured;
    data['views_count'] = this.viewsCount;
    data['likes_count'] = this.likesCount;
    data['comments_count'] = this.commentsCount;
    data['pushes_count'] = this.pushesCount;
    data['is_liked'] = this.isLiked;
    data['is_pushed'] = this.isPushed;
    data['created_at'] = this.createdAt;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    if (this.stats != null) {
      data['stats'] = this.stats!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  String? name;
  String? studentId;
  String? profilePhoto;
  bool? isFollowing;

  User(
      {this.id,
        this.name,
        this.studentId,
        this.profilePhoto,
        this.isFollowing});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    studentId = json['student_id'];
    profilePhoto = json['profile_photo'];
    isFollowing = json['is_following'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['student_id'] = this.studentId;
    data['profile_photo'] = this.profilePhoto;
    data['is_following'] = this.isFollowing;
    return data;
  }
}

class Stats {
  int? totalLikes;
  int? totalComments;
  int? totalPushes;
  int? totalViews;

  Stats(
      {this.totalLikes, this.totalComments, this.totalPushes, this.totalViews});

  Stats.fromJson(Map<String, dynamic> json) {
    totalLikes = json['total_likes'];
    totalComments = json['total_comments'];
    totalPushes = json['total_pushes'];
    totalViews = json['total_views'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_likes'] = this.totalLikes;
    data['total_comments'] = this.totalComments;
    data['total_pushes'] = this.totalPushes;
    data['total_views'] = this.totalViews;
    return data;
  }
}

class Pagination {
  int? total;
  int? perPage;
  int? currentPage;
  int? lastPage;

  Pagination({this.total, this.perPage, this.currentPage, this.lastPage});

  Pagination.fromJson(Map<String, dynamic> json) {
    total = json['total'];
    perPage = json['per_page'];
    currentPage = json['current_page'];
    lastPage = json['last_page'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total'] = this.total;
    data['per_page'] = this.perPage;
    data['current_page'] = this.currentPage;
    data['last_page'] = this.lastPage;
    return data;
  }
}
