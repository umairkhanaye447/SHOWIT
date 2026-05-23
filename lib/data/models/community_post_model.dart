// class CommunityPostModel {
//   int? id;
//   String? title;
//   String? description;
//   String? mediaType;
//   String? fileUrl;
//   int? likesCount;
//   int? commentsCount;
//   int? viewsCount;
//   bool? isLiked;
//   String? createdAt;
//   UserModel? user;
//
//   CommunityPostModel({
//     this.id,
//     this.title,
//     this.description,
//     this.mediaType,
//     this.fileUrl,
//     this.likesCount,
//     this.commentsCount,
//     this.viewsCount,
//     this.isLiked,
//     this.createdAt,
//     this.user,
//   });
//
//   factory CommunityPostModel.fromJson(Map<String, dynamic> json) {
//     return CommunityPostModel(
//       id: json["id"],
//       title: json["title"],
//       description: json["description"],
//       mediaType: json["media_type"],
//       fileUrl: json["file_url"],
//       likesCount: json["likes_count"],
//       commentsCount: json["comments_count"],
//       viewsCount: json["views_count"],
//       isLiked: json["is_liked"],
//       createdAt: json["created_at"],
//       user: json["user"] != null ? UserModel.fromJson(json["user"]) : null,
//     );
//   }
// }
//
// class UserModel {
//   int? id;
//   String? name;
//   String? profilePhoto;
//
//   UserModel({this.id, this.name, this.profilePhoto});
//
//   factory UserModel.fromJson(Map<String, dynamic> json) {
//     return UserModel(
//       id: json["id"],
//       name: json["name"],
//       profilePhoto: json["profile_photo"],
//     );
//   }
// }
//
class CommunityPostModel {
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

  CommunityPostModel({
    this.id,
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
    this.stats,
  });

  factory CommunityPostModel.fromJson(Map<String, dynamic> json) {
    return CommunityPostModel(
      id: json["id"],
      title: json["title"],
      description: json["description"],
      mediaType: json["media_type"],
      fileUrl: json["file_url"],
      thumbnailUrl: json["thumbnail_url"],
      fileSize: json["file_size"],
      duration: json["duration"]?.toString(),
      visibility: json["visibility"],
      isFeatured: json["is_featured"],
      viewsCount: json["views_count"],
      likesCount: json["likes_count"],
      commentsCount: json["comments_count"],
      pushesCount: json["pushes_count"],
      isLiked: json["is_liked"],
      isPushed: json["is_pushed"],
      createdAt: json["created_at"],
      user: json["user"] != null ? User.fromJson(json["user"]) : null,
      stats: json["stats"] != null ? Stats.fromJson(json["stats"]) : null,
    );
  }
}

class User {
  int? id;
  String? name;
  String? studentId;
  String? profilePhoto;
  bool? isFollowing;

  User({this.id, this.name, this.studentId, this.profilePhoto, this.isFollowing});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json["id"],
      name: json["name"],
      studentId: json["student_id"],
      profilePhoto: json["profile_photo"],
      isFollowing: json["is_following"],
    );
  }
}

class Stats {
  int? totalLikes;
  int? totalComments;
  int? totalPushes;
  int? totalViews;

  Stats({this.totalLikes, this.totalComments, this.totalPushes, this.totalViews});

  factory Stats.fromJson(Map<String, dynamic> json) {
    return Stats(
      totalLikes: json["total_likes"],
      totalComments: json["total_comments"],
      totalPushes: json["total_pushes"],
      totalViews: json["total_views"],
    );
  }
}
