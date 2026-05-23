import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/community_post_model.dart';
import '../../../data/models/user_search_model.dart';
import '../../../data/repositories/home_repository.dart';

class ExploreController extends GetxController {
  final HomeRepository repository;

  ExploreController(this.repository);

  final selectedFilter = 0.obs;

  /// API SORT VALUES (aligned with backend)
  final filters = ['latest', 'popular', 'most_liked', 'most_commented'];

  RxList<CommunityPostModel> posts = <CommunityPostModel>[].obs;
  RxList<SearchUser> searchedUsers = <SearchUser>[].obs;

  RxBool isLoading = false.obs;
  RxBool isLoadingMore = false.obs;
  RxBool isSearchingUsers = false.obs;
  final Rx<String?> exploreLoadError = Rx<String?>(null);
  final Rx<String?> userSearchError = Rx<String?>(null);
  final Rx<String?> activeSearchQuery = Rx<String?>(null);

  int page = 1;

  final ScrollController scrollController = ScrollController();

  /// 🔍 SEARCH
  final TextEditingController searchController = TextEditingController();

  /// FILTER STATE
  String? selectedSort;
  String? selectedTag;
  int? selectedUserId;
  static const int _userSearchPerPage = 15;

  bool _hasMore = true;
  bool _initialExploreLoadRequested = false;
  bool _initialLoadFrameScheduled = false;
  Timer? _scrollDebounce;

  @override
  void onInit() {
    super.onInit();

    selectedSort = filters[selectedFilter.value];

    scrollController.addListener(_onScrollDebounced);
  }

  void _onScrollDebounced() {
    if (!scrollController.hasClients) return;
    final pos = scrollController.position;
    if (pos.maxScrollExtent <= 0) return;
    if (pos.pixels < pos.maxScrollExtent - 300) return;

    _scrollDebounce?.cancel();
    _scrollDebounce = Timer(const Duration(milliseconds: 220), () {
      fetchMorePosts();
    });
  }

  /// First time Explore tab is shown (or opened via search before tab builds).
  void ensureInitialLoadOnce() {
    if (_initialExploreLoadRequested) return;
    _initialExploreLoadRequested = true;
    selectedSort ??= filters[selectedFilter.value];
    fetchPosts(isRefresh: true);
  }

  /// Safe to call from [ExploreView.build] — dedupes across widget rebuilds.
  void scheduleInitialLoadForNextFrame() {
    if (_initialLoadFrameScheduled) return;
    _initialLoadFrameScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ensureInitialLoadOnce();
    });
  }

  void changeFilter(int index) {
    selectedFilter.value = index;
    selectedSort = filters[index];
    _initialExploreLoadRequested = true;

    fetchPosts(isRefresh: true);
  }

  /// MAIN FETCH
  Future<void> fetchPosts({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        page = 1;
        posts.clear();
        _hasMore = true;
      }

      isLoading.value = true;
      exploreLoadError.value = null;

      final response = await repository.getCommunityPosts(
        page: page,
        search: searchController.text.trim().isEmpty
            ? null
            : searchController.text.trim(),
        tag: selectedTag,
        userId: selectedUserId,
        sort: selectedSort,
      );

      if (response == null) {
        exploreLoadError.value = 'Could not load explore posts. Pull to retry.';
        return;
      }

      List works = response["data"]["works"] ?? [];

      if (kDebugMode) {
        debugPrint(
          'Explore fetch page=$page sort=$selectedSort works=${works.length}',
        );
      }
      final filtered = works
          .map((e) => CommunityPostModel.fromJson(e))
          .where(
            (post) => post.fileUrl != null && post.fileUrl!.trim().isNotEmpty,
          )
          .toList();

      posts.addAll(filtered);

      if (works.isEmpty) {
        _hasMore = false;
      }
    } catch (e) {
      exploreLoadError.value = 'Could not load explore posts. Pull to retry.';
      if (kDebugMode) debugPrint('Explore fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// PAGINATION
  Future<void> fetchMorePosts() async {
    if (isLoadingMore.value || !_hasMore || isLoading.value) return;
    if (!scrollController.hasClients) return;

    isLoadingMore.value = true;
    final nextPage = page + 1;

    try {
      final response = await repository.getCommunityPosts(
        page: nextPage,
        search: searchController.text.trim().isEmpty
            ? null
            : searchController.text.trim(),
        tag: selectedTag,
        userId: selectedUserId,
        sort: selectedSort,
      );

      List works = response["data"]["works"] ?? [];

      if (works.isEmpty) {
        _hasMore = false;
        return;
      }

      final filtered = works
          .map((e) => CommunityPostModel.fromJson(e))
          .where(
            (post) => post.fileUrl != null && post.fileUrl!.trim().isNotEmpty,
          )
          .toList();

      page = nextPage;
      posts.addAll(filtered);

      if (works.length < 15) {
        _hasMore = false;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Explore load more failed: $e');
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// SEARCH SUBMIT
  void onSearch() {
    final query = searchController.text.trim();
    if (query.isEmpty) {
      clearUserSearch();
      return;
    }

    _initialExploreLoadRequested = true;
    searchUsers(query);
  }

  bool get hasActiveUserSearch =>
      activeSearchQuery.value != null && activeSearchQuery.value!.isNotEmpty;

  Future<void> searchUsers(String query) async {
    final term = query.trim();
    if (term.isEmpty) {
      clearUserSearch();
      return;
    }

    isSearchingUsers.value = true;
    userSearchError.value = null;
    activeSearchQuery.value = term;

    try {
      final response = await repository.searchUsers(
        query: term,
        perPage: _userSearchPerPage,
      );

      if (response == null) {
        userSearchError.value = 'Could not search profiles. Pull to retry.';
        searchedUsers.clear();
        return;
      }

      final model = UserSearchModel.fromJson(response);
      searchedUsers.value = model.data?.users ?? [];

      if (kDebugMode) {
        debugPrint(
          'User search query=$term results=${searchedUsers.length}',
        );
      }
    } catch (e) {
      userSearchError.value = 'Could not search profiles. Pull to retry.';
      if (kDebugMode) debugPrint('User search error: $e');
    } finally {
      isSearchingUsers.value = false;
    }
  }

  void clearUserSearch() {
    activeSearchQuery.value = null;
    searchedUsers.clear();
    userSearchError.value = null;
    isSearchingUsers.value = false;
  }

  Future<void> refreshPosts() => fetchPosts(isRefresh: true);

  /// CLEAR FILTERS
  void clearFilters() {
    selectedSort = null;
    selectedTag = null;
    selectedUserId = null;
    searchController.clear();
    clearUserSearch();
    selectedFilter.value = 0;
    _initialExploreLoadRequested = true;

    fetchPosts(isRefresh: true);
  }

  @override
  void onClose() {
    _scrollDebounce?.cancel();
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }
}
