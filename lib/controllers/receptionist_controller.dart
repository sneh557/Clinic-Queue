import '../api.dart';

class ReceptionistController {
  Future<List> getQueue(String date) async {
    try {
      var res = await Api.get("/queue?date=$date");
      return res ?? [];
    } catch(e) {
      if(e.toString().contains("No items") || e.toString().contains("null")) {
        return [];
      }
      rethrow;
    }
  }

  Future<void> updateStatus(int id, String status) async {
    await Api.patch("/queue/$id", {"status": status});
  }
}
