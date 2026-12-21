import 'package:get/get.dart';

import '../controllers/catalog_controller.dart';
import '../controllers/seller_controller.dart';

class SellerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SellerController());

    Get.lazyPut(() => CatalogController());
  }
}
