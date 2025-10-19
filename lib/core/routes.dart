import 'package:flutter/material.dart';
  import 'package:hrms/src/Home/home_screen.dart';
  import 'package:hrms/src/Login/login_screen.dart';

  import '../src/BottomNavBar/bottom_navigation_bar_screen.dart';
  import '../src/Profile/profile_card_screen.dart';
  import '../src/Splash/splash_screen.dart';

  class Routes {
    static const String splash = "/splash";
    static const String login = "/login";

    static const String bottomNavBar = "/bottomNavBar";

    static const String home = "/home";
    static const String profile = "/profile";


    static Route<dynamic>? generateRoutes(RouteSettings settings){

      final name = settings.name;
      final argument = settings.arguments;

      switch(name) {
        case Routes.splash:
          return _buildPage(const SplashScreen());

        case Routes.login:
          return _buildPage(const LoginScreen());

        case Routes.bottomNavBar:
          return _buildPage(const BottomNavScreen());

        case Routes.home:
          return _buildPage(const HomeScreenCompact());

        case Routes.profile:
          return _buildPage(const ProfileScreen());

      }
    }

    static MaterialPageRoute _buildPage(Widget page) {
      return MaterialPageRoute(
          builder: (context){
            return page;
          }
      );
    }


  }