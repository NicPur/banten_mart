import 'package:get/get.dart';

import 'app_routes.dart';
import '../models/product_model.dart';
import '../models/shop_model.dart';
import '../bindings/auth_binding.dart';
import '../bindings/catalog_binding.dart';
import '../bindings/cart_binding.dart';
import '../bindings/seller_binding.dart';
import '../views/pages/splash_page.dart';
import '../views/pages/login_page.dart';
import '../views/pages/register_page.dart';
import '../views/pages/buyer_shell_page.dart';
import '../views/pages/seller_shell_page.dart';
import '../views/pages/search_page.dart';
import '../views/pages/shop_detail_page.dart';
import '../views/pages/product_detail_page.dart';
import '../views/pages/cart_page.dart';
import '../views/pages/checkout_page.dart';
import '../views/pages/order_success_page.dart';
import '../views/pages/history_page.dart';
import '../views/pages/profile_page.dart';
import '../views/pages/seller_products_page.dart';
import '../views/pages/product_edit_page.dart';

class AppPages {
  static final List<GetPage<dynamic>> routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashPage()),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      bindings: [AuthBinding()],
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      bindings: [AuthBinding()],
    ),
    GetPage(
      name: AppRoutes.buyerShell,
      page: () => const BuyerShellPage(),
      bindings: [CatalogBinding(), CartBinding()],
    ),
    GetPage(
      name: AppRoutes.sellerShell,
      page: () => const SellerShellPage(),
      bindings: [CatalogBinding(), SellerBinding()],
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => const SearchPage(),
      bindings: [CatalogBinding()],
    ),
    GetPage(
      name: AppRoutes.shopDetail,
      page: () => ShopDetailPage(
        shop: (Get.arguments ?? ShopModel.demo(1)) as ShopModel,
      ),
      bindings: [CatalogBinding()],
    ),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => ProductDetailPage(product: Get.arguments! as ProductModel),
      bindings: [CatalogBinding(), CartBinding()],
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartPage(),
      bindings: [CartBinding()],
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutPage(),
      bindings: [CartBinding()],
    ),
    GetPage(name: AppRoutes.orderSuccess, page: () => const OrderSuccessPage()),
    GetPage(name: AppRoutes.history, page: () => const HistoryPage()),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
      bindings: [AuthBinding()],
    ),
    GetPage(
      name: AppRoutes.sellerProducts,
      page: () => const SellerProductsPage(),
      bindings: [SellerBinding()],
    ),
    GetPage(
      name: AppRoutes.productEdit,
      page: () {
        final arg = Get.arguments;
        return arg is ProductModel
            ? ProductEditPage()
            : const ProductEditPage();
      },
      bindings: [SellerBinding()],
    ),
  ];
}
