import '../api.dart';

class AdminController {
  Future<Map<String, dynamic>> getClinicData() async {
    var c = await Api.get("/admin/clinic");
    var u = await Api.get("/admin/users");
    return {
      "clinic": c,
      "users": u ?? []
    };
  }

  Future<void> createUser(String name, String email, String password, String role) async {
    await Api.post("/admin/users", {
      "name": name,
      "email": email,
      "password": password,
      "role": role
    });
  }
}
