import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import 'admin_view.dart';
import 'patient_view.dart';
import 'receptionist_view.dart';
import 'doctor_view.dart';
import '../theme.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});
  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController _authCtrl = AuthController();
  
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController passCtrl = TextEditingController();
  bool isLoading = false;

  void handleLogin() async {
    setState(() => isLoading = true);
    try {
      var role = await _authCtrl.login(emailCtrl.text, passCtrl.text);
      if(!mounted) return;
      
      if(role == 'admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminView()));
      } else if(role == 'patient') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const PatientView()));
      } else if(role == 'receptionist') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ReceptionistView()));
      } else if(role == 'doctor') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DoctorView()));
      }
    } catch(e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.local_hospital, size: 64, color: AppTheme.primary),
              const SizedBox(height: 24),
              const Text(
                "Clinic Sign In",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              
              TextField(
                controller: emailCtrl,
                decoration: AppTheme.inputDecoration("Email Address"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passCtrl,
                decoration: AppTheme.inputDecoration("Password"),
                obscureText: true,
              ),
              const SizedBox(height: 32),
              
              isLoading 
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: handleLogin, 
                    style: AppTheme.primaryButton(),
                    child: const Text("Sign In")
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
