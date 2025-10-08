import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../bootstrap/app_bootstrap.dart';
import '../services/storage_service.dart';

/// Pantalla de carga que muestra el progreso de inicialización
/// Sigue el principio de Responsabilidad Única (SOLID)
class BootstrapLoadingScreen extends StatelessWidget {
  const BootstrapLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLogo(context),
                const SizedBox(height: 48),
                _buildProgressIndicator(context),
                const SizedBox(height: 32),
                _buildStatusText(context),
                const SizedBox(height: 16),
                _buildProgressBar(context),
                const SizedBox(height: 32),
                _buildDebugInfo(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Icon(
        Icons.timer,
        size: 60,
        color: Colors.white,
      ),
    );
  }

  Widget _buildProgressIndicator(BuildContext context) {
    return Obx(() {
      final bootstrap = Get.find<AppBootstrap>();
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 200,
        height: 200,
        child: CircularProgressIndicator(
          value: bootstrap.progress,
          strokeWidth: 8,
          backgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    });
  }

  Widget _buildStatusText(BuildContext context) {
    return Obx(() {
      final bootstrap = Get.find<AppBootstrap>();
      return Column(
        children: [
          Text(
            'Daily Focus',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            bootstrap.statusMessage,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    });
  }

  Widget _buildProgressBar(BuildContext context) {
    return Obx(() {
      final bootstrap = Get.find<AppBootstrap>();
      return Column(
        children: [
          Container(
            width: 300,
            height: 6,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: bootstrap.progress,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(bootstrap.progress * 100).round()}%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildDebugInfo(BuildContext context) {
    return Obx(() {
      final bootstrap = Get.find<AppBootstrap>();
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          children: [
            Text(
              'Estado: ${bootstrap.state.name}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Servicios críticos: ${bootstrap.isServiceAvailable<StorageService>() ? "✅" : "❌"}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    });
  }
}
