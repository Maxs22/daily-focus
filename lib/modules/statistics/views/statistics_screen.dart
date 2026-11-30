import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import '../../../core/services/ads_service.dart';
import '../controllers/statistics_controller.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StatisticsController controller = Get.put(StatisticsController());
    
    // Intentar obtener AdsService
    AdsService? adsService;
    try {
      adsService = Get.find<AdsService>();
    } catch (e) {
      // AdsService no está disponible
    }
    
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Estadísticas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.loadStatistics(),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.loadStatistics(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fixed reserved space: loading never shifts statistics content.
                // Kept away from navigation and action controls.
                if (adsService != null) _buildBannerSlot(adsService),
                const SizedBox(height: 20),

                // Resumen del día
                _buildTodaySummary(controller),
                
                const SizedBox(height: 20),
                
                // Gráfico de distribución
                _buildDistributionChart(controller),
                
                const SizedBox(height: 20),
                
                // Lista de tareas con tiempo
                _buildTasksList(controller),
                
                const SizedBox(height: 20),
                
                // Historial de sesiones
                _buildSessionHistory(controller),
                
                const SizedBox(height: 20),
                
                const SizedBox(height: 90), // Espacio para la barra de navegación
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerSlot(AdsService service) {
    return Center(
      child: SizedBox(
        width: AdSize.banner.width.toDouble(),
        height: AdSize.banner.height.toDouble(),
        child: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth < AdSize.banner.width) {
            return const SizedBox.shrink();
          }
          return Obx(() {
            final banner = service.statisticsBanner.value;
            return banner == null
                ? const SizedBox.shrink()
                : AdWidget(key: ObjectKey(banner), ad: banner);
          });
        }),
      ),
    );
  }

  Widget _buildTodaySummary(StatisticsController controller) {
    return Obx(() {
      final stats = controller.todayStatistics;
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    color: Get.theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Resumen de Hoy',
                    style: Get.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.timer,
                      label: 'Pomodoros',
                      value: '${stats['completedPomodoros'] ?? 0}',
                      color: Get.theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.access_time,
                      label: 'Tiempo Total',
                      value: '${stats['totalMinutes'] ?? 0}m',
                      color: Get.theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.task_alt,
                      label: 'Tareas',
                      value: '${stats['uniqueTasks'] ?? 0}',
                      color: Get.theme.colorScheme.tertiary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.local_fire_department,
                      label: 'Racha',
                      value: '${stats['streak'] ?? 0}',
                      color: Get.theme.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: Get.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: Get.textTheme.bodySmall?.copyWith(
              color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionChart(StatisticsController controller) {
    return Obx(() {
      final taskData = controller.taskDistribution;
      
      if (taskData.isEmpty) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.pie_chart_outline,
                    size: 48,
                    color: Get.theme.colorScheme.onSurface.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay datos para mostrar',
                    style: Get.textTheme.bodyMedium?.copyWith(
                      color: Get.theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Distribución del Tiempo',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: _buildPieChartSections(taskData),
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  List<PieChartSectionData> _buildPieChartSections(Map<String, int> taskData) {
    final colors = [
      Get.theme.colorScheme.primary,
      Get.theme.colorScheme.secondary,
      Get.theme.colorScheme.tertiary,
      Get.theme.colorScheme.error,
      Get.theme.colorScheme.primaryContainer,
      Get.theme.colorScheme.secondaryContainer,
    ];
    
    int colorIndex = 0;
    return taskData.entries.map((entry) {
      final color = colors[colorIndex % colors.length];
      colorIndex++;
      
      return PieChartSectionData(
        value: entry.value.toDouble(),
        title: '${entry.value}m',
        color: color,
        radius: 50,
        titleStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Get.theme.colorScheme.onPrimary,
        ),
      );
    }).toList();
  }

  Widget _buildTasksList(StatisticsController controller) {
    return Obx(() {
      final tasks = controller.taskList;
      
      if (tasks.isEmpty) {
        return const SizedBox.shrink();
      }
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tiempo por Tarea',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              
              ...tasks.asMap().entries.map((entry) => 
                _buildExpandableTaskItem(entry.key, entry.value)),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildExpandableTaskItem(int index, Map<String, dynamic> task) {
    final taskName = task['name'] as String;
    final minutes = task['minutes'] as int;
    final sessions = task['sessions'] as int;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Get.theme.colorScheme.surfaceVariant.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Get.theme.colorScheme.outline.withOpacity(0.1),
        ),
      ),
      child: Theme(
        data: Theme.of(Get.context!).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 8,
            height: 40,
            decoration: BoxDecoration(
              color: Get.theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      taskName,
                      style: Get.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$sessions sesiones',
                      style: Get.textTheme.bodySmall?.copyWith(
                        color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Get.theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${minutes}m',
                      style: Get.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Get.theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  
                  // Información detallada
                  Row(
                    children: [
                      Icon(
                        Icons.timer,
                        size: 16,
                        color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Tiempo total: $minutes minutos',
                        style: Get.textTheme.bodySmall?.copyWith(
                          color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Row(
                    children: [
                      Icon(
                        Icons.repeat,
                        size: 16,
                        color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Sesiones completadas: $sessions',
                        style: Get.textTheme.bodySmall?.copyWith(
                          color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Row(
                    children: [
                      Icon(
                        Icons.analytics,
                        size: 16,
                        color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Promedio por sesión: ${(minutes / sessions).round()} minutos',
                        style: Get.textTheme.bodySmall?.copyWith(
                          color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  
                  if (minutes >= 60) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.trending_up,
                          size: 16,
                          color: Get.theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '¡Excelente productividad!',
                          style: Get.textTheme.bodySmall?.copyWith(
                            color: Get.theme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSessionHistory(StatisticsController controller) {
    return Obx(() {
      final sessions = controller.recentSessions;
      
      if (sessions.isEmpty) {
        return const SizedBox.shrink();
      }
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sesiones Recientes',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              
              ...sessions.asMap().entries.map((entry) => 
                _buildExpandableSessionItem(entry.key, entry.value)),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildExpandableSessionItem(int index, Map<String, dynamic> session) {
    final task = session['task'] as String?;
    final duration = session['duration'] as int;
    final startTime = session['startTime'] as DateTime;
    final isCompleted = session['isCompleted'] as bool;
    final type = session['type'] as String?;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Get.theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Get.theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Theme(
        data: Theme.of(Get.context!).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Row(
            children: [
              Icon(
                isCompleted ? Icons.check_circle : Icons.timer,
                color: isCompleted 
                    ? Get.theme.colorScheme.primary 
                    : Get.theme.colorScheme.onSurface.withOpacity(0.5),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task?.isNotEmpty == true ? task! : 'Pomodoro común',
                      style: Get.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      DateFormat('HH:mm').format(startTime),
                      style: Get.textTheme.bodySmall?.copyWith(
                        color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Get.theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$duration min',
                  style: Get.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Get.theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  
                  // Información detallada
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Duración: $duration minutos',
                        style: Get.textTheme.bodySmall?.copyWith(
                          color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 16,
                        color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Inicio: ${DateFormat('HH:mm').format(startTime)}',
                        style: Get.textTheme.bodySmall?.copyWith(
                          color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  
                  if (isCompleted) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 16,
                          color: Get.theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Completado exitosamente',
                          style: Get.textTheme.bodySmall?.copyWith(
                            color: Get.theme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  if (task?.isNotEmpty == true) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.task_alt,
                          size: 16,
                          color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tarea: $task',
                            style: Get.textTheme.bodySmall?.copyWith(
                              color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  const SizedBox(height: 8),
                  
                  Row(
                    children: [
                      Icon(
                        _getTypeIcon(type),
                        size: 16,
                        color: _getTypeColor(type),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Tipo: ${_getTypeText(type)}',
                        style: Get.textTheme.bodySmall?.copyWith(
                          color: _getTypeColor(type),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  // Funciones auxiliares para el tipo de sesión
  IconData _getTypeIcon(String? type) {
    switch (type) {
      case 'pomodoro':
        return Icons.timer;
      case 'shortBreak':
        return Icons.coffee;
      case 'longBreak':
        return Icons.bedtime;
      default:
        return Icons.timer;
    }
  }

  Color _getTypeColor(String? type) {
    switch (type) {
      case 'pomodoro':
        return Get.theme.colorScheme.primary;
      case 'shortBreak':
        return Get.theme.colorScheme.secondary;
      case 'longBreak':
        return Get.theme.colorScheme.tertiary;
      default:
        return Get.theme.colorScheme.primary;
    }
  }

  String _getTypeText(String? type) {
    switch (type) {
      case 'pomodoro':
        return 'Pomodoro';
      case 'shortBreak':
        return 'Descanso Corto';
      case 'longBreak':
        return 'Descanso Largo';
      default:
        return 'Sesión';
    }
  }
}

