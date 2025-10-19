import 'package:hrms/src/Profile/profile_card_provider.dart';
import 'package:hrms/src/Staff/AddStaff/add_staff_provider.dart';
import 'package:hrms/src/Staff/MyStaffMember/my_staff_provider.dart';
import 'package:hrms/src/Login/login_provider.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../src/BottomNavBar/bottom_navigation_bar_provider.dart';
import '../src/Splash/splash_provider.dart';

List<SingleChildWidget> allProviderList() {
  return [
    ChangeNotifierProvider(create: (_) => SplashProvider()),
    ChangeNotifierProvider(create: (_) => BottomNavProvider()),
    ChangeNotifierProvider(create: (_) => ProfileCardProvider()),
    ChangeNotifierProvider(create: (_) => AddStaffProvider()),
    ChangeNotifierProvider(create: (_) => MyStaffProvider()),
    ChangeNotifierProvider(create: (_) => LoginProvider()),

  ];
}
