import 'package:get/get.dart';
import '../../../core/services/database_service.dart';
import '../../pomodoro/controllers/pomodoro_controller.dart';
import '../../pomodoro/models/pomodoro_timer.dart';

class StatisticsController extends GetxController {
  // Inyección de dependencias lazy
  DatabaseService get _database => Get.find<DatabaseService>();
  
  // Estadísticas observables
  final RxMap<String, dynamic> _todayStatistics = <String, dynamic>{}.obs;
  final RxMap<String, int> _taskDistribution = <String, int>{}.obs;
  final RxList<Map<String, dynamic>> _taskList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _recentSessions = <Map<String, dynamic>>[].obs;
  
  // Guardar referencia al último pomodoro completado para evitar recargas duplicadas
  int _lastCompletedPomodoros = 0;
  
  // Getters
  Map<String, dynamic> get todayStatistics => _todayStatistics;
  Map<String, int> get taskDistribution => _taskDistribution;
  List<Map<String, dynamic>> get taskList => _taskList;
  List<Map<String, dynamic>> get recentSessions => _recentSessions;
  
  @override
  void onInit() {
    super.onInit();
    loadStatistics();
    _setupListeners();
  }
  
  /// Configurar listeners para actualización automática
  void _setupListeners() {
    try {
      final pomodoroController = Get.find<PomodoroController>();
      _lastCompletedPomodoros = pomodoroController.completedPomodorosToday;
      
      // Escuchar cambios en el timer - cuando cambia a completado, recargar
      ever(pomodoroController.currentTimer.obs, (timer) {
        final currentCompleted = pomodoroController.completedPomodorosToday;
        
        if (timer.state == TimerState.completed && 
            currentCompleted > _lastCompletedPomodoros) {
          _lastCompletedPomodoros = currentCompleted;
          Get.log('📊 Estadísticas: Timer completado, recargando en 2s...');
          // Delay pequeño para dar tiempo a que se guarde en la BD
          Future.delayed(const Duration(seconds: 2), () {
            loadStatistics();
          });
        }
      });
      
      Get.log('✅ Estadísticas: Listeners configurados');
    } catch (e) {
      Get.log('⚠️ No se pudo configurar listener de PomodoroController: $e');
    }
  }
  
  /// Cargar todas las estadísticas
  Future<void> loadStatistics() async {
    await Future.wait([
      _loadTodayStatistics(),
      _loadTaskDistribution(),
      _loadTaskList(),
      _loadRecentSessions(),
    ]);
  }
  
  /// Cargar estadísticas del día actual
  Future<void> _loadTodayStatistics() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      
      final sessions = await _database.getSessionsBetween(
        startOfDay,
        endOfDay,
      );
      
      // Calcular estadísticas
      final completedPomodoros = sessions
          .where((s) => 
              s['type'] == 'pomodoro' && 
              s['isCompleted'] == true)
          .length;
      
      final totalMinutes = sessions
          .where((s) => 
              s['type'] == 'pomodoro' && 
              s['isCompleted'] == true)
          .fold<int>(0, (sum, s) => sum + (s['duration'] as int));
      
      final uniqueTasks = sessions
          .where((s) => 
              s['type'] == 'pomodoro' && 
              s['taskDescription'] != null &&
              (s['taskDescription'] as String).isNotEmpty)
          .map((s) => s['taskDescription'])
          .toSet()
          .length;
      
