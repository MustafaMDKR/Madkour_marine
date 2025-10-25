import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:madkour_marine/providers/email_provider.dart';
import 'package:madkour_marine/providers/employee_provider.dart';
import 'package:madkour_marine/providers/finance_provider.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/language_provider.dart';
import 'providers/project_provider.dart';
import 'providers/service_request_provider.dart'; // Add this import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
        ChangeNotifierProvider(create: (_) => ServiceRequestProvider()),
        ChangeNotifierProvider(create: (_) => EmployeeProvider()),
        ChangeNotifierProvider(create: (_) => FinanceProvider()),
        ChangeNotifierProvider(create: (_) => EmailProvider()),
      ],
      child: const MarineServiceApp(),
    ),
  );
}
