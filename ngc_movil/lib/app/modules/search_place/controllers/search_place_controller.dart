import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:location/location.dart';
import 'package:ngc_movil/app/modules/route/controllers/route_controller.dart';

class SearchPlaceController extends GetxController {
  final mapController = MapController().obs;

  final location = Location();
  final userLocation = LatLng(0, 0).obs;
  final origin = LatLng(0,0).obs;
  final isLoading = true.obs;
  final place = LatLng(0, 0).obs;
  final search = TextEditingController();
  final searched = false.obs;
  final existsOrigin = false.obs;
  final address = ''.obs;
  var arguments = Get.arguments;
  final placeId = ''.obs;
  final routeFromTo = <LatLng>[].obs;
  final existsRoute = false.obs;
  final distance = num.parse('0').obs;
  final duration = num.parse('0').obs;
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
    placeId.value = arguments['placeId'];
    print("arguments[originLat]");
    print(arguments["originLat"]);
    if (arguments["originLat"] != null) {
      origin.value = LatLng(arguments["originLat"], arguments["originLng"]);
      existsOrigin.value = true;
    }
    await location.getLocation().then((location) {
      userLocation.value = LatLng(location.latitude, location.longitude);
    });
    isLoading.value = false;
  }

  Future<void> fetchCoordinatesPoint(String location) async {
    print(location);
    final url = Uri.parse("https://nominatim.openstreetmap.org/search?q=$location&format=json&limit=1");
    final response = await http.get(url, headers: {
      "User-Agent": "GPSColApi/1.0 jorgemayo.pe@gmail.com",
    });
    searched.value = false;
    print(response);
    print(response.statusCode);
    print(response.body);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      if (data.isNotEmpty) {
        print(data);
        final lat = double.parse(data[0]['lat']);
        final lon = double.parse(data[0]['lon']);
        place.value = LatLng(lat, lon);
        address.value = data[0]['display_name'];
        searched.value = true;
        mapController.value.move(
          place.value,
          15, // zoom deseado
        );
        if (existsOrigin.value) {
          await fetchRoute();
        }
      } else {
        Get.snackbar("Validación", "Localización no encontrada. Por favor busca otra.");
      }
    } else {
      Get.snackbar("Error", "Falló al encontrar la ubicación. Intentelo mas tarde.");
    }
  }

  Future<void> fetchRoute() async {
    existsRoute.value = false;
    final url = Uri.parse("http://router.project-osrm.org/route/v1/driving/"
      '${origin.value.longitude},${origin.value.latitude!};'
      '${place.value.longitude},${place.value.latitude}?overview=full&geometries=polyline');
    
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final geometry = data["routes"][0]["geometry"];
      final route = data["routes"][0];
      distance.value = route["distance"];
      duration.value = route["duration"];
      decodePolyline(geometry);
      // loading.value = false;
    } else {
      Get.snackbar("Error", "No se pudo obtener la ruta entre segmentos");
      // loading.value = false;
    }
  }

  void decodePolyline(String encodedPolyline) {
    PolylinePoints polylinePoints = PolylinePoints();
    List<PointLatLng> decodedPoints = polylinePoints.decodePolyline(encodedPolyline);
    routeFromTo.value = decodedPoints.map((p) => LatLng(p.latitude, p.longitude)).toList();
    existsRoute.value = true;
  }

  Future<String?> buscarDireccionPorCoordenadas(LatLng coords) async {
    final url = Uri.parse(
      "https://nominatim.openstreetmap.org/reverse?lat=${coords.latitude}&lon=${coords.longitude}&format=json"
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'GPSColApi/1.0 jorgemayo.pe@gmail.com',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Nominatim devuelve la dirección completa en 'display_name'
        return data['display_name'] as String?;
      }
    } catch (e) {
      // Manejar error
      Get.snackbar("Validación", "Localización no encontrada. Por favor busca otra.");
    }
    return null;
  }

  Future<void> savePlace() async {
    if (place.value.latitude == 0 || place.value.longitude == 0) return;
    // final url
    final routeCtrl = Get.find<RouteController>();
    routeCtrl.reciptPlace(placeId.value, place.value.latitude, place.value.longitude, address.value, distance.value, duration.value);
    Get.back();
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
