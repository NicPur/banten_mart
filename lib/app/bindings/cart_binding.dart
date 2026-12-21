import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../controllers/order_controller.dart';

class CartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CartController());

    Get.lazyPut(() => OrderController());
  }
}
