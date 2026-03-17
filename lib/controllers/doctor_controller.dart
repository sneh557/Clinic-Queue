import 'dart:developer' as dev;
import '../api.dart';

class DoctorController {
  Future<List> getQueue() async {
    try {
      var res = await Api.get("/doctor/queue");
      if (res != null && res is List && res.isNotEmpty) {
        // Print first item keys so we can see exact field names
        dev.log("Doctor queue first item keys: ${res[0].keys.toList()}", name: "DoctorCtrl");
        dev.log("Doctor queue first item: ${res[0]}", name: "DoctorCtrl");
      }
      return res ?? [];
    } catch(e) {
      if(e.toString().contains("No items") || e.toString().contains("null")) {
        return [];
      }
      rethrow;
    }
  }

  Future<void> addPrescription(int apptId, String mName, String mDosage, String mDuration, String notes) async {
    dev.log("Posting prescription for apptId: $apptId", name: "DoctorCtrl");
    await Api.post("/prescriptions/$apptId", {
      "medicines": [{"name": mName, "dosage": mDosage, "duration": mDuration}],
      "notes": notes
    });
  }

  Future<void> addReport(int apptId, String diagnosis, String test, String remarks) async {
    dev.log("Posting report for apptId: $apptId", name: "DoctorCtrl");
    await Api.post("/reports/$apptId", {
      "diagnosis": diagnosis,
      "testRecommended": test,
      "remarks": remarks
    });
  }
}
