import 'package:get/get.dart';

import '../controllers/catalog_controller.dart';
import '../controllers/seller_controller.dart';

class SellerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SellerController());
    // Seller pages also need the catalog to work.
    Get.lazyPut(() => CatalogController());
  }
}
