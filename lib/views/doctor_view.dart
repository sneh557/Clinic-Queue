import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import '../controllers/doctor_controller.dart';
import '../controllers/auth_controller.dart';
import 'login_view.dart';
import '../theme.dart';

class DoctorView extends StatefulWidget {
  const DoctorView({super.key});
  @override
  State<DoctorView> createState() => _DoctorViewState();
}

class _DoctorViewState extends State<DoctorView> {
  final DoctorController _doctorCtrl = DoctorController();
  final AuthController _authCtrl = AuthController();

  List queue = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadQueue();
  }

  void loadQueue() async {
    setState(() => isLoading = true);
    try {
      var res = await _doctorCtrl.getQueue();
      setState(() => queue = res);
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => isLoading = false);
  }

  void executeAction(int apptId, String patientName) {
    TextEditingController mName = TextEditingController();
    TextEditingController mDosage = TextEditingController();
    TextEditingController notes = TextEditingController();
    
    TextEditingController diag = TextEditingController();
    TextEditingController test = TextEditingController();
    TextEditingController rem = TextEditingController();

    showModalBottomSheet(
      context: context, 
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: AppTheme.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))
          ),
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text("Patient: $patientName", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                const TabBar(
                  labelColor: AppTheme.primary,
                  unselectedLabelColor: AppTheme.textSecondary,
                  indicatorColor: AppTheme.primary,
                  tabs: [Tab(text: "Prescription"), Tab(text: "Report")],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Prescription
                      ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8, left: 8),
                            child: Text("MEDICINE DETAILS", style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: AppTheme.cardDecoration(),
                            child: Column(
                              children: [
                                TextField(controller: mName, decoration: AppTheme.inputDecoration("Medicine Name")),
                                const Divider(height: 1),
                                TextField(controller: mDosage, decoration: AppTheme.inputDecoration("Dosage (e.g. 500mg)")),
                                const Divider(height: 1),
                                TextField(controller: notes, decoration: AppTheme.inputDecoration("Notes")),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () async {
                              try {
                                await _doctorCtrl.addPrescription(apptId, mName.text, mDosage.text, "3 days", notes.text);
                                if(!mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Prescription Saved")));
                              } catch(e) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                              }
                            },
                            style: AppTheme.primaryButton(),
                            child: const Text("Save Prescription"),
                          )
                        ],
                      ),
                      // Report
                      ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8, left: 8),
                            child: Text("DIAGNOSTICS & TESTS", style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: AppTheme.cardDecoration(),
                            child: Column(
                              children: [
                                TextField(controller: diag, decoration: AppTheme.inputDecoration("Diagnosis")),
                                const Divider(height: 1),
                                TextField(controller: test, decoration: AppTheme.inputDecoration("Recommended Pathologies")),
                                const Divider(height: 1),
                                TextField(controller: rem, decoration: AppTheme.inputDecoration("Final Remarks")),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () async {
                              try {
                                await _doctorCtrl.addReport(apptId, diag.text, test.text, rem.text);
                                if(!mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Report Saved")));
                              } catch(e) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                              }
                            },
                            style: AppTheme.primaryButton(),
                            child: const Text("Save Report"),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  void logout() async {
    await _authCtrl.logout();
    if(mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginView()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Doctor"),
        leading: IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: loadQueue)
        ],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 8, left: 8),
                child: Text("TODAY'S QUEUE", style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              if(queue.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(32), child: Text("No Patients in Queue", style: TextStyle(color: AppTheme.textSecondary))))
              else
                Container(
                  decoration: AppTheme.cardDecoration(),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: queue.length,
                    separatorBuilder: (_,__) => const Divider(height: 1, indent: 16),
                    itemBuilder: (context, i) {
                      var q = queue[i];
                      var isPlayableStatus = q['status'] == 'in_progress' || q['status'] == 'in-progress' || q['status'] == 'done';
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: isPlayableStatus ? AppTheme.primary.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                          foregroundColor: isPlayableStatus ? AppTheme.primary : AppTheme.textSecondary,
                          child: Text(q['tokenNumber'].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        title: Text(q['patientName'], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                        subtitle: Text("Status: ${q['status']}", style: TextStyle(color: isPlayableStatus ? Colors.green : AppTheme.textSecondary)),
                        trailing: isPlayableStatus 
                          ? const Icon(Icons.edit_document, color: AppTheme.primary)
                          : const Icon(Icons.lock, color: Colors.grey),
                        onTap: isPlayableStatus 
                          ? () {
                              // Handle both possible field names from the API
                              var apptId = q['appointmentId'] ?? q['appointment_id'] ?? q['appointment']?['id'] ?? 0;
                              dev.log("Tapped patient, apptId: $apptId, keys: ${q.keys.toList()}", name: "DoctorView");
                              executeAction(apptId, q['patientName'] ?? q['patient_name'] ?? 'Patient');
                            }
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Receptionist must set patient to in-progress first")));
                            },
                      );
                    }
                  ),
                )
            ],
          ),
    );
  }
}
