import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:ngc_movil/app/data/constants.dart';
import 'package:ngc_movil/app/routes/app_pages.dart';
import 'package:ngc_movil/app/theme/app_colors.dart';

import '../controllers/history_controller.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});
  @override
  Widget build(BuildContext context) {
    
    final container = Obx(() {
      return controller.isLoading.value ? 
        Center(
          child: Column(
            children: [
              CircularProgressIndicator(),
              Text("Cargando historial de rutas")
            ],
          ),
        )
      :
        SingleChildScrollView(
        child: controller.routes.isEmpty ? 
          Center(
            child: Column(
              children: [
                Icon(Icons.close, color: Colors.redAccent,),
                Text(
                  "No se tienen registrados rutas"
                )
              ],
            ),
          )
        : 
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ...controller.routes.map((rm) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildTripItem(
                    icon: Icons.navigation_outlined,
                    iconColor: AppColors.safe,
                    title: '${rm.originName} → ${rm.destinationName}',
                    subtitle: '${timeAgo(rm.startedAt!)} · ${rm.estimatedDistance} km',
                    status: (rm.status ?? 'completed') == 'in_progress' ? 'ACTIVO' : 'OK',
                    statusColor: (rm.status ?? 'completed') == 'in_progress' ? AppColors.safe : Colors.grey,
                  ),
                );
              })
            ],
          )
      );
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Get.offAllNamed(Routes.HOME);
          }, 
          icon: Icon(Icons.home)
        ),
        title: const Text('Historial de Viajes'),
      ),
      body: container,
    );
  }
}

// Item de la lista "Últimos viajes"
  Widget _buildTripItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String status,
    required Color statusColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title, // tu_controller_dashboard.viaje.titulo
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
 