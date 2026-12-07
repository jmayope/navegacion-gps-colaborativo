import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:ngc_movil/app/data/constants.dart';
import 'package:ngc_movil/app/theme/app_colors.dart';
import 'package:ngc_movil/app/theme/app_input_field.dart';

import '../controllers/new_alert_controller.dart';

class NewAlertView extends GetView<NewAlertController> {
  const NewAlertView({super.key});
  @override
  Widget build(BuildContext context) {
    final container = Obx(() {
      return controller.isLoading.value ? 
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              Text("Cargando formulario de registro de Alerta")
            ],
          ),
        )
      :
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  color: Colors.blue.shade100,
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: AppColors.navy),
                        SizedBox(width: 5,),
                        Text("Reporta un incidente en tu ruta o zona", style: TextStyle(color: AppColors.navy),)
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 10,),
                Row(
                  children: [
                    Icon(Icons.car_repair_outlined, color: AppColors.navy,),
                    SizedBox(width: 10,),
                    Text("Tipo de Incidente", style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.bold),)
                  ],
                ),
                
                SizedBox(
                  width: double.infinity,
                  height: 90,
                  child: ListView(
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    children: [
                      ...controller.incidentTypes.map((m) {
                        return InkWell(
                          onTap: () {
                            controller.incidentTypeSelected.value = m;
                          },
                          child: Container(
                            width: 80,
                            height: 80,
                            margin: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: controller.incidentTypeSelected.value.name != null && controller.incidentTypeSelected.value.name ! == m.name ? AppColors.navy : Colors.white,
                              border: BoxBorder.all(color: controller.incidentTypeSelected.value.name! == m.name ? AppColors.navy : Colors.grey),
                              borderRadius: BorderRadius.circular(10)
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(m.icon, color: controller.incidentTypeSelected.value.name! == m.name ? Colors.white : Colors.grey),
                                Text(m.name!, textAlign: TextAlign.center, style: TextStyle(color: controller.incidentTypeSelected.value.name! == m.name ? Colors.white : Colors.grey, fontSize: 13),)
                              ],
                            ),
                          ),
                        );
                      })
                    ],
                  ),
                ),
                SizedBox(height: 15,),
                Row(
                  children: [
                    Icon(Icons.edit_document, color: AppColors.navy,),
                    SizedBox(width: 10,),
                    Text("Descripción Breve", style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.bold),)
                  ],
                ),
                AppInput(
                  controller: controller.description,
                  hint: 'Ej. Auto volcado en la curva',
                  icon: Icons.edit,
                  keyboardType: TextInputType.text,
                ),
                SizedBox(height: 15,),
                Row(
                  children: [
                    Icon(Icons.sentiment_satisfied, color: AppColors.navy,),
                    SizedBox(width: 10,),
                    Text("¿Como te sientes?", style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.bold),)
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  height: 120,
                  child: ListView(
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    children: [
                      ...controller.moods.map((m) {
                        return InkWell(
                          onTap: () {
                            controller.moodSelected.value = m;
                          },
                          child: Container(
                            width: 100,
                            height: 160,
                            margin: EdgeInsets.all(5),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    border: BoxBorder.all(
                                      color: controller.moodSelected.value.name! == m.name ? Colors.blueAccent : Colors.white,
                                      width: 3
                                    ),
                                    borderRadius: BorderRadius.circular(40)
                                  ),
                                  child: Icon(m.icon, color: MOODS_COLORS[m.name!], size: 70,),
                                ),
                                // CircleAvatar(
                                //   // backgroundColor: controller.moodSelected.value.name! == m.name ? AppColors.navy : Colors.white,
                                //   child: Icon(m.icon, color: MOODS_COLORS[m.name!], size: 40,),
                                // ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: controller.moodSelected.value.name! == m.name ? Colors.blueAccent : Colors.white,
                                    borderRadius: BorderRadius.circular(10)
                                  ),
                                  child: Text(m.name!, style: TextStyle(color: controller.moodSelected.value.name! == m.name ? Colors.white : Colors.black, fontSize: 12),),
                                )
                              ],
                            ),
                          ),
                        );
                      })
                    ]
                  )
                ),
                SizedBox(
                  height: 25,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.navy,
                        ),
                        onPressed: controller.inserting.value ? null : () {
                          controller.saveIncident();
                        }, 
                        child: controller.inserting.value ? CircularProgressIndicator() : Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save_outlined, color: Colors.white,),
                              SizedBox(width: 5,),
                              Text("Guardar Alerta", style: TextStyle(color: Colors.white),)
                            ],
                          ),
                        )
                      )
                    )
                  ],
                )

              ],
            ),
          ),
        );
    });
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        leading: IconButton(
          onPressed: () {
            Get.back();
          }, 
          icon: Icon(Icons.arrow_back, color: Colors.white)
        ),
        title: Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.white,),
            SizedBox(width: 5,),
            Text("Registro de Alerta", style: TextStyle(color: Colors.white),)
          ],
        ),
      ),
      body: container,
    );
  }
}
