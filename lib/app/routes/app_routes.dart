class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const buyerShell = '/buyer-shell';
  static const sellerShell = '/seller-shell';
  static const search = '/search';
  static const shopDetail = '/shop-detail';
  static const productDetail = '/product-detail';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const orderSuccess = '/order-success';
  static const history = '/history';
  static const profile = '/profile';
  static const sellerProducts = '/seller-products';
  static const sellerOrders = '/seller-orders';
  static const productEdit = '/product-edit';
  static const productSuccess = '/product-success';
  static const shopEdit = '/shop-edit';

  static String afterAuth({required bool seller, required bool checkout}) =>
      seller ? sellerShell : (checkout ? AppRoutes.checkout : buyerShell);
}
