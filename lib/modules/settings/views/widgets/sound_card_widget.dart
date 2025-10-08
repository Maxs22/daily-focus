import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/sound_service.dart';

class SoundCardWidget extends StatelessWidget {
  final String title;
  final String currentSound;
  final Function(String) onChanged;
  final IconData icon;

  const SoundCardWidget({
    super.key,
    required this.title,
    required this.currentSound,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Get.theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Get.theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Get.theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: Get.theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Get.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _getSoundDisplayName(currentSound),
                      style: Get.textTheme.bodySmall?.copyWith(
                        color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              // Botón de probar sonido
              IconButton(
                onPressed: () => _playTestSound(),
                icon: Icon(
                  Iconsax.volume_high_copy,
                  color: Get.theme.colorScheme.primary,
                ),
                tooltip: 'Probar sonido',
                style: IconButton.styleFrom(
                  backgroundColor: Get.theme.colorScheme.primary.withValues(alpha: 0.1),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Grid de sonidos
          _buildSoundGrid(),
        ],
      ),
    );
  }

  Widget _buildSoundGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: AppConstants.soundThemes.length,
      itemBuilder: (context, index) {
        final sound = AppConstants.soundThemes[index];
        final isSelected = currentSound == sound;
        
        return GestureDetector(
          onTap: () => onChanged(sound),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected 
                  ? Get.theme.colorScheme.primary 
                  : Get.theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected 
                    ? Get.theme.colorScheme.primary 
                    : Get.theme.colorScheme.outline.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getSoundIcon(sound),
                  color: isSelected 
                      ? Get.theme.colorScheme.onPrimary
                      : Get.theme.colorScheme.onSurface,
                  size: 20,
                ),
                const SizedBox(height: 4),
                Text(
                  _getSoundDisplayName(sound),
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: isSelected 
                        ? Get.theme.colorScheme.onPrimary
                        : Get.theme.colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getSoundDisplayName(String sound) {
    switch (sound) {
      case 'classic':
        return 'Clásico';
      case 'nature':
        return 'Naturaleza';
      case 'digital':
        return 'Digital';
      case 'minimal':
        return 'Minimalista';
      default:
        return 'Clásico';
    }
  }

  IconData _getSoundIcon(String sound) {
    switch (sound) {
      case 'classic':
        return Icons.music_note;
      case 'nature':
        return Icons.nature;
      case 'digital':
        return Icons.volume_up;
      case 'minimal':
        return Icons.volume_down;
      default:
        return Icons.music_note;
    }
  }

  /// Probar sonido y vibración
  void _playTestSound() {
    try {
      final soundService = Get.find<SoundService>();
      soundService.playTestSound();
      
      Get.snackbar(
        'Sonido de Prueba',
        'Reproduciendo sonido y vibración...',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        icon: Icon(
          Iconsax.volume_high_copy,
          color: Get.theme.colorScheme.primary,
        ),
      );
    } catch (e) {
      Get.log('Error al probar sonido: $e');
      Get.snackbar(
        'Error',
        'No se pudo reproducir el sonido de prueba',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }
}
