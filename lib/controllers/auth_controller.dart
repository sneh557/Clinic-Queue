import '../api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController {
  Future<String?> login(String email, String password) async {
    var res = await Api.post("/auth/login", {
      "email": email,
      "password": password
    });
    
    var prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', res['token']);
    await prefs.setString('role', res['user']['role']);
    await prefs.setString('name', res['user']['name']);

    return res['user']['role'];
  }

  Future<void> logout() async {
    var prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
