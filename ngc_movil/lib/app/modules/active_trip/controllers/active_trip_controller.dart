import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:ngc_movil/app/data/constants.dart';
import 'package:ngc_movil/app/data/preference.service.dart';
import 'package:ngc_movil/app/data/supabase.service.dart';
import 'package:ngc_movil/app/routes/app_pages.dart';
import 'package:ngc_movil/models/companion_request.dart';
import 'package:ngc_movil/models/route_map.dart';
import 'package:http/http.dart' as http;
import 'package:ngc_movil/models/user.dart';
import 'package:ngc_movil/models/user_contact.dart';
import 'package:quiver/core.dart';

class Companion {
  final String name;
  final String phone;
  const Companion(this.name, this.phone);
 
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class ActiveTripController extends GetxController {
  //TODO: Implement ActiveTripController

  final companionRequests = <CompanionRequest>[].obs;
  final companions = <Companion>[].obs;
  final userContacts = <UserContact>[].obs;
  final mapController = MapController().obs;
  final userLocation = LatLng(0, 0).obs;
  final origin = LatLng(0,0).obs;
  final destiny = LatLng(0,0).obs;

  final location = Location();

  var arguments = Get.arguments;
  final routeMapActive = RouteMap().obs;
  final routeFromTo = <LatLng>[].obs;
  final isLoading = true.obs;
  final userLoged = User().obs;
  final finalizing = false.obs;
  final supabase = Get.put(SupabaseService());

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
    final resultCompanionRequests = await supabase.select(COMPANION_REQUESTS, filters: {"user_id": userLoged.value.id});
    companionRequests.value = (resultCompanionRequests as Iterable).map((c) => CompanionRequest.fromJson(c)).toList();

    final resultUserContacts = await supabase.select(USER_CONTACTS, filters: {"user_id": userLoged.value.id});
    userContacts.value = (resultUserContacts as Iterable).map((u) => UserContact.fromJson(u)).toList();
    
    print(userContacts.length);
    if (companionRequests.isNotEmpty) {
      final resultApplicants = await supabase.select(USERS, filters: {"id": companionRequests.map((c) => c.applicantId).toSet().toList()});
      List<User> applicants = (resultApplicants as Iterable).map((a) => User.fromJson(a)).toList();
      companionRequests.forEach((c) {
        int index = companionRequests.indexOf(c);
        User userFound = applicants.singleWhere((a) => a.id == c.applicantId, orElse: () => User());
        if (userFound.id != null) {
          companionRequests[index] = c.copyWith(applicant: Optional.of(userFound));
        }
      });
    }
    companions.value = [...userContacts.map((u) => Companion(u.fullName!, u.phone!)).toList(), ...companionRequests.map((c) => Companion(c.applicant!.fullName!, c.applicant!.phone!)).toList()];
    
    routeMapActive.value = arguments["routeMapActive"];
    origin.value = LatLng(routeMapActive.value.originLat!, routeMapActive.value.originLng!);
    destiny.value = LatLng(routeMapActive.value.destinationLat!, routeMapActive.value.destinationLng!);
    await location.getLocation().then((location) {
      userLocation.value = LatLng(location.latitude, location.longitude);
    });
    fetchRoute();
    
  }

  Future<void> fetchRoute() async {
    final url = Uri.parse("http://router.project-osrm.org/route/v1/driving/"
      '${origin.value.longitude},${origin.value.latitude!};'
      '${destiny.value.longitude},${destiny.value.latitude}?overview=full&geometries=polyline');
    
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final geometry = data["routes"][0]["geometry"];
      decodePolyline(geometry);
      // loading.value = false;
    } else {
      Get.snackbar("Error", "No se pudo obtener la ruta entre segmentos");
      // loading.value = false;
    }
  }

  Future<void> finishRoute() async {
    if (finalizing.value) return;
    finalizing.value = true;
    final updateRoute = {
      "status": ROUTE_STATUS_COMPLETED,
      "completed_at": DateTime.now().toIso8601String(),
    };
    
    final resultUpdateRoute = await supabase.update(ROUTES, routeMapActive.value.id, updateRoute);
    if ((resultUpdateRoute as Iterable).isEmpty) {
      Get.snackbar("Error", "Error al finalizar el viaje");
      return;
    }

    Get.snackbar("Aviso", "Finalizaste el viaje", snackPosition: SnackPosition.BOTTOM);
    finalizing.value = false;
    Get.offAllNamed(Routes.HOME);
  }

  void decodePolyline(String encodedPolyline) {
    PolylinePoints polylinePoints = PolylinePoints();
    List<PointLatLng> decodedPoints = polylinePoints.decodePolyline(encodedPolyline);
    routeFromTo.value = decodedPoints.map((p) => LatLng(p.latitude, p.longitude)).toList();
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

  // void _openCompanionsSheet() {
  //   showModalBottomSheet(
  //     context: Get.context!,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (_) => _CompanionsSheet(
  //       companions: controller.companions,
  //       onChanged: () => {},
  //     ),
  //   );
  // }
}
