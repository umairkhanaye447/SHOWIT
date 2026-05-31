class CommentModel {
  bool? success;
  String? message;
  Data? data;

  CommentModel({this.success, this.message, this.data});

  CommentModel.fromJson(Map<String, dynamic> json) {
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
  Work? work;

  Data({this.work});

  Data.fromJson(Map<String, dynamic> json) {
    work = json['work'] != null ? new Work.fromJson(json['work']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.work != null) {
      data['work'] = this.work!.toJson();
    }
    return data;
  }
}

class Work {
  int? id;
  String? title;
  String? description;
  String? mediaType;
  String? fileUrl;
  String? thumbnailUrl;
  int? fileSize;
  double? duration;
  String? visibility;
  bool? isFeatured;
  int? viewsCount;
  int? likesCount;
  int? commentsCount;
  bool? isLiked;
  int? pushesCount;
  bool? isPushed;
  String? createdAt;
  User? user;
  List<Comments>? comments;

  Work(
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
        this.isLiked,
        this.pushesCount,
        this.isPushed,
        this.createdAt,
        this.user,
        this.comments});

  Work.fromJson(Map<String, dynamic> json) {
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
    isLiked = json['is_liked'];
    pushesCount = json['pushes_count'];
    isPushed = json['is_pushed'];
    createdAt = json['created_at'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    if (json['comments'] != null) {
      comments = <Comments>[];
      json['comments'].forEach((v) {
        comments!.add(new Comments.fromJson(v));
      });
    }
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
    data['is_liked'] = this.isLiked;
    data['pushes_count'] = this.pushesCount;
    data['is_pushed'] = this.isPushed;
    data['created_at'] = this.createdAt;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    if (this.comments != null) {
      data['comments'] = this.comments!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class User {
  int? id;
  String? name;
  String? studentId;
  String? profilePhoto;

  User({this.id, this.name, this.studentId, this.profilePhoto});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    studentId = json['student_id'];
    profilePhoto = json['profile_photo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['student_id'] = this.studentId;
    data['profile_photo'] = this.profilePhoto;
    return data;
  }
}

class Comments {
  int? id;
  String? comment;
  bool? isDeleted;
  int? likesCount;
  String? createdAt;
  User? user;
  List<Replies>? replies;

  Comments(
      {this.id,
        this.comment,
        this.isDeleted,
        this.likesCount,
        this.createdAt,
        this.user,
        this.replies});

  Comments.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    comment = json['comment'];
    isDeleted = json['is_deleted'];
    likesCount = json['likes_count'];
    createdAt = json['created_at'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    if (json['replies'] != null) {
      replies = <Replies>[];
      json['replies'].forEach((v) {
        replies!.add(new Replies.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['comment'] = this.comment;
    data['is_deleted'] = this.isDeleted;
    data['likes_count'] = this.likesCount;
    data['created_at'] = this.createdAt;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    if (this.replies != null) {
      data['replies'] = this.replies!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

// class User {
//   int? id;
//   String? name;
//   String? profilePhoto;
//
//   User({this.id, this.name, this.profilePhoto});
//
//   User.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     name = json['name'];
//     profilePhoto = json['profile_photo'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['name'] = this.name;
//     data['profile_photo'] = this.profilePhoto;
//     return data;
//   }
// }

class Replies {
  int? id;
  String? comment;
  bool? isDeleted;
  String? createdAt;
  User? user;

  Replies({this.id, this.comment, this.isDeleted, this.createdAt, this.user});

  Replies.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    comment = json['comment'];
    isDeleted = json['is_deleted'];
    createdAt = json['created_at'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['comment'] = this.comment;
    data['is_deleted'] = this.isDeleted;
    data['created_at'] = this.createdAt;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    return data;
  }
}

class CommentSubmissionResponse {
  bool? success;
  String? message;
  CommentSubmissionData? data;

  CommentSubmissionResponse({this.success, this.message, this.data});

  CommentSubmissionResponse.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data =
        json['data'] != null
            ? CommentSubmissionData.fromJson(json['data'])
            : null;
  }
}

class CommentSubmissionData {
  Comments? comment;

  CommentSubmissionData({this.comment});

  CommentSubmissionData.fromJson(Map<String, dynamic> json) {
    comment =
        json['comment'] != null ? Comments.fromJson(json['comment']) : null;
  }
}

class ReplySubmissionResponse {
  bool? success;
  String? message;
  ReplySubmissionData? data;

  ReplySubmissionResponse({this.success, this.message, this.data});

  ReplySubmissionResponse.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data =
        json['data'] != null ? ReplySubmissionData.fromJson(json['data']) : null;
  }
}

class ReplySubmissionData {
  int? replyId;
  int? commentId;
  String? reply;
  User? user;
  String? createdAt;

  ReplySubmissionData({
    this.replyId,
    this.commentId,
    this.reply,
    this.user,
    this.createdAt,
  });

  ReplySubmissionData.fromJson(Map<String, dynamic> json) {
    replyId = json['reply_id'];
    commentId = json['comment_id'];
    reply = json['reply'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    createdAt = json['created_at'];
  }
}
