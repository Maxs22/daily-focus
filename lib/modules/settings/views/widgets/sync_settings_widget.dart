import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/sync_service_simple.dart';

class SyncSettingsWidget extends StatelessWidget {
  const SyncSettingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final syncService = Get.find<SyncService>();
    
    return Card(
      color: Get.theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.cloud_sync,
                  color: Get.theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Sincronización',
                  style: Get.theme.textTheme.titleMedium?.copyWith(
                    color: Get.theme.colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: syncService.isAuthenticated 
                        ? Get.theme.colorScheme.primary.withValues(alpha: 0.1)
                        : Get.theme.colorScheme.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    syncService.isAuthenticated ? 'Conectado' : 'Sin conexión',
                    style: TextStyle(
                      color: syncService.isAuthenticated 
                          ? Get.theme.colorScheme.primary 
                          : Get.theme.colorScheme.error,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Estado de sincronización
            Column(
              children: [
                _buildStatusRow(
                  'Usuario',
                  syncService.getSyncStatus()['userId'] ?? 'No autenticado',
                  Icons.person,
                ),
                const SizedBox(height: 8),
                _buildStatusRow(
                  'Última sincronización',
                  syncService.getSyncStatus()['lastSync']?.toString() ?? 'Nunca',
                  Icons.schedule,
                ),
                const SizedBox(height: 8),
                _buildStatusRow(
                  'Estado',
                  syncService.isSyncing ? 'Sincronizando...' : 'Listo',
                  syncService.isSyncing ? Icons.sync : Icons.check_circle,
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Botones de acción
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: syncService.isSyncing 
                        ? null 
                        : () => syncService.forceSync(),
                    icon: Icon(
                      syncService.isSyncing 
                          ? Icons.sync 
                          : Icons.cloud_sync,
                      size: 18,
                    ),
                    label: Text(
                      syncService.isSyncing ? 'Sincronizando...' : 'Sincronizar',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: syncService.isSyncing 
                        ? null 
                        : () => _showSyncInfo(context),
                    icon: const Icon(Icons.info_outline, size: 18),
                    label: const Text('Info'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Get.theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: Get.theme.textTheme.bodyMedium?.copyWith(
            color: Get.theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Get.theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: Get.theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  void _showSyncInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Información de Sincronización'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'La sincronización te permite:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('• Mantener tus datos en la nube'),
            Text('• Acceder desde múltiples dispositivos'),
            Text('• Respaldo automático de sesiones'),
            Text('• Sincronización de configuraciones'),
            SizedBox(height: 12),
            Text(
              'Los datos se sincronizan automáticamente cuando:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('• Completas una sesión Pomodoro'),
            Text('• Cambias configuraciones'),
            Text('• Abres la aplicación'),
            SizedBox(height: 12),
            Text(
              'Nota: Se requiere conexión a internet para sincronizar.',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}
