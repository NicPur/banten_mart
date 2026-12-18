import 'package:get/get.dart';

import 'app_routes.dart';
import '../models/product_model.dart';
import '../models/shop_model.dart';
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
import '../views/pages/seller_orders_page.dart';
import '../views/pages/seller_products_page.dart';
import '../views/pages/product_edit_page.dart';
import '../views/pages/product_success_page.dart';
import '../views/pages/shop_edit_page.dart';
import '../views/widgets/motion.dart';

class AppPages {
  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
      customTransition: PasarPageTransition(PasarEntrance.splash),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      customTransition: PasarPageTransition(PasarEntrance.login),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      customTransition: PasarPageTransition(PasarEntrance.register),
    ),
    GetPage(
      name: AppRoutes.buyerShell,
      customTransition: PasarPageTransition(PasarEntrance.catalog),
      page: () => const BuyerShellPage(),
      bindings: [CatalogBinding(), CartBinding()],
    ),
    GetPage(
      name: AppRoutes.sellerShell,
      customTransition: PasarPageTransition(PasarEntrance.seller),
      page: () => const SellerShellPage(),
      bindings: [CatalogBinding(), SellerBinding()],
    ),
    GetPage(
      name: AppRoutes.search,
      customTransition: PasarPageTransition(PasarEntrance.search),
      page: () => const SearchPage(),
      bindings: [CatalogBinding()],
    ),
    GetPage(
      name: AppRoutes.shopDetail,
      customTransition: PasarPageTransition(PasarEntrance.shop),
      page: () => ShopDetailPage(
        shop: (Get.arguments ?? ShopModel.demo(1)) as ShopModel,
      ),
      bindings: [CatalogBinding()],
    ),
    GetPage(
      name: AppRoutes.productDetail,
      customTransition: PasarPageTransition(PasarEntrance.detail),
      page: () => ProductDetailPage(product: Get.arguments! as ProductModel),
      bindings: [CatalogBinding(), CartBinding()],
    ),
    GetPage(
      name: AppRoutes.cart,
      customTransition: PasarPageTransition(PasarEntrance.cart),
      page: () => const CartPage(),
      bindings: [CartBinding()],
    ),
    GetPage(
      name: AppRoutes.checkout,
      customTransition: PasarPageTransition(PasarEntrance.checkout),
      page: () => const CheckoutPage(),
      bindings: [CartBinding(), CatalogBinding()],
    ),
    GetPage(
      name: AppRoutes.orderSuccess,
      page: () => const OrderSuccessPage(),
      customTransition: PasarPageTransition(PasarEntrance.orderSuccess),
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const HistoryPage(),
      customTransition: PasarPageTransition(PasarEntrance.history),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
      customTransition: PasarPageTransition(PasarEntrance.profile),
    ),
    GetPage(
      name: AppRoutes.sellerProducts,
      customTransition: PasarPageTransition(PasarEntrance.inventory),
      page: () => const SellerProductsPage(),
      bindings: [SellerBinding()],
    ),
    GetPage(
      name: AppRoutes.sellerOrders,
      customTransition: PasarPageTransition(PasarEntrance.sellerOrders),
      page: () => const SellerOrdersPage(),
      bindings: [SellerBinding()],
    ),
    GetPage(
      name: AppRoutes.productEdit,
      customTransition: PasarPageTransition(PasarEntrance.productForm),
      page: () {
        final arg = Get.arguments;
        return arg is ProductModel
            ? ProductEditPage()
            : const ProductEditPage();
      },
      bindings: [SellerBinding()],
    ),
    GetPage(
      name: AppRoutes.productSuccess,
      customTransition: PasarPageTransition(PasarEntrance.productSuccess),
      page: () => const ProductSuccessPage(),
    ),
    GetPage(
      name: AppRoutes.shopEdit,
      customTransition: PasarPageTransition(PasarEntrance.shopForm),
      page: () => const ShopEditPage(),
      bindings: [SellerBinding()],
    ),
  ];
}
