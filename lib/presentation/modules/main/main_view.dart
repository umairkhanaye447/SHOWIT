import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:showit/presentation/modules/userprofile/userprofile_view.dart';
import '../chat/chat_view.dart';
import '../drawer/drawer_view.dart';
import 'main_controller.dart';
import '../explore/explore_view.dart';
import '../home/home_view.dart';
import '../home/views/normal_feed_screen.dart';
import 'widgets/main_bottom_bar.dart';
import 'widgets/main_center_fab_stack.dart';

class MainView extends GetView<MainController> {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        resizeToAvoidBottomInset: false,

        drawer: controller.currentIndex.value == 0 ? AppDrawer() : null,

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
                      return controller.currentIndex.value == 0 ||
                              controller.currentIndex.value == 2
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              margin: const EdgeInsets.only(bottom: 10, top: 0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(.3),
                                    blurRadius: 5,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  controller.currentIndex.value == 0
                                      ? Builder(
                                          builder: (context) {
                                            return Padding(
                                              padding: const EdgeInsets.all(
                                                8.0,
                                              ),
                                              child: GestureDetector(
                                                behavior: HitTestBehavior.opaque,
                                                onTap: () {
                                                  Scaffold.of(
                                                    context,
                                                  ).openDrawer();
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.all(8),
                                                  child: SvgPicture.asset(
                                                    "assets/images/menu.svg",
                                                    color: Theme.of(
                                                      context,
                                                    ).primaryColor,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        )
                                      : SizedBox(),

                                  const Spacer(),

                                  /// SEARCH PILL (UNCHANGED)
                                  // Inside your MainView's AppBar / top container
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 350),
                                    curve: Curves.easeInOut,
                                    height: 40,
                                    width: controller.isFocused.value
                                        ? MediaQuery.of(context).size.width *
                                              .75
                                        : 110,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(30),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 6,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.only(
                                      right: 10,
                                      left: 0,
                                    ),
                                    alignment: Alignment.center,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller:
                                                controller.searchController,
                                            focusNode: controller.focusNode,
                                            textInputAction:
                                                TextInputAction.search,
                                            style: const TextStyle(color: Colors.black),
                                            onSubmitted: (_) =>
                                                controller.performSearch(),
                                            decoration: InputDecoration(
                                              hintText: "Search",
                                              hintStyle: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                                borderSide: BorderSide.none,
                                              ),
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () =>
                                              controller.performSearch(),
                                          child: const Icon(
                                            Icons.search,
                                            size: 18,
                                            color: Colors.grey,
                                          ),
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
                            if (tab == 0 && controller.showNormalFeed.value)
                              Positioned.fill(
                                child: Material(
                                  color: Theme.of(
                                    context,
                                  ).scaffoldBackgroundColor,
                                  child: const NormalFeedScreen(),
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
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(color: Colors.black.withOpacity(0.15)),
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
        return ExploreView(key: ValueKey(2));
      case 3:
        return const UserProfileView(key: ValueKey(3));
      default:
        return const HomeView(key: ValueKey(0));
    }
  }
}
