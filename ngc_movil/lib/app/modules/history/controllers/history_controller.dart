import 'package:get/get.dart';
import 'package:ngc_movil/app/data/constants.dart';
import 'package:ngc_movil/app/data/preference.service.dart';
import 'package:ngc_movil/app/data/supabase.service.dart';
import 'package:ngc_movil/models/route_map.dart';
import 'package:ngc_movil/models/user.dart';

class HistoryController extends GetxController {
  //TODO: Implement HistoryController

  final isLoading = true.obs;
  final routes = <RouteMap>[].obs;
  final userLoged = User().obs;

  final supabase = Get.put(SupabaseService());
  
  @override
  void onInit() {
    super.onInit();
    getInitialData();
  }

  Future<void> getInitialData() async {
    userLoged.value = await PreferenceService.getSession();
    final resultRoutes = await supabase.select(ROUTES, filters: {"user_id": userLoged.value.id});
    routes.value = (resultRoutes as Iterable).map((r) => RouteMap.fromJson(r)).toList();
    isLoading.value = false;
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  
}
