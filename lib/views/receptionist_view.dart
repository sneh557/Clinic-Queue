import 'package:flutter/material.dart';
import '../controllers/receptionist_controller.dart';
import '../controllers/auth_controller.dart';
import 'login_view.dart';
import '../theme.dart';

class ReceptionistView extends StatefulWidget {
  const ReceptionistView({super.key});
  @override
  State<ReceptionistView> createState() => _ReceptionistViewState();
}

class _ReceptionistViewState extends State<ReceptionistView> {
  final ReceptionistController _receptionistCtrl = ReceptionistController();
  final AuthController _authCtrl = AuthController();

  List queue = [];
  bool isLoading = false;
  DateTime dateValue = DateTime.now();

  @override
  void initState() {
    super.initState();
    loadQueue();
  }

  void loadQueue() async {
    setState(() => isLoading = true);
    try {
      var dateStr = dateValue.toString().split(' ')[0];
      var res = await _receptionistCtrl.getQueue(dateStr);
      setState(() => queue = res);
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => isLoading = false);
  }

  void updateStatus(int id, String status) async {
    try {
      await _receptionistCtrl.updateStatus(id, status);
      loadQueue();
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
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
        title: const Text("Receptionist"),
        leading: IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today), 
            onPressed: () async {
              DateTime? d = await showDatePicker(
                context: context,
                initialDate: dateValue,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (d != null) {
                setState(() => dateValue = d);
                loadQueue();
              }
            }
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: loadQueue)
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            width: double.infinity,
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Queue Date", style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                Text(dateValue.toString().split(' ')[0], style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 16)),
              ],
            ),
          ),
          const Divider(height: 1),
          
          Expanded(
            child: isLoading 
              ? const Center(child: CircularProgressIndicator())
              : queue.isEmpty 
                  ? const Center(child: Text("No Queue Found", style: TextStyle(color: AppTheme.textSecondary)))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Container(
                          decoration: AppTheme.cardDecoration(),
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: queue.length,
                            separatorBuilder: (_,__) => const Divider(height: 1, indent: 16),
                            itemBuilder: (context, i) {
                              var q = queue[i];
                              var pName = q['appointment']?['patient']?['name'] ?? 'Unknown';
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                leading: CircleAvatar(
                                  backgroundColor: AppTheme.primary.withOpacity(0.1),
                                  foregroundColor: AppTheme.primary,
                                  child: Text(q['tokenNumber'].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                                title: Text(pName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text("Status: ${q['status']}", style: const TextStyle(color: AppTheme.textSecondary)),
                                trailing: _buildActionRow(q),
                              );
                            }
                          ),
                        )
                      ],
                    )
          )
        ],
      ),
    );
  }

  Widget _buildActionRow(dynamic q) {
    if(q['status'] == 'waiting') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: ()=>updateStatus(q['id'], 'in-progress'), 
            style: TextButton.styleFrom(foregroundColor: Colors.green),
            child: const Text("Call In")
          ),
          TextButton(
            onPressed: ()=>updateStatus(q['id'], 'skipped'), 
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Skip")
          ),
        ],
      );
    } else if(q['status'] == 'in_progress' || q['status'] == 'in-progress') {
      return TextButton(
        onPressed: ()=>updateStatus(q['id'], 'done'), 
        child: const Text("Mark Done", style: TextStyle(fontWeight: FontWeight.bold))
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
      child: Text(q['status'].toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.grey)),
    );
  }
}
