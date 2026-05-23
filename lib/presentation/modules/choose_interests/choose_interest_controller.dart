import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:showit/data/repositories/auth_repository.dart';
import 'package:showit/core/network/network_exceptions.dart';
import '../../../data/models/register_model.dart';
import '../../routes/app_routes.dart';

class ChooseInterestController extends GetxController {

  final AuthRepository authRepository;

  ChooseInterestController(this.authRepository);

  /// Interests list
  final List<String> interests = [
    "Entertainment",
    "Sports",
    "Movies",
    "Gaming",
    "Technology",
    "Photography",
    "Spirituality",
    "Health & Fitness",
    "Science & Innovation",
    "Art & Design",
    "Education",
    "Travel & Tourism",
  ];

  /// Selected interests
  RxList<String> selected = <String>[].obs;

  /// Register data
  late String name;
  late String email;
  late String password;
  late String confirmPassword;

  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();

    final data = Get.arguments;

    name = data["name"];
    email = data["email"];
    password = data["password"];
    confirmPassword = data["confirmPassword"];
  }

  void toggleInterest(String interest) {

    if (selected.contains(interest)) {
      selected.remove(interest);
    } else {
      selected.add(interest);
    }

  }

  Future<void> registerUser() async {

    if (selected.isEmpty) {
      Get.snackbar("Error", "Please select at least one interest");
      return;
    }

    try {

      isLoading.value = true;

      /// Call the repository and parse into RegisterModel
      RegisterModel response = await authRepository.register(
        name,
        email,
        password,
        confirmPassword,
        selected,
      );

      if (response.success == true && response.data != null) {

        Get.snackbar("Success", response.message ?? "Account created");
        Get.offAllNamed(AppRoutes.login); // Go to login page
      } else {
        Get.snackbar("Error", response.message ?? "Registration failed");
      }

    } catch (e) {

      if (e is DioException) {

        final message = NetworkExceptions.getErrorMessage(e);
        Get.snackbar("Error", message);

      } else {

        Get.snackbar("Error", "Unexpected error");

      }

    } finally {

      isLoading.value = false;

    }
  }
}
