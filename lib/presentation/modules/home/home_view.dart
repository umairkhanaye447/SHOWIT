import 'package:flutter/material.dart';

import 'widgets/home_feed_reels_tabs.dart';
import 'views/reels_screen.dart';
import 'views/video_feed_screen.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        PageView(
          controller: _pageController,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(
            parent: PageScrollPhysics(),
          ),
          children: const [
            VideoFeedScreen(),
            ReelsScreen(),
          ],
        ),
        SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: HomeFeedReelsTabs(pageController: _pageController),
            ),
          ),
        ),
      ],
    );
  }
}
