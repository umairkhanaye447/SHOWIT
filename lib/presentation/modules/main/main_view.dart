





import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:showit/core/widgets/network_user_avatar.dart';
import 'package:showit/presentation/modules/userprofile/userprofile_view.dart';
import '../chat/chat_view.dart';
import '../drawer/drawer_view.dart';
import 'main_controller.dart';
import '../explore/explore_controller.dart';
import '../explore/explore_view.dart';
import '../home/home_view.dart';
import 'widgets/main_bottom_bar.dart';
import 'widgets/main_center_fab_stack.dart';
import '../../../data/models/user_search_model.dart';
import '../../routes/app_routes.dart';

class MainView extends GetView<MainController> {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    final exploreController = Get.find<ExploreController>();

    return Obx(() {
      return Scaffold(
        resizeToAvoidBottomInset: false,

        drawer: controller.currentIndex.value == 0
            ? AppDrawer()
            : null,

        onDrawerChanged: (isOpened) {
          controller.onDrawerChanged(isOpened);
        },

        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: const MainCenterFabStack(),

        /// BODY
        body: Stack(
          children: [
            /// ORIGINAL CONTENT
            GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SafeArea(
                child: Column(
                  children: [
                    /// TOP BAR
                    Obx(() {
                      return controller.currentIndex.value == 0||controller.currentIndex.value ==2
                          ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        margin:
                        const EdgeInsets.only(bottom: 10,top: 0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 5,
                              spreadRadius: 1,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            controller.currentIndex.value==0?
                            Builder(
                              builder: (context) {
                                return Padding(
                                  padding:
                                  const EdgeInsets.all(8.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      Scaffold.of(context)
                                          .openDrawer();
                                    },
                                    child: SvgPicture.asset(
                                      "assets/images/menu.svg",
                                      colorFilter: ColorFilter.mode(
                                        Theme.of(context).primaryColor,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ):SizedBox(),

                            const Spacer(),

                            /// SEARCH PILL (UNCHANGED)
// Inside your MainView's AppBar / top container
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                              height: 40,
                              width: controller.isFocused.value
                                  ? MediaQuery.of(context).size.width * .75
                                  : 110,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.only(right: 10, left: 0),
                              alignment: Alignment.center,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Obx(
                                      () {
                                        final hasText = controller.searchText.value
                                            .trim()
                                            .isNotEmpty;

                                        return TextField(
                                          controller: controller.searchController,
                                          focusNode: controller.focusNode,
                                          textInputAction: TextInputAction.search,
                                          onSubmitted: (_) =>
                                              controller.performSearch(),
                                          cursorColor: Colors.black,
                                          style: const TextStyle(
                                            color: Colors.black,
                                          ),
                                          decoration: InputDecoration(
                                            hintText: "Search",
                                            hintStyle: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade500,
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                              borderSide: BorderSide.none,
                                            ),
                                            suffixIcon: hasText
                                                ? IconButton(
                                                    onPressed: () {
                                                      controller.searchController
                                                          .clear();
                                                      exploreController
                                                          .searchController
                                                          .clear();
                                                      exploreController
                                                          .clearUserSearch();
                                                      controller.focusNode
                                                          .requestFocus();
                                                    },
                                                    icon: const Icon(
                                                      Icons.close,
                                                      size: 18,
                                                      color: Colors.grey,
                                                    ),
                                                  )
                                                : null,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => controller.performSearch(),
                                    child: const Icon(Icons.search, size: 18, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                          : const SizedBox(width: 20);
                    }),

                    /// SCREENS (+ optional classic feed overlay on home)
                    Expanded(
                      child: Obx(() {
                        final tab = controller.currentIndex.value;
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 600),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,
                              transitionBuilder: (child, animation) {
                                final offsetAnimation = Tween<Offset>(
                                  begin: const Offset(0.3, 0),
                                  end: Offset.zero,
                                ).animate(animation);

                                final scaleAnimation = Tween<double>(
                                  begin: 0.7,
                                  end: 1.0,
                                ).animate(animation);

                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: offsetAnimation,
                                    child: ScaleTransition(
                                      scale: scaleAnimation,
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                              child: _buildPage(tab),
                            ),
                            if (tab == 0 &&
                                controller.searchText.value.trim().isNotEmpty)
                              Positioned.fill(
                                child: _HomeSearchResultsOverlay(
                                  exploreController: exploreController,
                                ),
                              ),
                          ],
                        );
                      }),
                    ),


                  ],
                ),
              ),
            ),

            /// BLUR LAYER
            if (controller.isDrawerOpen.value)
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: true,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                        sigmaX: 8, sigmaY: 8),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.15),
                    ),
                  ),
                ),
              ),
          ],
        ),

        bottomNavigationBar: const MainBottomNavigationBar(),
      );
    });
  }

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return const HomeView(key: ValueKey(0));
      case 1:
        return const ChatView(key: ValueKey(1));
      case 2:
        return  ExploreView(key: ValueKey(2));
      case 3:
        return const UserProfileView(key: ValueKey(3));
      default:
        return const HomeView(key: ValueKey(0));
    }
  }

}

class _HomeSearchResultsOverlay extends StatelessWidget {
  const _HomeSearchResultsOverlay({
    required this.exploreController,
  });

  final ExploreController exploreController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.scaffoldBackgroundColor,
      child: Obx(() {
        if (exploreController.isSearchingUsers.value &&
            exploreController.searchedUsers.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (exploreController.userSearchError.value != null &&
            exploreController.searchedUsers.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                exploreController.userSearchError.value!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          );
        }

        if (exploreController.searchedUsers.isEmpty) {
          return Center(
            child: Text(
              'No profiles found.',
              style: theme.textTheme.bodyLarge,
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: exploreController.searchedUsers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final user = exploreController.searchedUsers[index];
            return _HomeSearchUserTile(user: user);
          },
        );
      }),
    );
  }
}

class _HomeSearchUserTile extends StatelessWidget {
  const _HomeSearchUserTile({required this.user});

  final SearchUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        if (user.id != null) {
          Get.toNamed(AppRoutes.profile, arguments: user.id);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            NetworkUserAvatar(
              imageUrl: user.profilePhoto,
              displayName: user.displayName,
              radius: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'User ID: ${user.id ?? '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.displayName.isNotEmpty
                        ? user.displayName
                        : (user.email ?? user.studentId ?? ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withValues(
                        alpha: 0.72,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: theme.iconTheme.color?.withValues(alpha: 0.55),
            ),
          ],
        ),
      ),
    );
  }
}
