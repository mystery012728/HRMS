import 'package:flutter/material.dart';
import 'package:hrms/constant/app_colors.dart';
import 'package:provider/provider.dart';

import 'core/all_providers_list.dart';
import 'core/routes.dart';

void main() {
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
