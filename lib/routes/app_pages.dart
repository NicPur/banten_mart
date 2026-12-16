import 'package:get/get.dart';
import '../views/auth/login_view.dart';
import '../views/home/home_view.dart';

class AppRoutes {
  static const login = '/login';
  static const home = '/home';
}

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(name: AppRoutes.home, page: () => const HomeView()),
  ];
}