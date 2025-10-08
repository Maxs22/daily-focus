import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/theme_controller.dart';

class ThemeSettingsWidget extends StatefulWidget {
  const ThemeSettingsWidget({super.key});

  @override
  State<ThemeSettingsWidget> createState() => _ThemeSettingsWidgetState();
}

class _ThemeSettingsWidgetState extends State<ThemeSettingsWidget> {
  bool _isChangingTheme = false;
  bool _isChangingColor = false;

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TEMAS DE COLOR',
              style: Get.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            // Grid de colores - Envuelto en Obx para reactividad
            Obx(() {
              // Acceder a la variable observable aquí, fuera del itemBuilder
              final selectedColor = themeController.themeColorHex;
              
              return GridView.builder(
                shrinkWrap: true,
                physics: _isChangingColor ? const NeverScrollableScrollPhysics() : const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: AppConstants.themeColors.length,
                itemBuilder: (context, index) {
                  final color = AppConstants.themeColors[index];
                  final isSelected = selectedColor == color;
                  
                  return GestureDetector(
                    onTap: _isChangingColor 
                        ? null 
                        : () async {
                            if (!isSelected) {
                              setState(() => _isChangingColor = true);
                              // Pequeño delay antes de cambiar para mostrar el loading
                              await Future.delayed(const Duration(milliseconds: 50));
                              themeController.changeThemeColor(color);
                              await Future.delayed(const Duration(milliseconds: 400));
                              if (mounted) {
                                setState(() => _isChangingColor = false);
                              }
                            }
                          },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(int.parse(color.replaceFirst('#', '0xFF'))),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected 
                              ? Get.theme.colorScheme.onPrimary 
                              : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: Color(int.parse(color.replaceFirst('#', '0xFF'))).withOpacity(0.5),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                        ],
                      ),
                      child: _isChangingColor && isSelected
                          ? Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                            )
                          : isSelected
                              ? Center(
                                  child: Icon(
                                    Icons.check,
                                    color: Theme.of(context).colorScheme.onPrimary,
                                    size: 20,
                                  ),
                                )
                              : null,
                    ),
                  );
                },
              );
            }),
            
            const SizedBox(height: 20),
            
            // Modo oscuro
            Obx(() {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Get.theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Get.theme.colorScheme.outline.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      themeController.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                      color: Get.theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Modo Oscuro',
                            style: Get.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            themeController.isDarkMode ? 'Tema oscuro activado' : 'Tema claro activado',
                            style: Get.textTheme.bodySmall?.copyWith(
                              color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _isChangingTheme
                        ? Container(
                            width: 50,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Center(
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Switch(
                            value: themeController.isDarkMode,
                            onChanged: (value) async {
                              setState(() => _isChangingTheme = true);
                              // Pequeño delay antes de cambiar
                              await Future.delayed(const Duration(milliseconds: 50));
                              themeController.toggleDarkMode(value);
                              await Future.delayed(const Duration(milliseconds: 500));
                              if (mounted) {
                                setState(() => _isChangingTheme = false);
                              }
                            },
                            activeColor: Theme.of(context).colorScheme.primary,
                          ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
