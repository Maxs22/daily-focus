import 'package:daily_focus/core/services/update_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Widget para mostrar el progreso de actualización
class UpdateProgressWidget extends StatelessWidget {
  const UpdateProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      final UpdateService updateService = Get.find<UpdateService>();

      return Obx(() {
        if (!updateService.isDownloading && !updateService.isChecking) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Get.theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Get.theme.colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    updateService.isChecking 
                        ? Icons.search 
                        : Icons.download,
                    color: Get.theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      updateService.downloadStatus.isNotEmpty 
                          ? updateService.downloadStatus
                          : (updateService.isChecking 
                              ? 'Verificando actualizaciones...' 
                              : 'Descargando actualización...'),
                      style: Get.theme.textTheme.bodyMedium?.copyWith(
                        color: Get.theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              
              if (updateService.isDownloading) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: updateService.downloadProgress,
                  backgroundColor: Get.theme.colorScheme.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Get.theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(updateService.downloadProgress * 100).toInt()}%',
                  style: Get.theme.textTheme.bodySmall?.copyWith(
                    color: Get.theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        );
      });
    } catch (e) {
      // UpdateService no está disponible
      return const SizedBox.shrink();
    }
  }
}
