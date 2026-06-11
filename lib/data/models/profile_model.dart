// profile_model.dart
class ProfileModel {
  bool? success;
  Data? data;

  ProfileModel({this.success, this.data});

  ProfileModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data?.toJson(),
  };
}

class Data {
  ProfileUser? user;
  Statistics? statistics;
  List<dynamic> enrollments;
  List<Work> works;
  List<Work> likedWorks;
  bool? isFollowing;
  int? followingCount;

  Data({
    this.user,
    this.statistics,
    List<dynamic>? enrollments,
    List<Work>? works,
    List<Work>? likedWorks,
    this.isFollowing,
    this.followingCount,
  })
      : enrollments = enrollments ?? [],
        works = works ?? [],
        likedWorks = likedWorks ?? [];

  Data.fromJson(Map<String, dynamic> json)
      : enrollments = [],
        works = [],
        likedWorks = [] {
    user = json['user'] != null ? ProfileUser.fromJson(json['user']) : null;
    statistics = json['statistics'] != null
        ? Statistics.fromJson(json['statistics'])
        : null;
    isFollowing = json['is_following'];
    followingCount = json['following_count'] ?? user?.followingCount;

    if (json['enrollments'] != null && json['enrollments'] is List) {
      enrollments = json['enrollments'] as List;
    }

    if (json['works'] != null && json['works'] is List) {
      works = (json['works'] as List).map((e) => Work.fromJson(e)).toList();
    }

    if (json['liked_works'] != null && json['liked_works'] is List) {
      likedWorks =
          (json['liked_works'] as List).map((e) => Work.fromJson(e)).toList();
    }
  }

  Map<String, dynamic> toJson() => {
    'user': user?.toJson(),
    'statistics': statistics?.toJson(),
    'enrollments': enrollments,
    'works': works.map((e) => e.toJson()).toList(),
    'liked_works': likedWorks.map((e) => e.toJson()).toList(),
    'is_following': isFollowing,
    'following_count': followingCount,
  };
}

class ProfileUser {
  int? id;
  String? name;
  String? email;
  String? studentId;
  String? profilePhoto;
  String? coverPicture;
  String? bio;
  String? phone;
  String? address;
  String? city;
  String? country;
  int? followersCount;
  int? followingCount;
  String? lastActiveAt;
  bool? isOnline;
  bool? isFollowing;
  List<String> roles;
  String? createdAt;

  ProfileUser({
    this.id,
    this.name,
    this.email,
    this.studentId,
    this.profilePhoto,
    this.coverPicture,
    this.bio,
    this.phone,
    this.address,
    this.city,
    this.country,
    this.followersCount,
    this.followingCount,
    this.lastActiveAt,
    this.isOnline,
    this.isFollowing,
    List<String>? roles,
    this.createdAt,
  }) : roles = roles ?? [];

  ProfileUser.fromJson(Map<String, dynamic> json)
      : roles = [] {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    studentId = json['student_id'];
    profilePhoto = json['profile_photo'];
    coverPicture = json['cover_picture'];
    bio = json['bio'];
    phone = json['phone'];
    address = json['address'];
    city = json['city'];
    country = json['country'];
    followersCount = json['followers_count'];
    followingCount = json['following_count'];
    lastActiveAt = json['last_active_at'];
    isOnline = json['is_online'];
    isFollowing = json['is_following'];
    if (json['roles'] != null && json['roles'] is List) {
      roles = List<String>.from(json['roles']);
    }
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'student_id': studentId,
    'profile_photo': profilePhoto,
    'cover_picture': coverPicture,
    'bio': bio,
    'phone': phone,
    'address': address,
    'city': city,
    'country': country,
    'followers_count': followersCount,
    'following_count': followingCount,
    'last_active_at': lastActiveAt,
    'is_online': isOnline,
    'is_following': isFollowing,
    'roles': roles,
    'created_at': createdAt,
  };
}

class Statistics {
  int? totalWorks;
  int? totalLikes;
  int? totalComments;
  int? totalEnrollments;
  /// Aggregate pushes (e.g. sum across works); maps API `total_pushes`.
  int? totalPushes;

  Statistics({
    this.totalWorks,
    this.totalLikes,
    this.totalComments,
    this.totalEnrollments,
    this.totalPushes,
  });

  Statistics.fromJson(Map<String, dynamic> json) {
    totalWorks = json['total_works'] ?? 0;
    totalLikes = json['total_likes'] ?? 0;
    totalComments = json['total_comments'] ?? 0;
    totalEnrollments = json['total_enrollments'] ?? 0;
    totalPushes = json['total_pushes'] ?? 0;
  }

  Map<String, dynamic> toJson() => {
    'total_works': totalWorks,
    'total_likes': totalLikes,
    'total_comments': totalComments,
    'total_enrollments': totalEnrollments,
    'total_pushes': totalPushes,
  };
}

class Work {
  int? id;
  String? title;
  String? description;
  String? workType;
  String? fileUrl;
  String? thumbnail;
  String? status;
  int? likesCount;
  int? commentsCount;
  String? createdAt;
  String? updatedAt;
  List<dynamic> comments;
  List<Like> likes;

  Work({
    this.id,
    this.title,
    this.description,
    this.workType,
    this.fileUrl,
    this.thumbnail,
    this.status,
    this.likesCount,
    this.commentsCount,
    this.createdAt,
    this.updatedAt,
    List<dynamic>? comments,
    List<Like>? likes,
  })  : comments = comments ?? [],
        likes = likes ?? [];

  Work.fromJson(Map<String, dynamic> json)
      : comments = [],
        likes = [] {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    workType = json['work_type'];
    fileUrl = json['file_url'];
    thumbnail = json['thumbnail'];
    status = json['status'];
    likesCount = json['likes_count'] ?? 0;
    commentsCount = json['comments_count'] ?? 0;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];

    if (json['comments'] != null && json['comments'] is List) {
      comments = json['comments'];
    }

    if (json['likes'] != null && json['likes'] is List) {
      likes = (json['likes'] as List).map((e) => Like.fromJson(e)).toList();
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'work_type': workType,
    'file_url': fileUrl,
    'thumbnail': thumbnail,
    'status': status,
    'likes_count': likesCount,
    'comments_count': commentsCount,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'comments': comments,
    'likes': likes.map((e) => e.toJson()).toList(),
  };
}

class Like {
  int? id;
  LikeUser? user;
  String? createdAt;

  Like({this.id, this.user, this.createdAt});

  Like.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    user = json['user'] != null ? LikeUser.fromJson(json['user']) : null;
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user': user?.toJson(),
    'created_at': createdAt,
  };
}

class LikeUser {
  int? id;
  String? name;
  String? profilePhoto;

  LikeUser({this.id, this.name, this.profilePhoto});

  LikeUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    profilePhoto = json['profile_photo'];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'profile_photo': profilePhoto,
  };
}