      _todayStatistics.value = {
        'completedPomodoros': completedPomodoros,
        'totalMinutes': totalMinutes,
        'uniqueTasks': uniqueTasks,
        'streak': await _calculateStreak(),
      };
    } catch (e) {
      Get.log('Error cargando estadísticas del día: $e');
    }
  }
  
  /// Cargar distribución de tareas
  Future<void> _loadTaskDistribution() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      
      final sessions = await _database.getSessionsBetween(
        startOfDay,
        endOfDay,
      );
      
      final Map<String, int> distribution = {};
      
      for (final session in sessions) {
        if (session['type'] == 'pomodoro' && session['isCompleted'] == true) {
          final taskName = session['taskDescription'] as String? ?? 'Común';
          distribution[taskName] = (distribution[taskName] ?? 0) + (session['duration'] as int);
        }
      }
      
      _taskDistribution.value = distribution;
    } catch (e) {
      Get.log('Error cargando distribución de tareas: $e');
    }
  }
  
  /// Cargar lista de tareas con tiempo
  Future<void> _loadTaskList() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      
      final sessions = await _database.getSessionsBetween(
        startOfDay,
        endOfDay,
      );
      
      final Map<String, Map<String, dynamic>> taskData = {};
      
      for (final session in sessions) {
        if (session['type'] == 'pomodoro' && session['isCompleted'] == true) {
          final taskName = session['taskDescription'] as String? ?? 'Pomodoro común';
          
          if (!taskData.containsKey(taskName)) {
            taskData[taskName] = {
              'name': taskName,
              'minutes': 0,
              'sessions': 0,
            };
          }
          
          taskData[taskName]!['minutes'] = 
              (taskData[taskName]!['minutes'] as int) + (session['duration'] as int);
          taskData[taskName]!['sessions'] = 
              (taskData[taskName]!['sessions'] as int) + 1;
        }
      }
      
      // Ordenar por tiempo (mayor a menor)
      final sortedTasks = taskData.values.toList()
        ..sort((a, b) => (b['minutes'] as int).compareTo(a['minutes'] as int));
      
      _taskList.value = sortedTasks;
    } catch (e) {
      Get.log('Error cargando lista de tareas: $e');
    }
  }
  
  /// Cargar sesiones recientes
  Future<void> _loadRecentSessions() async {
    try {
      final sessions = await _database.getRecentSessions(limit: 10);
      
      _recentSessions.value = sessions.map((session) => {
        'task': session['taskDescription'],
        'duration': session['duration'],
        'startTime': session['startTime'],
        'isCompleted': session['isCompleted'],
        'type': session['type'],
      }).toList();
    } catch (e) {
      Get.log('Error cargando sesiones recientes: $e');
    }
  }
  
  /// Calcular racha de días consecutivos
  Future<int> _calculateStreak() async {
    try {
      final today = DateTime.now();
      int streak = 0;
      DateTime checkDate = DateTime(today.year, today.month, today.day);
      
      // Verificar días consecutivos hacia atrás
      while (true) {
        final startOfDay = checkDate;
        final endOfDay = checkDate.add(const Duration(days: 1));
        
        final sessions = await _database.getSessionsBetween(
          startOfDay,
          endOfDay,
        );
        
        final hasCompletedPomodoro = sessions.any((s) => 
          s['type'] == 'pomodoro' && s['isCompleted'] == true
        );
        
        if (hasCompletedPomodoro) {
          streak++;
          checkDate = checkDate.subtract(const Duration(days: 1));
        } else {
          break;
        }
        
        // Limitar a 365 días para evitar bucle infinito
        if (streak >= 365) break;
      }
      
      return streak;
    } catch (e) {
      Get.log('Error calculando racha: $e');
      return 0;
    }
  }
  
  /// Obtener estadísticas de un rango de fechas
  Future<Map<String, dynamic>> getStatisticsForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final sessions = await _database.getSessionsBetween(start, end);
      
      final completedPomodoros = sessions
          .where((s) => 
              s['type'] == 'pomodoro' && 
              s['isCompleted'] == true)
          .length;
      
      final totalMinutes = sessions
          .where((s) => 
              s['type'] == 'pomodoro' && 
              s['isCompleted'] == true)
          .fold<int>(0, (sum, s) => sum + (s['duration'] as int));
      
      return {
        'completedPomodoros': completedPomodoros,
        'totalMinutes': totalMinutes,
        'totalHours': (totalMinutes / 60).toStringAsFixed(1),
        'averagePerDay': (completedPomodoros / end.difference(start).inDays).toStringAsFixed(1),
      };
    } catch (e) {
      Get.log('Error obteniendo estadísticas de rango: $e');
      return {};
    }
  }
}

