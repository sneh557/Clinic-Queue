import 'package:flutter/material.dart';
import '../controllers/patient_controller.dart';
import '../controllers/auth_controller.dart';
import 'login_view.dart';
import '../theme.dart';

class PatientView extends StatefulWidget {
  const PatientView({super.key});
  @override
  State<PatientView> createState() => _PatientViewState();
}

class _PatientViewState extends State<PatientView> {
  final PatientController _patientCtrl = PatientController();
  final AuthController _authCtrl = AuthController();
  
  List appointments = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadAppointments();
  }

  void loadAppointments() async {
    setState(() => isLoading = true);
    try {
      var res = await _patientCtrl.getAppointments();
      setState(() => appointments = res);
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => isLoading = false);
  }

  void bookAppointment() {
    DateTime? date;
    TextEditingController timeCtrl = TextEditingController(); 

    showDialog(context: context, builder: (context) {
      return StatefulBuilder(builder: (context, setDlgState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text("Book Appointment", style: TextStyle(fontWeight: FontWeight.w600)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                decoration: AppTheme.cardDecoration(),
                child: TextButton.icon(
                  onPressed: () async {
                    DateTime? d = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (d != null) setDlgState(() => date = d);
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: Text(date == null ? "Select Date" : date.toString().split(' ')[0]),
                  style: TextButton.styleFrom(
                    foregroundColor: date == null ? AppTheme.textSecondary : AppTheme.textPrimary,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: timeCtrl, 
                decoration: AppTheme.inputDecoration("Time (e.g. 10:00-10:15)")
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            TextButton(
              onPressed: () async {
                if (date == null || timeCtrl.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Select Date and Time")));
                  return;
                }
                try {
                  await _patientCtrl.bookAppointment(date.toString().split(' ')[0], timeCtrl.text);
                  if(!mounted) return;
                  Navigator.pop(context);
                  loadAppointments();
                } catch(e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }, 
              child: const Text("Book", style: TextStyle(fontWeight: FontWeight.bold))
            )
          ],
        );
      });
    });
  }

  void viewDetails(int id) async {
    try {
      var res = await _patientCtrl.getAppointmentDetails(id);
      if(!mounted) return;
      showDialog(context: context, builder: (context) {
        var p = res['prescription'];
        var r = res['report'];
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text("Details", style: TextStyle(fontWeight: FontWeight.w600)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("PRESCRIPTION", style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                  child: p != null ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Notes: ${p['notes']}", style: const TextStyle(fontWeight: FontWeight.w500)),
                      const Divider(),
                      for(var m in p['medicines'] ?? [])
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text("• ${m['name']} (${m['dosage']})", style: const TextStyle(fontSize: 14)),
                        )
                    ],
                  ) : const Text("No prescription yet", style: TextStyle(color: AppTheme.textSecondary, fontStyle: FontStyle.italic)),
                ),
                
                const SizedBox(height: 20),
                const Text("REPORT", style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                  child: r != null ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Diagnosis: ${r['diagnosis']}", style: const TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text("Remarks: ${r['remarks']}", style: const TextStyle(color: AppTheme.textSecondary)),
                    ],
                  ) : const Text("No report yet", style: TextStyle(color: AppTheme.textSecondary, fontStyle: FontStyle.italic)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: ()=>Navigator.pop(context), 
              child: const Text("Close", style: TextStyle(fontWeight: FontWeight.bold))
            )
          ],
        );
      });
    } catch(e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void logout() async {
    await _authCtrl.logout();
    if(mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginView()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Patient"),
        leading: IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: bookAppointment)
        ],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 8, left: 8),
                child: Text("MY APPOINTMENTS", style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              
              if(appointments.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(32), child: Text("No Appointments", style: TextStyle(color: AppTheme.textSecondary))))
              else
                Container(
                  decoration: AppTheme.cardDecoration(),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: appointments.length,
                    separatorBuilder: (_,__) => const Divider(height: 1, indent: 16),
                    itemBuilder: (context, i) {
                      var a = appointments[i];
                      var q = a['queueEntry'];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text("${a['appointmentDate']}", style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: AppTheme.primary.withAlpha(25), borderRadius: BorderRadius.circular(4)),
                              child: Text(a['status'].toUpperCase(), style: const TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                            )
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text("Time: ${a['timeSlot']}", style: const TextStyle(color: AppTheme.textSecondary)),
                            const SizedBox(height: 4),
                            if (q != null) ...[
                              Text("Queue Position: #${q['tokenNumber']}", style: const TextStyle(fontWeight: FontWeight.w500)),
                              Text("Queue Status: ${q['status']}", style: TextStyle(color: q['status'] == 'in_progress' ? Colors.green : AppTheme.textSecondary)),
                            ]
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                        onTap: () => viewDetails(a['id']),
                      );
                    }
                  ),
                )
            ],
          ),
    );
  }
}
