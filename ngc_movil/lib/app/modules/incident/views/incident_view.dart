import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:ngc_movil/app/data/constants.dart';
import 'package:ngc_movil/app/routes/app_pages.dart';
import 'package:ngc_movil/app/theme/app_colors.dart';
import 'package:ngc_movil/app/theme/app_dropdown_field.dart';
import 'package:ngc_movil/models/index.dart';

import '../controllers/incident_controller.dart';

class IncidentView extends GetView<IncidentController> {
  const IncidentView({super.key});
  @override
  Widget build(BuildContext context) {

    final container = Obx(() {
      return controller.isLoading.value ? 
        Center(
          child: Column(
            children: [
              CircularProgressIndicator(),
              Text("Cargando información de Incidentes")
            ],
          ),
        )
      :
        controller.routes.isEmpty ?
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.close, color: Colors.redAccent,),
                Text("No tienes registrado ninguna ruta")
              ],
            ),
          )
        :
          Stack(
            children: [
              Padding(
                padding: EdgeInsetsGeometry.only(top: 100, left: 25, right: 25, bottom: 30),
                child: controller.routeSelected.value.id != null && controller.incidentFiltereds.isEmpty ?
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.close, color: Colors.redAccent,),
                        Text("No tienes incidentes en esta ruta")
                      ],
                    ),
                  )
                :
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        ...controller.incidentFiltereds.map((i) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: SosIncidentCard(dateTime: timeAgo(i.createdAt!),description: i.description!, kilometer: '15 Km', mood: i.severity!, title: i.incidentType!, isPanic: i.isPanic!, onTap: () {},),
                          );
                        })
                      ],
                    ),
                  ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Align(
                  child: Column(
                    children: [
                      AppDropdown<RouteMap>(
                        hint: 'Relación',
                        icon: Icons.badge_outlined,
                        value: controller.routeSelected.value,
                        items: controller.routes.map((c) {
                          return DropdownMenuItem(
                            value: c,
                            child: Text(c.originName!),
                          );
                        }).toList(),
                        onChanged: (value) {
                          controller.routeSelected.value = value!;
                          controller.filterIncidents();
                        },
                      ),
                      controller.incidentFiltereds.isNotEmpty ? 
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              "${controller.incidentFiltereds.length} registros encontrados"
                            )
                          ],
                        )
                      :
                        Container()
                    ],
                  ),
                ),
              ) 
            ],
          )
        
        
      ;
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Get.offAllNamed(Routes.HOME);
          }, 
          icon: Icon(Icons.home, color: Colors.white,)
        ),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.white,),
            SizedBox(width: 5,),
            Text("Alertas e Incidentes", style: TextStyle(color: Colors.white),)
          ],
        ),
        backgroundColor: AppColors.navy,
      ),
      body: container,
    );
  }
}

class SosIncidentCard extends StatelessWidget {
  const SosIncidentCard({
    super.key,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.kilometer,
    required this.mood,
    required this.isPanic,
    required this.onTap,
  });

  final String title;
  final String description;
  final String dateTime;
  final String kilometer;
  final String mood;
  final bool isPanic;
  final VoidCallback? onTap;

  static const Color _sosRed = Color(0xFFE5232B);
  static const Color _softRed = Color(0xFFFFE9E9);
  static const Color _textColor = Color(0xFF182033);
  static const Color _mutedText = Color(0xFF687185);
  static const Color _softBlue = Color(0xFFE8F1FF);
  static const Color _blue = Color(0xFF1765C5);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: const Color(0x140F172A),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 95,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE9EDF3)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              // Panel lateral SOS
              Container(
                width: 94,
                color: isPanic ? Colors.red.shade50 : Colors.blue.shade100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isPanic ? Colors.red.shade100 : Colors.blue.shade50,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_active_rounded,
                          color: isPanic ? _sosRed : Colors.blue,
                          size: 34,
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isPanic ? _sosRed : Colors.blue,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isPanic ? 'SOS' : "Alerta" ,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Información del incidente
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _textColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.access_time_rounded,
                            color: _mutedText,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              dateTime,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _mutedText,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _mutedText,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(MOODS[mood], color: MOODS_COLORS[mood],),
                          const SizedBox(width: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: MOODS_COLORS[mood]!),
                            ),
                            child: Text(
                              mood,
                              style: TextStyle(
                                color: MOODS_COLORS[mood],
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _softBlue,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  color: _blue,
                                  size: 15,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  kilometer,
                                  style: const TextStyle(
                                    color: _blue,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const Padding(
                padding: EdgeInsets.only(left: 2, right: 9),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: _blue,
                  size: 25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
