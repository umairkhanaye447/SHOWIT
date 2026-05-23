import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showit/firebase_options.dart';
import 'core/services/messaging_service.dart';
import 'data/services/deeplink_service.dart';
import 'presentation/routes/app_routes.dart';
import 'presentation/routes/app_pages.dart';
import 'presentation/bindings/initial_binding.dart';
import 'core/constants/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Must be called first

  runApp(const MyApp());

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error, stack) {
    // Early Firebase init failures should not prevent the app from loading.
    debugPrint('Firebase initialization failed: $error');
    debugPrint('$stack');
  }

  MessagingService.initialize().catchError((error, stack) {
    debugPrint('MessagingService initialization failed: $error');
    debugPrint('$stack');
  });

  DeepLinkService().init();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ShowIt',
      initialRoute: AppRoutes.splash,
      // home: ViewPage(),
      initialBinding: InitialBinding(),
      getPages: AppPages.pages,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system, // 🔥
    );
  }
}
