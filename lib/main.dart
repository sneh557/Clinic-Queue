import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'views/login_view.dart';
import 'views/admin_view.dart';
import 'views/patient_view.dart';
import 'views/receptionist_view.dart';
import 'views/doctor_view.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  final role = prefs.getString('role');

  Widget home = const LoginView();
  if (token != null && role != null) {
    if (role == 'admin') home = const AdminView();
    else if (role == 'patient') home = const PatientView();
    else if (role == 'receptionist') home = const ReceptionistView();
    else if (role == 'doctor') home = const DoctorView();
  }

  runApp(MaterialApp(
    title: 'Clinic App',
    theme: AppTheme.lightTheme,
    home: home,
    debugShowCheckedModeBanner: false,
  ));
}