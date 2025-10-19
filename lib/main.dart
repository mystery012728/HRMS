import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hrms/constant/app_colors.dart';
import 'package:provider/provider.dart';

import 'core/all_providers_list.dart';
import 'core/routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCC0_IHroxwvli2F17bi0dYPcJp85d4VEw",
      appId: "1:327425123783:android:aa06d52e275039339e65e2",
      messagingSenderId: "327425123783",
      projectId: "hrms-bae47",
    ),
  );

  runApp(
    MultiProvider(
      providers: allProviderList(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HRMS',
      initialRoute: Routes.splash,
      onGenerateRoute: Routes.generateRoutes,
      theme: ThemeData(
        fontFamily: "Poppins",
        colorScheme: ColorScheme.fromSeed(seedColor: AppColor.primary),
        useMaterial3: true,
      ),
    );
  }
}