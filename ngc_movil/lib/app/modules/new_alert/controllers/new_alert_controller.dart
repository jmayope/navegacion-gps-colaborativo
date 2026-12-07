import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:ngc_movil/app/data/constants.dart';
import 'package:ngc_movil/app/data/preference.service.dart';
import 'package:ngc_movil/app/data/supabase.service.dart';
import 'package:ngc_movil/app/modules/sos/controllers/sos_controller.dart';
import 'package:ngc_movil/app/routes/app_pages.dart';
import 'package:ngc_movil/models/index.dart';

class NewAlertController extends GetxController {
  //TODO: Implement NewAlertController

  final userLoged = User().obs;
  final isLoading = true.obs;
  final moods = <Mood>[].obs;
  final incidentTypes = <Mood>[].obs;
  final incidentTypeSelected = Mood().obs;
  final moodSelected = Mood().obs;
  final supabase = Get.put(SupabaseService());
  var arguments = Get.arguments;
  final comeToMap = false.obs;
  final description = TextEditingController();
  final routeMapActive = RouteMap().obs;

  final location = Location();
  final userLocation = LatLng(0, 0).obs;
  final inserting = false.obs;

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
    initializeLocation();
  }

  Future<void> initializeLocation() async {
    if (!await checkRequestPermissions()) return;
    getInitialData();
  }

  Future<bool> checkRequestPermissions() async {
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return false;
      }
    }

    PermissionStatus permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return false;
    }
    return true;
  }


  Future<void> getInitialData() async {
    userLoged.value = await PreferenceService.getSession();
    await location.getLocation().then((location) {
      userLocation.value = LatLng(location.latitude, location.longitude);
    });

    if (arguments != null) {
      comeToMap.value = arguments["comeToMap"];
      routeMapActive.value = arguments["routeMapActive"];
    } else {
      final resultRouteActives = await supabase.select(ROUTES, filters: {"user_id": userLoged.value.id, "status": ROUTE_STATUS_IN_PROGRESS});
      if ((resultRouteActives as Iterable).isEmpty) {
        Get.snackbar("Error", "No existe ruta activa");
        return;
      }
      routeMapActive.value = (resultRouteActives as Iterable).map((r) => RouteMap.fromJson(r)).toList().first;
    }

    
    moods.value = MOODS.keys.map((k) => Mood(name: k, icon: MOODS[k]!)).toList();
    moodSelected.value = moods.first;
    incidentTypes.value = INCIDENT_TYPES.keys.map((k) => Mood(name: k, icon: INCIDENT_TYPES[k]!)).toList();
    incidentTypeSelected.value = incidentTypes.first;
    isLoading.value = false;
  }

  void goToHome() {
    if (comeToMap.value) {
      Get.back();
    } else {
      Get.offAllNamed(Routes.HOME);
    }
  }

  Future<void> saveIncident() async {
    if (moodSelected.value.name == null || incidentTypeSelected.value.name == null) {
      Get.snackbar("Validación", "Necesitas seleccionar el incidente y el estado de animo");
      return;
    }
    if (inserting.value) return;

    inserting.value = true;

    final newIncident = {
      "route_id": routeMapActive.value.id,
      "user_id": userLoged.value.id,
      "incident_type": incidentTypeSelected.value.name,
      "severity": moodSelected.value.name,
      "description": description.value.text.isEmpty ? "" : description.value.text.trim(),
      "location_lat": userLocation.value.latitude,
      "location_lng": userLocation.value.longitude,
      "location_address": "",
      "is_panic": false,
      "is_resolved": false,
    };

    final resultNewIncident = await supabase.insert(INCIDENTS, newIncident);
    if ((resultNewIncident as Iterable).isEmpty) {
      Get.snackbar("Error", "Hubo un error al insertar el SOS. Intentelo mas tarde");
      return;
    }

    Get.snackbar("Aviso", "Se registro correctamente el SOS");
    inserting.value = false;
    Get.offAllNamed(Routes.HOME);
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
