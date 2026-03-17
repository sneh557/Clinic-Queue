import '../api.dart';

class PatientController {
  Future<List> getAppointments() async {
    try {
      var res = await Api.get("/appointments/my");
      return res ?? [];
    } catch(e) {
      if(e.toString().contains("No items") || e.toString().contains("null")) {
        return [];
      }
      rethrow;
    }
  }

  Future<void> bookAppointment(String date, String time) async {
    await Api.post("/appointments", {
      "appointmentDate": date,
      "timeSlot": time
    });
  }

  Future<Map<String, dynamic>> getAppointmentDetails(int id) async {
    var res = await Api.get("/appointments/$id");
    return res;
  }
}
