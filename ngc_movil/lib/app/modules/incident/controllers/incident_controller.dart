import 'package:get/get.dart';
import 'package:ngc_movil/app/data/constants.dart';
import 'package:ngc_movil/app/data/preference.service.dart';
import 'package:ngc_movil/app/data/supabase.service.dart';
import 'package:ngc_movil/models/incident.dart';
import 'package:ngc_movil/models/route_map.dart';
import 'package:ngc_movil/models/user.dart';

class IncidentController extends GetxController {
  //TODO: Implement IncidentController

  final isLoading = true.obs;
  final userLoged = User().obs;
  final routes = <RouteMap>[].obs;
  final routeSelected = RouteMap().obs;
  final incidents = <Incident>[].obs;
  final incidentFiltereds = <Incident>[].obs;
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
    if (routes.isNotEmpty) {
      routeSelected.value = routes.first;
      
    }
    final resultIncidents = await supabase.select(INCIDENTS, filters: {"user_id": userLoged.value.id});
    incidents.value = (resultIncidents as Iterable).map((i) => Incident.fromJson(i)).toList();
    await filterIncidents();
    isLoading.value = false;
  }

  Future<void> filterIncidents() async {
    if (routeSelected.value.id != null) {
      incidentFiltereds.value = incidents.where((i) => i.routeId == routeSelected.value.id).toList();
      print(incidentFiltereds.length);
      isLoading.value = false;
    }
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
