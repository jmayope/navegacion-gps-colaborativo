import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:ngc_movil/app/data/constants.dart';
import 'package:ngc_movil/app/routes/app_pages.dart';
import 'package:ngc_movil/app/theme/app_colors.dart';
import 'package:ngc_movil/app/theme/app_input_field.dart';

import '../controllers/sos_controller.dart';

class SosView extends GetView<SosController> {
  const SosView({super.key});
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
                  color: Colors.red.shade50,
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: Colors.red),
                        SizedBox(width: 5,),
                        Text("Solicita ayuda en caso de emergencia", style: TextStyle(color: Colors.red),)
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 15,),
                Row(
                  children: [
                    Icon(Icons.edit_document),
                    SizedBox(width: 10,),
                    Text("Descripción Breve", style: TextStyle(fontWeight: FontWeight.bold),)
                  ],
                ),
                AppInput(
                  controller: controller.description,
                  hint: 'Ej. Me siento en peligro...',
                  icon: Icons.edit,
                  keyboardType: TextInputType.text,
                ),
                SizedBox(height: 15,),
                Row(
                  children: [
                    Icon(Icons.sentiment_satisfied),
                    SizedBox(width: 10,),
                    Text("¿Como te sientes?", style: TextStyle(fontWeight: FontWeight.bold),)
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
                          backgroundColor: Colors.red,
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
                              Text("Guardar SOS", style: TextStyle(color: Colors.white),)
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
        backgroundColor: Colors.red,
        leading: IconButton(
          onPressed: () {
            controller.goToHome();
          }, 
          icon: Icon(Icons.arrow_back, color: Colors.white)
        ),
        title: Row(
          children: [
            Icon(Icons.notification_important_outlined, color: Colors.white,),
            SizedBox(width: 5,),
            Text("Registro de SOS", style: TextStyle(color: Colors.white),)
          ],
        ),
      ),
      body: container,
    );
  }
}
