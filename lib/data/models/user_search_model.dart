class UserSearchModel {
  bool? success;
  String? message;
  UserSearchData? data;

  UserSearchModel({this.success, this.message, this.data});

  UserSearchModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? UserSearchData.fromJson(json['data']) : null;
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

class UserSearchData {
  List<SearchUser> users;
  String? query;
  SearchUserPagination? pagination;

  UserSearchData({
    this.users = const [],
    this.query,
    this.pagination,
  });

  UserSearchData.fromJson(Map<String, dynamic> json)
      : users = <SearchUser>[],
        query = json['query'],
        pagination = json['pagination'] != null
            ? SearchUserPagination.fromJson(json['pagination'])
            : null {
    if (json['users'] != null) {
      json['users'].forEach((v) {
        users.add(SearchUser.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['users'] = users.map((v) => v.toJson()).toList();
    data['query'] = query;
    if (pagination != null) {
      data['pagination'] = pagination!.toJson();
    }
    return data;
  }
}

class SearchUserPagination {
  int? currentPage;
  int? perPage;
  int? total;
  int? lastPage;

  SearchUserPagination({
    this.currentPage,
    this.perPage,
    this.total,
    this.lastPage,
  });

  SearchUserPagination.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    perPage = json['per_page'];
    total = json['total'];
    lastPage = json['last_page'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['current_page'] = currentPage;
    data['per_page'] = perPage;
    data['total'] = total;
    data['last_page'] = lastPage;
    return data;
  }
}

class SearchUser {
  int? id;
  String? name;
  String? firstName;
  String? lastName;
  String? email;
  String? studentId;
  String? profilePhoto;
  String? accountStatus;
  String? createdAt;

  SearchUser({
    this.id,
    this.name,
    this.firstName,
    this.lastName,
    this.email,
    this.studentId,
    this.profilePhoto,
    this.accountStatus,
    this.createdAt,
  });

  SearchUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    studentId = json['student_id'];
    profilePhoto = json['profile_photo'];
    accountStatus = json['account_status'];
    createdAt = json['created_at'];
  }

  String get displayName {
    final value = (name ?? '').trim();
    if (value.isNotEmpty) return value;

    final parts = <String>[
      if ((firstName ?? '').trim().isNotEmpty) firstName!.trim(),
      if ((lastName ?? '').trim().isNotEmpty) lastName!.trim(),
    ];
    return parts.join(' ').trim();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['name'] = name;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['student_id'] = studentId;
    data['profile_photo'] = profilePhoto;
    data['account_status'] = accountStatus;
    data['created_at'] = createdAt;
    return data;
  }
}
