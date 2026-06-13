import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/presentation/modules/choose_interests/choose-interest_view.dart';
import 'package:showit/presentation/modules/choose_interests/choose_interest_binding.dart';
import 'package:showit/presentation/modules/comment/comment_binding.dart';
import 'package:showit/presentation/modules/comment/comment_view.dart';
import 'package:showit/presentation/modules/download/download_view.dart';
import 'package:showit/presentation/modules/onboarding/onboarding.dart';
import 'package:showit/presentation/modules/userprofile/edituserprofile/edit_profile_view.dart';
import '../modules/create_post/create_post_binding.dart';
import '../modules/create_post/create_post_view.dart';
import '../modules/create_post/create_write_post_binding.dart';
import '../modules/create_post/create_write_post_view.dart';
import '../modules/explore/bindings/pinterest_detail_binding.dart';
import '../modules/explore/views/pinterest_detail_view.dart';
import '../modules/post_detail_view.dart';
import '../modules/userprofile/user_profile_binding.dart';
import '../modules/userprofile/userprofile_view.dart';
import 'app_routes.dart';
import '../modules/main/main_view.dart';
import '../modules/main/main_binding.dart';
import '../modules/splash/splash_view.dart';
import '../modules/splash/splash_binding.dart';
import '../modules/auth/login/login_view.dart';
import '../modules/auth/login/login_binding.dart';
import '../modules/auth/register/register_view.dart';
import '../modules/auth/register/register_binding.dart';
import '../modules/home/bindings/video_feed_detail_binding.dart';
import '../modules/home/home_view.dart';
import '../modules/home/views/reels_screen.dart';
import '../modules/home/views/video_feed_detail_view.dart';
import '../modules/profile/profile_view.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => SplashView(),
      binding: SplashBinding(),
    ),

    GetPage(
      name: AppRoutes.login,
      page: () => LoginView(),
      binding: LoginBinding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => RegisterView(),
      binding: RegisterBinding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.reels,
      page: () => const ReelsScreen(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 350),
    ),
    GetPage(
      name: AppRoutes.videoFeedDetail,
      page: () => const VideoFeedDetailView(),
      binding: VideoFeedDetailBinding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => MainView(),
      binding: MainBinding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => ProfileView(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.userprofile,
      page: () => UserProfileView(),
      binding: UserProfileBinding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.comment,
      page: () => CommentView(),
      binding: CommentBinding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.download,
      page: () => DownloadView(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.createwritePost,
      page: () => const CreateWritePostView(),
      binding: CreateWritePostBinding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.createPost,
      page: () => CreatePostView(),
      binding: CreatePostBinding(),
    ),

    GetPage(
      name: AppRoutes.editProfile,
      page: () => EditProfileView(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.chooseInterest,
      page: () => const ChooseInterestView(),
      binding: ChooseInterestBinding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(
      name: AppRoutes.onBoarding,
      page: () => const OnBoarding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 650),
    ),
    GetPage(name: "/postDetail", page: () => PostDetailView()),
    GetPage(
      name: AppRoutes.pinterestDetail,
      page: () => const PinterestDetailView(),
      binding: PinterestDetailBinding(),
      customTransition: SoftZoomTransition(),
      transitionDuration: const Duration(milliseconds: 250),
    ),
  ];
}

class SoftZoomTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutQuart,
    );

    return ScaleTransition(
      scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
        child: child,
      ),
    );
  }
}

class LiquidSlideTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutQuart, // smooth liquid easing
    );

    final offsetAnimation = Tween<Offset>(
      begin: const Offset(0.25, 0), // not full screen, subtle
      end: Offset.zero,
    ).animate(curved);

    return SlideTransition(
      position: offsetAnimation,
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.7, end: 1.0).animate(curved),
        child: child,
      ),
    );
  }
}
