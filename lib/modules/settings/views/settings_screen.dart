import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/ads_service.dart';
import '../../../core/services/update_service.dart';
import 'widgets/duration_settings_widget.dart';
import 'widgets/theme_settings_widget.dart';
import 'widgets/other_settings_widget.dart';
import 'widgets/update_progress_widget.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Intentar obtener servicios, pueden no estar disponibles
    AdsService? adsService;
    UpdateService? updateService;
    
    try {
      adsService = Get.find<AdsService>();
    } catch (e) {
      // AdsService no está disponible
    }
    
    try {
      updateService = Get.find<UpdateService>();
    } catch (e) {
      // UpdateService no está disponible
    }

    return Scaffold(
      backgroundColor: Get.theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Get.theme.appBarTheme.backgroundColor,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Contenido principal
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Configuración de duraciones
                    const DurationSettingsWidget(),
                    
                    const SizedBox(height: 16),
                    
                    // Configuración de tema
                    const ThemeSettingsWidget(),
                    
                    const SizedBox(height: 16),
                    
                    // Otros ajustes
                    const OtherSettingsWidget(),
                    
                    const SizedBox(height: 20),
                    
                    // Sistema de actualizaciones
                    if (updateService != null) _buildUpdateSection(updateService),
                    
                    const SizedBox(height: 20),
                    
                    // Información de la app
                    _buildAppInfo(),
                    
                    const SizedBox(height: 20),
                    
                    // Sección de donación al desarrollador
                    _buildDonationSection(),
                    
                    const SizedBox(height: 20),
                    
                    // Widget de progreso de actualización
                    if (updateService != null) const UpdateProgressWidget(),
                    
                    if (adsService != null) _buildPrivacyOptions(adsService),
                    
                    const SizedBox(height: 90), // Espacio para la barra de navegación
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyOptions(AdsService service) {
    return Obx(() => service.privacyOptionsRequired.value
        ? Card(
            child: ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Opciones de privacidad de anuncios'),
              subtitle: const Text('Revisar tus preferencias de privacidad'),
              enabled: !service.privacyBusy.value,
              onTap: () => service.showPrivacyOptions(),
            ),
          )
        : const SizedBox.shrink());
  }

  Widget _buildUpdateSection(UpdateService updateService) {
    return Card(
      color: Get.theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.system_update,
                  color: Get.theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'ACTUALIZACIONES',
                  style: Get.theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Get.theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Obx(() => ElevatedButton.icon(
              onPressed: updateService.isChecking 
                  ? null 
                  : () => updateService.checkForUpdates(),
              icon: Icon(
                updateService.isChecking 
                    ? Icons.hourglass_empty 
                    : Icons.search,
              ),
              label: Text(
                updateService.isChecking 
                    ? 'Verificando...' 
                    : 'Verificar Actualizaciones',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Get.theme.colorScheme.primary,
                foregroundColor: Get.theme.colorScheme.onPrimary,
                minimumSize: const Size(double.infinity, 48),
              ),
            )),
            
            const SizedBox(height: 12),
            
            Text(
              'Mantén tu app actualizada para obtener las últimas mejoras y correcciones.',
              style: Get.theme.textTheme.bodySmall?.copyWith(
                color: Get.theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfo() {
    return Card(
      color: Get.theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información de la App',
              style: Get.theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Get.theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            
            _buildInfoRow('Versión', '1.0.0'),
            _buildInfoRow('Desarrollador', 'MaxsDev'),
            _buildInfoRow('Técnica', 'Pomodoro'),
            
            const SizedBox(height: 16),
            
            Center(
              child: Text(
                '¡Gracias por usar Daily Focus! 🍅',
                style: Get.textTheme.bodyMedium?.copyWith(
                  color: Get.theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Get.theme.textTheme.bodyMedium?.copyWith(
              color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          Text(
            value,
            style: Get.theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: Get.theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationSection() {
    return Card(
      color: Get.theme.cardColor,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Get.theme.colorScheme.primaryContainer.withOpacity(0.3),
              Get.theme.colorScheme.secondaryContainer.withOpacity(0.3),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.favorite,
                    color: Get.theme.colorScheme.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'APOYA AL DESARROLLADOR',
                    style: Get.theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Get.theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              Text(
                '¿Te gusta Daily Focus? Si esta app te ha ayudado a ser más productivo, considera apoyar su desarrollo.',
                style: Get.theme.textTheme.bodyMedium?.copyWith(
                  color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  height: 1.5,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Botón de donación con diseño atractivo
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _openDonationLink(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Get.theme.colorScheme.primary,
                    foregroundColor: Get.theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'Enviame un Plin 💜',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              Center(
                child: Text(
                  'Tu apoyo ayuda a mantener la app gratuita y sin anuncios intrusivos',
                  textAlign: TextAlign.center,
                  style: Get.theme.textTheme.bodySmall?.copyWith(
                    color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openDonationLink() async {
    final url = Uri.parse('https://plinfy.app/MaxsDev');
    
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(
          url,
          mode: LaunchMode.externalApplication,
        );
      } else {
        Get.snackbar(
          'Error',
          'No se pudo abrir el enlace de donación',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Get.theme.colorScheme.onError,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'No se pudo abrir el enlace: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
        duration: const Duration(seconds: 3),
      );
    }
  }
}
