import 'package:get/get.dart';
import 'package:showit/data/repositories/create_post_repository.dart';
import 'package:showit/data/services/create_post_service.dart';

import '../../core/network/api_client.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/home_repository.dart';
import '../../data/repositories/user_profile_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/profile_service.dart';
import '../../data/services/home_service.dart';
import '../../data/services/user_profile_service.dart';
import '../modules/explore/explore_controller.dart';
import '../modules/drawer/drawer_controller.dart';
import '../modules/userprofile/user_profile_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    /// Core
    Get.put(ApiClient(), permanent: true);

    /// Auth
    Get.lazyPut<AuthService>(() => AuthService(Get.find()), fenix: true);
    Get.lazyPut<AuthRepository>(() => AuthRepository(Get.find()), fenix: true);
    Get.lazyPut<CreatePostService>(
      () => CreatePostService(Get.find()),
      fenix: true,
    );

    Get.lazyPut<CreatePostRepository>(
      () => CreatePostRepository(Get.find()),
      fenix: true,
    );

    /// Home / Explore
    Get.lazyPut<HomeService>(() => HomeService(Get.find()));
    Get.lazyPut<HomeRepository>(() => HomeRepository(Get.find()));
    Get.lazyPut<ExploreController>(
      () => ExploreController(Get.find()),
      fenix: true,
    );

    /// User Profile
    Get.lazyPut<UserProfileService>(
      () => UserProfileService(Get.find()),
      fenix: true,
    );
    Get.lazyPut<UserProfileRepository>(
      () => UserProfileRepository(Get.find()),
      fenix: true,
    );
    Get.lazyPut<UserProfileController>(
      () => UserProfileController(Get.find()),
      fenix: true,
    );
    Get.lazyPut<ProfileService>(() => ProfileService(Get.find()), fenix: true);
    Get.lazyPut<ProfileRepository>(
      () => ProfileRepository(Get.find()),
      fenix: true,
    );

    /// Global UI Controllers
    Get.put(AppDrawerController(Get.find<AuthRepository>()), permanent: true);
  }
}
