import 'package:flutter/material.dart';
import '../controllers/admin_controller.dart';
import '../controllers/auth_controller.dart';
import 'login_view.dart';
import '../theme.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key});
  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  final AdminController _adminCtrl = AdminController();
  final AuthController _authCtrl = AuthController();
  
  Map<String, dynamic>? clinic;
  List users = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    setState(() => isLoading = true);
    try {
      var data = await _adminCtrl.getClinicData();
      setState(() {
        clinic = data['clinic'];
        users = data['users'];
      });
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => isLoading = false);
  }

  void logout() async {
    await _authCtrl.logout();
    if(mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginView()));
  }

  void addUser() {
    TextEditingController nameCtrl = TextEditingController();
    TextEditingController emailCtrl = TextEditingController();
    TextEditingController passCtrl = TextEditingController();
    String role = 'patient';

    showDialog(context: context, builder: (context) {
      return StatefulBuilder(builder: (context, setDlgState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text("Add User", style: TextStyle(fontWeight: FontWeight.w600)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: AppTheme.inputDecoration("Name")),
                const SizedBox(height: 12),
                TextField(controller: emailCtrl, decoration: AppTheme.inputDecoration("Email")),
                const SizedBox(height: 12),
                TextField(controller: passCtrl, decoration: AppTheme.inputDecoration("Password"), obscureText: true),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: AppTheme.cardDecoration(),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: role,
                      items: ['patient', 'receptionist', 'doctor'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setDlgState(() => role = v!),
                    ),
                  ),
                )
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            TextButton(
              onPressed: () async {
                try {
                  await _adminCtrl.createUser(nameCtrl.text, emailCtrl.text, passCtrl.text, role);
                  if(!mounted) return;
                  Navigator.pop(context);
                  loadData(); // refresh list
                } catch(e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }, 
              child: const Text("Save", style: TextStyle(fontWeight: FontWeight.bold))
            )
          ],
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin"),
        leading: IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: addUser)
        ],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if(clinic != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.cardDecoration(),
                  child: Column(
                    children: [
                      Text(clinic!['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStat("Users", clinic!['userCount'].toString()),
                          _buildStat("Appts", clinic!['appointmentCount'].toString()),
                          _buildStat("Queue", clinic!['queueCount'].toString()),
                        ],
                      ),
                    ],
                  ),
                ),
              const Padding(
                padding: EdgeInsets.only(top: 24, bottom: 8, left: 8),
                child: Text("ALL USERS", style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              
              Container(
                decoration: AppTheme.cardDecoration(),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: users.length,
                  separatorBuilder: (_,__) => const Divider(height: 1, indent: 16),
                  itemBuilder: (context, i) {
                    var u = users[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      title: Text(u['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(u['email'], style: const TextStyle(color: AppTheme.textSecondary)),
                      trailing: Text(u['role'].toString().toUpperCase(), 
                        style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.bold)
                      ),
                    );
                  }
                ),
              )
            ],
          ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
      ],
    );
  }
}
