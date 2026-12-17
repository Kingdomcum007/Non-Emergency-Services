// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'controllers/appointment_controller.dart';
import 'controllers/chat_controller.dart';
import 'controllers/medical_history_controller.dart';
import 'views/screens/loading_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: 'env');
  runApp(const HospitalApp());
}

class HospitalApp extends StatelessWidget {
  const HospitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => AppointmentController()),
        ChangeNotifierProvider(create: (_) => ChatController()),
        ChangeNotifierProvider(create: (_) => MedicalHistoryController()),
      ],
      child: MaterialApp(
        title: 'Hospital Services',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const LoadingScreen(),
      ),
    );
  }
}
