import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:mynotes/core/routes/app_pages.dart';
import 'package:mynotes/core/services/local_notifications_service.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  runApp(const MyApp());

  // Initialize notifications after runApp to avoid blocking startup/splash screen removal
  LocalNotificationsService().initialize();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sticky Notes',
      debugShowCheckedModeBanner: false,
      onGenerateRoute: AppPages.generateRoute,
      initialRoute: '/',
    );
  }
}
