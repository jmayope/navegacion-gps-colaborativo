
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_dragmarker/flutter_map_dragmarker.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:ngc_movil/app/routes/app_pages.dart';
import 'package:ngc_movil/app/theme/app_colors.dart';

import '../controllers/search_place_controller.dart';

class SearchPlaceView extends GetView<SearchPlaceController> {
  const SearchPlaceView({super.key});

  @override
  Widget build(BuildContext context) {
    final container = Obx(() {
      return controller.isLoading.value ? 
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              Text(
                "Cargando información para el mapa"
              )
            ],
          ),
        )
      :
        Stack(
          children: [
            FlutterMap(
              mapController: controller.mapController.value,

              options: MapOptions(
                initialCenter: !controller.searched.value ? controller.userLocation.value : controller.place.value,
                initialZoom: 13,
                minZoom: 3,
                maxZoom: 19,
              ),

              children: [
                // MAPA BASE
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                  userAgentPackageName:
                      'com.ngcapp.utpdevs.ngc_movil',

                  // Identificación explícita de la aplicación.
                  tileProvider: NetworkTileProvider(
                    headers: {
                      'User-Agent':
                          'NGC-Movil/1.0 (com.ngcapp.utpdevs.ngc_movil)',
                    },
                  ),

                  maxNativeZoom: 19,
                ),

                // UBICACIÓN ACTUAL
                CurrentLocationLayer(
                  style: LocationMarkerStyle(
                    marker: DefaultLocationMarker(
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.white,
                      ),
                    ),
                    markerSize: const Size(35, 35),
                    markerDirection: MarkerDirection.heading,
                  ),
                ),
                controller.searched.value ? 
                  // MarkerLayer(
                  //   markers: [
                  //     Marker(
                  //       point: LatLng(controller.place.value.latitude, controller.place.value.longitude), 
                  //       width: 35,
                  //       height: 35,
                  //       child: Icon(
                  //         Icons.location_pin,
                  //         size: 40,
                  //         color: Colors.blueAccent,
                  //       )
                  //     )
                  //   ]
                  // )
                  DragMarkers(
                    markers: [
                      DragMarker(
                        point: controller.place.value,
                        size: const Size(35, 35),
                        builder: (_, __, ___) => Icon(
                          Icons.location_pin,
                          size: 40,
                          color: Colors.blueAccent,
                        ),
                        // Si deseas activar el arrastre solo con pulsación larga, agrega:
                        // useLongPress: true,
                        
                        onDragEnd: (details, newLatLng) async {
                          print(details.toString());
                          print(details);
                          // Actualiza tu place.value al arrastrar
                          controller.place.value = newLatLng;
                          final newDirection = await controller.buscarDireccionPorCoordenadas(newLatLng);
                          controller.address.value = newDirection ?? "Dirección no encontrada";
                          if (controller.existsRoute.value) {
                            await controller.fetchRoute();
                          }
                        },
                      ),
                    ],
                  )
                :
                  Container()
                ,
                controller.existsOrigin.value ?
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(controller.origin.value.latitude, controller.origin.value.longitude), 
                        width: 35,
                        height: 35,
                        child: Icon(
                          Icons.location_pin,
                          size: 40,
                          color: Colors.green,
                        )
                      )
                    ]
                  )
                :
                  Container()
                ,
                controller.existsRoute.value ?
                  PolylineLayer(
                    polylines: [Polyline(points: controller.routeFromTo, strokeWidth: 5, color: Colors.blue)]
                  )
                :
                  Container()
                ,
                // ATRIBUCIÓN OSM
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution(
                      '© OpenStreetMap contributors',
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller.search,
                        readOnly: controller.searched.value,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText: "Ingresa ubicación a buscar",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 20),
                          suffixIcon: IconButton(
                            onPressed: () {
                              controller.address.value = '';
                              if (controller.searched.value) {
                                controller.searched.value = false;
                                controller.search.value = TextEditingValue.empty;
                              } else {
                                if (controller.search.text.isEmpty) return;
                                controller.fetchCoordinatesPoint(controller.search.text.trim());
                              }
                            }, 
                            icon: Icon(
                              controller.searched.value ? Icons.close : Icons.search,
                              color: controller.searched.value ? Colors.redAccent : AppColors.navy,
                            )
                          )
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ),
            controller.searched.value ?
              Padding(
                padding: const EdgeInsets.all(35.0),
                child: Align(
                  alignment: AlignmentGeometry.bottomCenter,
                  child: SizedBox(
                    height: 90,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        controller.address.isNotEmpty ? 
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(Icons.home_outlined, color: Colors.black,),
                              SizedBox(width: 5,),
                              Expanded(
                                child: Text(
                                  controller.address.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          )
                        :
                          Container()
                        ,
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.navy
                                ),
                                onPressed: () {
                                  controller.savePlace();
                                }, 
                                child: Text(
                                  "Seleccionar ubicación",
                                  style: TextStyle(
                                    color: Colors.white
                                  ),
                                )
                              )
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
            :
              Container()
          ],
        );
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Busque el lugar'),
        centerTitle: true,
      ),

      body: container,
    );
  }
}
