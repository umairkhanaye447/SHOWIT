import 'package:showit/data/models/login_model.dart';
import 'package:showit/data/models/register_model.dart';
import 'package:showit/data/services/auth_service.dart';

class AuthRepository {

  final AuthService authService;

  AuthRepository(this.authService);

  Future<LoginModel> login(
      String email,
      String password) async {
    final response=await authService.login(email, password);
    return LoginModel.fromJson(response) ;
  }
  Future<RegisterModel> register(
      String name,
      String email,
      String password,
      String confirmPassword,
      List<String> interests,
      ) async {
   final response= await authService.register(
      name,
      email,
      password,
      confirmPassword,
      interests,
    );
    return RegisterModel.fromJson(response);
  }

  Future<void> logout() async {

    await authService.logout();

  }


}
