import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../src/BottomNavBar/bottom_navigation_bar_provider.dart';
import '../src/Splash/splash_provider.dart';

List<SingleChildWidget> allProviderList() {
  return [
    ChangeNotifierProvider(create: (_) => SplashProvider()),
    ChangeNotifierProvider(create: (_) => BottomNavProvider()),

  ];
}
