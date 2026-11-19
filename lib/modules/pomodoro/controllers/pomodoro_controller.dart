import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import '../models/pomodoro_timer.dart';
import '../models/pomodoro_session.dart';
import '../models/task.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/database_service.dart';
import '../../../core/services/sound_service.dart';
import '../../../core/services/ads_service.dart';
import '../../statistics/controllers/statistics_controller.dart';

class PomodoroController extends GetxController with WidgetsBindingObserver {
  // Servicios - Inyección de dependencias lazy (SOLID - Dependency Inversion)
  StorageService get _storage => Get.find<StorageService>();
  NotificationService get _notificationService => Get.find<NotificationService>();
  DatabaseService get _databaseService => Get.find<DatabaseService>();
  SoundService get _soundService => Get.find<SoundService>();
  
  // AdsService opcional (puede no estar disponible)
  AdsService? get _adsService {
    try {
      return Get.find<AdsService>();
    } catch (e) {
      return null;
    }
  }

  // Timer principal
  Timer? _timer;
  Timer? _dayRolloverTimer;
  bool _isInBackground = false;
  int _taskSelectionRevision = 0;
  DateTime? _statisticsDate;
  DateTime? _requestedStatisticsDate;
  Future<void> _statisticsUpdates = Future<void>.value();
  
  // Estado del timer
  final Rx<PomodoroTimer> _currentTimer = Rx<PomodoroTimer>(
    PomodoroTimer.initial(
      type: PomodoroType.pomodoro,
      durationInMinutes: 25,
    ),
  );

  // Configuración
  final RxInt _pomodoroDuration = 25.obs;
  final RxInt _shortBreakDuration = 5.obs;
  final RxInt _longBreakDuration = 15.obs;
  final RxInt _pomodorosUntilLongBreak = 4.obs;
  final RxInt _dailyGoal = 8.obs;

  // Evento emitido solamente después de persistir una sesión completada.
  final RxInt _persistedSessionRevision = 0.obs;
  RxInt get persistedSessionRevision => _persistedSessionRevision;

  // Estadísticas
  final RxInt _completedPomodorosToday = 0.obs;
  final RxInt _completedBreaksToday = 0.obs;
  final RxInt _totalWorkTimeToday = 0.obs; // en minutos
  final RxInt _totalBreakTimeToday = 0.obs; // en minutos

  // Sesión actual (trackeo de pomodoros/descansos en la tarea actual)
  final RxInt _sessionCompletedPomodoros = 0.obs;
  final RxInt _sessionCompletedBreaks = 0.obs;
  final RxInt _sessionTotalWorkTime = 0.obs; // Tiempo real trabajado en minutos
  final RxString _currentTaskTitle = ''.obs;
  final Rx<Task?> _currentTask = Rx<Task?>(null);
  
  // Lista reactiva de tareas
  final RxList<Task> _tasks = <Task>[].obs;
  final RxList<Task> _completedTasks = <Task>[].obs;

  // Estado de la aplicación
  final RxBool _isInitialized = false.obs;
  final RxBool _keepScreenOn = false.obs;

  // Getters
  PomodoroTimer get currentTimer => _currentTimer.value;
  int get pomodoroDuration => _pomodoroDuration.value;
  int get shortBreakDuration => _shortBreakDuration.value;
  int get longBreakDuration => _longBreakDuration.value;
  int get pomodorosUntilLongBreak => _pomodorosUntilLongBreak.value;
  int get dailyGoal => _dailyGoal.value;
  int get completedPomodorosToday => _completedPomodorosToday.value;
  int get completedBreaksToday => _completedBreaksToday.value;
  int get totalWorkTimeToday => _totalWorkTimeToday.value;
  int get totalBreakTimeToday => _totalBreakTimeToday.value;
  int get sessionCompletedPomodoros => _sessionCompletedPomodoros.value;
  int get sessionCompletedBreaks => _sessionCompletedBreaks.value;
  int get sessionTotalWorkTime => _sessionTotalWorkTime.value;
  String get currentTaskTitle => _currentTaskTitle.value;
  Task? get currentTask => _currentTask.value;
  List<Task> get tasks => _tasks;
  List<Task> get completedTasks => _completedTasks;
  bool get isInitialized => _isInitialized.value;
  bool get keepScreenOn => _keepScreenOn.value;

  // Progreso hacia la meta diaria
  double get dailyGoalProgress => _dailyGoal.value > 0 ? _completedPomodorosToday.value / _dailyGoal.value : 0.0;
  bool get isDailyGoalAchieved => _completedPomodorosToday.value >= _dailyGoal.value;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initializeController();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    // Guardar estado del timer si está corriendo
    if (_currentTimer.value.isRunning && !_isInBackground) {
      _saveTimerState();
    }
    _timer?.cancel();
    _dayRolloverTimer?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (!_isInitialized.value) return;

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        if (_isInBackground) break;
        _isInBackground = true;
        _timer?.cancel();
        // App pasa a segundo plano - guardar estado y programar notificación
        if (_currentTimer.value.isRunning) {
          _saveTimerState();
          
          // Re-programar notificación con el tiempo restante actual
          _scheduleTimerCompletionNotification();
          
          Get.log('🔵 App en background - Estado guardado y notificación programada');
          
          // Mostrar notificación de que el timer continúa
          Get.snackbar(
            'Timer en Background',
            'El pomodoro continuará corriendo. Recibirás una notificación cuando termine.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Get.theme.colorScheme.primary,
            colorText: Get.theme.colorScheme.onPrimary,
            duration: const Duration(seconds: 2),
          );
        }
        break;
      
      case AppLifecycleState.resumed:
        // App vuelve a primer plano - restaurar estado
        Get.log('🟢 App en foreground - Restaurando estado');
        _isInBackground = false;
        _refreshTodayStatistics();
        _restoreTimerState();
        break;
    }
  }

  // Guardar estado del timer para background
  void _saveTimerState() {
    try {
      final state = {
        'isRunning': _currentTimer.value.isRunning,
        'remainingSeconds': _currentTimer.value.remainingSeconds,
        'totalSeconds': _currentTimer.value.totalSeconds,
        'type': _currentTimer.value.type.toString(),
        'startTime': _currentTimer.value.startTime?.toIso8601String(),
        'taskTitle': _currentTaskTitle.value,
        'taskId': _currentTask.value?.id,
        'sessionPomodoros': _sessionCompletedPomodoros.value,
        'sessionBreaks': _sessionCompletedBreaks.value,
        'sessionWorkTime': _sessionTotalWorkTime.value,
        'savedAt': DateTime.now().toIso8601String(),
      };
      
      _storage.timerState = state;
      Get.log('✅ Estado del timer guardado: ${_currentTimer.value.formattedTime} restantes');
    } catch (e) {
      Get.log('❌ Error al guardar estado del timer: $e');
    }
  }

  // Restaurar estado del timer desde background
  Future<bool> _restoreTimerState() async {
    try {
      final state = _storage.timerState;
      if (state == null) {
        Get.log('ℹ️ No hay estado guardado para restaurar');
        return false;
      }

      Get.log('🔄 Intentando restaurar timer...');

      final savedAt = DateTime.parse(state['savedAt'] as String);
      final now = DateTime.now();
      final elapsedSeconds = now.isBefore(savedAt)
          ? 0
          : now.difference(savedAt).inSeconds;

      Get.log('⏱️ Tiempo transcurrido en background: ${elapsedSeconds}s');

      final wasRunning = state['isRunning'] as bool;
      if (!wasRunning) {
        _storage.clearTimerState();
        Get.log('ℹ️ Timer no estaba corriendo, limpiando estado');
        return false;
      }

      final savedRemainingSeconds = state['remainingSeconds'] as int;
      final remainingSeconds = savedRemainingSeconds - elapsedSeconds;
      
      Get.log('⏱️ Tiempo restante calculado: ${remainingSeconds}s (original: ${savedRemainingSeconds}s)');
      
      // Restaurar el timer
      final typeStr = state['type'] as String;
      PomodoroType type = PomodoroType.pomodoro;
      if (typeStr.contains('shortBreak')) {
        type = PomodoroType.shortBreak;
      } else if (typeStr.contains('longBreak')) {
        type = PomodoroType.longBreak;
      }

      // Restaurar información de la tarea
      _currentTaskTitle.value = state['taskTitle'] as String? ?? '';
      _sessionCompletedPomodoros.value = state['sessionPomodoros'] as int? ?? 0;
      _sessionCompletedBreaks.value = state['sessionBreaks'] as int? ?? 0;
      _sessionTotalWorkTime.value = state['sessionWorkTime'] as int? ?? 0;
      
      final taskId = state['taskId'] as int?;
      _currentTask.value = taskId != null && _currentTaskTitle.value.trim().isNotEmpty
          ? _tasks.firstWhereOrNull((task) => task.id == taskId)
          : null;

      _timer?.cancel();

      // Restaurar timer con tiempo actualizado
      _currentTimer.value = PomodoroTimer(
        state: TimerState.running,
        totalSeconds: state['totalSeconds'] as int,
        remainingSeconds: remainingSeconds > 0 ? remainingSeconds : 0,
        type: type,
        startTime: state['startTime'] != null 
            ? DateTime.parse(state['startTime'] as String)
            : savedAt.subtract(Duration(
                seconds: (state['totalSeconds'] as int) - savedRemainingSeconds,
              )),
        taskDescription: type == PomodoroType.pomodoro && _currentTaskTitle.value.isNotEmpty
            ? _currentTaskTitle.value
            : null,
        completedPomodoros: _sessionCompletedPomodoros.value,
        completedBreaks: _sessionCompletedBreaks.value,
      );

      if (remainingSeconds <= 0) {
        _completeTimer(
          completedAt: savedAt.add(Duration(seconds: savedRemainingSeconds)),
        );
        Get.log('⏰ Timer terminado en background y sesión registrada');
        return true;
      }

      // Reiniciar countdown
      _startCountdown();
      _updateKeepScreenOn(true);

      // Notificar al usuario
      Get.snackbar(
        '✅ Timer Restaurado',
        '${_currentTimer.value.formattedTime} restantes',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
        duration: const Duration(seconds: 3),
      );

      Get.log('✅ Timer restaurado exitosamente: ${_currentTimer.value.formattedTime}');
      return true;
    } catch (e) {
      Get.log('❌ Error al restaurar timer: $e');
      _storage.clearTimerState();
      return false;
    }
  }

  // Inicializar el controlador
  Future<void> _initializeController() async {
    try {
      // Cargar configuración desde almacenamiento
      _loadSettings();
      
      // Cargar estadísticas del día
      await _loadTodayStatistics();
      
      // Cargar tareas desde la base de datos
      await loadTasks();
      
      // Intentar restaurar timer desde background
      final restored = await _restoreTimerState();
      
      // Conservar también el siguiente timer preparado tras una restauración vencida.
      if (!restored) {
        _setupInitialTimer();
      }
      
      _isInitialized.value = true;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
        didChangeAppLifecycleState(lifecycle);
      }
    } catch (e) {
      Get.log('Error al inicializar PomodoroController: $e');
    }
  }

  // Cargar configuración desde almacenamiento
  void _loadSettings() {
    _pomodoroDuration.value = _storage.pomodoroDuration;
    _shortBreakDuration.value = _storage.shortBreakDuration;
    _longBreakDuration.value = _storage.longBreakDuration;
    _pomodorosUntilLongBreak.value = _storage.pomodorosUntilLongBreak;
    _dailyGoal.value = _storage.dailyGoal;
    _keepScreenOn.value = _storage.keepScreenOn;
  }

  // Cargar estadísticas del día actual
  DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  // Serializar cargas y guardados para no mezclar dos días ni perder incrementos.
  void _refreshTodayStatistics() {
    if (isClosed) return;
    final today = _dateOnly(DateTime.now());
    if (_requestedStatisticsDate == today) return;
    _requestedStatisticsDate = today;
    _statisticsUpdates = _statisticsUpdates.then((_) => _loadTodayStatistics());
  }

  Future<void> _loadTodayStatistics({DateTime? date}) async {
    final day = _dateOnly(date ?? DateTime.now());
    try {
      final stats = await _databaseService.getDailyStatistics(day);
      _completedPomodorosToday.value = stats?['pomodoros_completed'] ?? 0;
      _completedBreaksToday.value = 0; // No se persiste por separado
      _totalWorkTimeToday.value = stats?['total_work_time'] ?? 0;
      _totalBreakTimeToday.value = stats?['total_break_time'] ?? 0;
      _statisticsDate = day;
      _requestedStatisticsDate = day;
      _dayRolloverTimer?.cancel();
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day + 1);
      if (!isClosed) {
        _dayRolloverTimer = Timer(midnight.difference(now), _refreshTodayStatistics);
      }
    } catch (e) {
      _requestedStatisticsDate = null;
      Get.log('Error al cargar estadísticas del día: $e');
    }
  }

  // Configurar timer inicial
  void _setupInitialTimer() {
    _currentTimer.value = PomodoroTimer.initial(
      type: PomodoroType.pomodoro,
      durationInMinutes: _pomodoroDuration.value,
    );
  }

  // Iniciar timer
  void startTimer() {
    if (!_currentTimer.value.canStart) return;

    final wasFirstStart = _currentTimer.value.startTime == null;
    final taskTitle = _currentTimer.value.type == PomodoroType.pomodoro 
        ? _currentTaskTitle.value.isNotEmpty ? _currentTaskTitle.value : null
        : null;
    
    Get.log('▶️ Iniciando timer con título: "$taskTitle"');
    
    _currentTimer.value = _currentTimer.value.copyWith(
      state: TimerState.running,
      startTime: wasFirstStart ? DateTime.now() : _currentTimer.value.startTime,
      completedPomodoros: _sessionCompletedPomodoros.value,
      completedBreaks: _sessionCompletedBreaks.value,
      taskDescription: taskTitle,
    );

    _startCountdown();
    _updateKeepScreenOn(true);
    
    // Reproducir sonido y vibrar al iniciar
    _soundService.playStartSound();
    _soundService.vibrateStart();
    
    _saveTimerState();

    // Programar notificación para despertar la app cuando termine el timer
    _scheduleTimerCompletionNotification();
  }
  
  /// Programar notificación que despierta la app al completar el timer
  void _scheduleTimerCompletionNotification() {
    final remainingSeconds = _currentTimer.value.remainingSeconds;
    final type = _currentTimer.value.type;
    
    String title;
    String body;
    
    if (type == PomodoroType.pomodoro) {
      title = '¡Pomodoro completado! 🍅';
      body = '¡Excelente trabajo! Es hora de tomar un descanso.';
    } else {
      title = '¡Descanso terminado! ⏰';
      body = '¡Es hora de volver al trabajo!';
    }
    
    // Programar notificación exacta que despierte el dispositivo
    _notificationService.scheduleTimerNotification(
      id: 100, // ID único para notificaciones de timer
      title: title,
      body: body,
      delay: Duration(seconds: remainingSeconds),
    );
  }

  // Pausar timer
  void pauseTimer() {
    if (!_currentTimer.value.canPause) return;

    _timer?.cancel();
    _currentTimer.value = _currentTimer.value.copyWith(
      state: TimerState.paused,
    );
    
    // Cancelar notificación programada
    _notificationService.cancelNotification(100);
    
    // Guardar estado
    _saveTimerState();
    
    _updateKeepScreenOn(false);
  }

  // Detener timer
  void stopTimer() {
    _timer?.cancel();
    
    // Cancelar notificación programada
    _notificationService.cancelNotification(100);
    _currentTimer.value = _currentTimer.value.copyWith(
      state: TimerState.stopped,
      remainingSeconds: _currentTimer.value.totalSeconds,
      startTime: null,
    );
    
    // Limpiar estado guardado
    _storage.clearTimerState();
    
    _updateKeepScreenOn(false);
  }

  // Reiniciar timer
  void resetTimer() {
    stopTimer();
    _setupInitialTimer();
  }

  // Cambiar tipo de timer
  void changeTimerType(PomodoroType type) {
    if (_currentTimer.value.isRunning) return;

    int duration;
    switch (type) {
      case PomodoroType.pomodoro:
        duration = _pomodoroDuration.value;
        break;
      case PomodoroType.shortBreak:
        duration = _shortBreakDuration.value;
        break;
      case PomodoroType.longBreak:
        duration = _longBreakDuration.value;
        break;
    }

    _currentTimer.value = PomodoroTimer.initial(
      type: type,
      durationInMinutes: duration,
      taskDescription: _currentTimer.value.taskDescription,
    );
  }

  // Actualizar duración del timer actual
  void updateTimerDuration(int minutes) {
    if (_currentTimer.value.isRunning) return;

    final seconds = minutes * 60;
    _currentTimer.value = _currentTimer.value.copyWith(
      totalSeconds: seconds,
      remainingSeconds: seconds,
    );
  }

  // Iniciar countdown
  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!identical(timer, _timer) || !_currentTimer.value.isRunning) {
        timer.cancel();
        return;
      }
      _refreshTodayStatistics();
      final current = _currentTimer.value;
      
      if (current.remainingSeconds <= 1) {
        _completeTimer();
      } else {
        _currentTimer.value = current.copyWith(
          remainingSeconds: current.remainingSeconds - 1,
        );
      }
    });
  }

  // Completar timer
  void _completeTimer({DateTime? completedAt}) {
    if (!_currentTimer.value.isRunning) return;
    _timer?.cancel();
    _storage.clearTimerState();
    _notificationService.cancelNotification(100);
    final endTime = completedAt ?? DateTime.now();
    
    final completed = _currentTimer.value.copyWith(
      state: TimerState.completed,
      remainingSeconds: 0,
      completedPomodoros: _sessionCompletedPomodoros.value,
      completedBreaks: _sessionCompletedBreaks.value,
    );
    
    _currentTimer.value = completed;
    
    // Guardar sesión completada
    _saveCompletedSession(completed, endTime);
    
    // Actualizar estadísticas
    _updateStatistics(endTime);
    
    // Mostrar notificación - COMENTADO para evitar duplicados
    // El NotificationService ya maneja las notificaciones programadas
    // _showCompletionNotification();
    
    _updateKeepScreenOn(false);

    // El siguiente intervalo empieza ahora, nunca se simulan ciclos vencidos.
    _prepareNextTimer();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final canAutoStart = !_isInBackground &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
    final autoStart = _currentTimer.value.type == PomodoroType.pomodoro
        ? _storage.autoStartPomodoros
        : _storage.autoStartBreaks;
    if (canAutoStart && autoStart) startTimer();
  }

  // Guardar sesión completada
  Future<void> _saveCompletedSession(PomodoroTimer completed, DateTime endTime) async {
    try {
      final session = PomodoroSession(
        startTime: completed.startTime!,
        endTime: endTime,
        duration: completed.totalSeconds ~/ 60,
        type: completed.type,
        isCompleted: true,
        taskDescription: completed.taskDescription,
        createdAt: DateTime.now(),
      );

      Get.log('💾 Guardando sesión con título: "${session.taskDescription}"');
      await _databaseService.insertSession(session.toMap());
      if (!isClosed) _persistedSessionRevision.value++;

      // Sincronizar con Firebase (temporalmente comentado)
      // await _firebaseService.saveSession(session.toMap());
    } catch (e) {
      Get.log('Error al guardar sesión: $e');
    }
  }

  // Actualizar estadísticas
  void _updateStatistics(DateTime completedAt) {
    final type = _currentTimer.value.type;
    final duration = _currentTimer.value.totalSeconds ~/ 60;
    
    if (type == PomodoroType.pomodoro) {
      _sessionCompletedPomodoros.value++;
      _sessionTotalWorkTime.value += duration; // Agregar tiempo real trabajado
      
      // Actualizar tarea en la base de datos si existe
      if (_currentTask.value != null) {
        updateTaskInDatabase();
      }
      
      // Reproducir sonido (incluye vibración si está activada)
      _soundService.playPomodoroCompleteSound();
      
    } else {
      _sessionCompletedBreaks.value++;
      
      // Reproducir sonido (incluye vibración si está activada)
      _soundService.playBreakCompleteSound();
    }

    _statisticsUpdates = _statisticsUpdates.then((_) async {
      final day = _dateOnly(completedAt);
      if (_statisticsDate != day) {
        await _loadTodayStatistics(date: day);
      }
      // Una carga fallida no debe sobrescribir otro día con contadores viejos.
      if (_statisticsDate != day) return;
      if (type == PomodoroType.pomodoro) {
        _completedPomodorosToday.value++;
        _totalWorkTimeToday.value += duration;
      } else {
        _completedBreaksToday.value++;
        _totalBreakTimeToday.value += duration;
      }
      await _saveDailyStatistics();

      if (day == _dateOnly(DateTime.now()) && type == PomodoroType.pomodoro) {
        if (_completedPomodorosToday.value % 4 == 0) {
          _showInterstitialAd('4 pomodoros completados - Ciclo completo');
        }
        if (isDailyGoalAchieved && _completedPomodorosToday.value == _dailyGoal.value) {
          _showInterstitialAd('Meta diaria alcanzada');
        }
        if (isDailyGoalAchieved) _showDailyGoalNotification();
      }
      if (_statisticsDate != _dateOnly(DateTime.now())) {
        await _loadTodayStatistics();
      }
    }).catchError((Object error) {
      Get.log('Error al actualizar estadísticas: $error');
    });
  }

  // Mostrar anuncio intersticial
  void _showInterstitialAd(String reason) {
    _adsService?.showInterstitialAd(reason: reason);
  }

  // Guardar estadísticas diarias
  Future<void> _saveDailyStatistics() async {
    try {
      final today = _statisticsDate;
      if (today == null) return;
      final dateStr = today.toIso8601String().split('T')[0];
      final statsData = {
        'date': dateStr,
        'pomodoros_completed': _completedPomodorosToday.value,
        'total_work_time': _totalWorkTimeToday.value,
        'total_break_time': _totalBreakTimeToday.value,
        'productivity_avg': 0.0, // Se calcula después
        'goal_achieved': isDailyGoalAchieved ? 1 : 0, // Convertir bool a int
        'created_at': DateTime.now().toIso8601String(),
      };

      final stats = await _databaseService.getDailyStatistics(today);
      if (stats != null) {
        await _databaseService.updateDailyStatistics(dateStr, statsData);
      } else {
        await _databaseService.insertDailyStatistics(statsData);
      }
    } catch (e) {
      Get.log('Error al guardar estadísticas diarias: $e');
    }
  }

  // Preparar siguiente timer
  void _prepareNextTimer() {
    final nextType = _currentTimer.value.getNextType(
      pomodorosUntilLongBreak: _pomodorosUntilLongBreak.value,
    );
    final nextDuration = _currentTimer.value.getNextDuration(
      pomodoroMinutes: _pomodoroDuration.value,
      shortBreakMinutes: _shortBreakDuration.value,
      longBreakMinutes: _longBreakDuration.value,
      pomodorosUntilLongBreak: _pomodorosUntilLongBreak.value,
    );

    _currentTimer.value = PomodoroTimer(
      state: TimerState.stopped,
      totalSeconds: nextDuration * 60,
      remainingSeconds: nextDuration * 60,
      type: nextType,
      taskDescription: nextType == PomodoroType.pomodoro ? _currentTaskTitle.value : null,
      completedPomodoros: _sessionCompletedPomodoros.value,
      completedBreaks: _sessionCompletedBreaks.value,
    );
  }

  // Mostrar notificación de completado - DEPRECADO
  // Comentado para evitar notificaciones duplicadas
  // El NotificationService maneja las notificaciones automáticamente
  // void _showCompletionNotification() {
  //   final type = _currentTimer.value.type;
  //   
  //   if (type == PomodoroType.pomodoro) {
  //     _notificationService.showPomodoroCompleteNotification();
  //   } else {
  //     _notificationService.showBreakCompleteNotification();
  //   }
  // }

  // Mostrar notificación de meta diaria
  void _showDailyGoalNotification() {
    _notificationService.showDailyGoalAchievedNotification();
  }

  // Actualizar configuración
  void updateSettings({
    int? pomodoroDuration,
    int? shortBreakDuration,
    int? longBreakDuration,
    int? pomodorosUntilLongBreak,
    int? dailyGoal,
  }) {
    if (pomodoroDuration != null) {
      _pomodoroDuration.value = pomodoroDuration;
      _storage.pomodoroDuration = pomodoroDuration;

      if (_currentTimer.value.type == PomodoroType.pomodoro && _currentTimer.value.isStopped) {
        updateTimerDuration(pomodoroDuration);
      }
    }
    
    if (shortBreakDuration != null) {
      _shortBreakDuration.value = shortBreakDuration;
      _storage.shortBreakDuration = shortBreakDuration;
      if (_currentTimer.value.type == PomodoroType.shortBreak && _currentTimer.value.isStopped) {
        updateTimerDuration(shortBreakDuration);
      }
    }
    
    if (longBreakDuration != null) {
      _longBreakDuration.value = longBreakDuration;
      _storage.longBreakDuration = longBreakDuration;
      if (_currentTimer.value.type == PomodoroType.longBreak && _currentTimer.value.isStopped) {
        updateTimerDuration(longBreakDuration);
      }
    }
    
    if (pomodorosUntilLongBreak != null) {
      _pomodorosUntilLongBreak.value = pomodorosUntilLongBreak;
      _storage.pomodorosUntilLongBreak = pomodorosUntilLongBreak;
    }
    
    if (dailyGoal != null) {
      _dailyGoal.value = dailyGoal;
      _storage.dailyGoal = dailyGoal;
    }
  }

  // Actualizar mantener pantalla encendida
  void _updateKeepScreenOn(bool keepOn) {
    if (_storage.keepScreenOn) {
      if (keepOn) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    }
  }

  // Establecer descripción de tarea
  void setTaskDescription(String? description) {
    if (_currentTimer.value.isRunning) return;
    
    _currentTimer.value = _currentTimer.value.copyWith(
      taskDescription: description,
    );
  }

  // Actualizar solo el título de la tarea sin resetear sesión
  void updateTaskTitle(String title) {
    if (title.trim().isEmpty) {
      setTaskTitle('');
      return;
    }
    _taskSelectionRevision++;
    _currentTaskTitle.value = title;
    
    // Actualizar el timer actual con la nueva tarea
    if (_currentTimer.value.type == PomodoroType.pomodoro) {
      _currentTimer.value = _currentTimer.value.copyWith(
        taskDescription: title.isNotEmpty ? title : null,
      );
    }
  }

  // Establecer título de tarea y resetear sesión
  void setTaskTitle(String title) {
    _taskSelectionRevision++;
    if (title.trim().isEmpty) {
      title = '';
      _currentTask.value = null;
    }
    _currentTaskTitle.value = title;
    _sessionCompletedPomodoros.value = 0;
    _sessionCompletedBreaks.value = 0;
    _sessionTotalWorkTime.value = 0;
    
    // Actualizar el timer actual con la nueva tarea
    if (_currentTimer.value.type == PomodoroType.pomodoro) {
      _currentTimer.value = _currentTimer.value.copyWith(
        taskDescription: title.isNotEmpty ? title : null,
        completedPomodoros: 0,
        completedBreaks: 0,
      );
    }
  }

  // Resetear sesión actual
  void resetSession() {
    _taskSelectionRevision++;
    _sessionCompletedPomodoros.value = 0;
    _sessionCompletedBreaks.value = 0;
    _sessionTotalWorkTime.value = 0;
    _currentTaskTitle.value = '';
    _currentTask.value = null;
    stopTimer();
    _setupInitialTimer();
  }

  // Guardar tarea completada en la base de datos
  Future<void> completeCurrentTask() async {
    if (_currentTaskTitle.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Debes establecer un título para la tarea',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    if (_sessionCompletedPomodoros.value == 0) {
      Get.snackbar(
        'Error',
        'Debes completar al menos 1 pomodoro',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    try {
      // Si ya existe una tarea, actualizarla como completada
      if (_currentTask.value != null) {
        final completedTask = _currentTask.value!.copyWith(
          completedPomodoros: _sessionCompletedPomodoros.value,
          isCompleted: true,
          updatedAt: DateTime.now(),
        );

        await _databaseService.updateTask(
          completedTask.id!,
          completedTask.toMap(),
        );
      } else {
        // Si no existe, crear nueva tarea completada
        final task = Task(
          title: _currentTaskTitle.value,
          completedPomodoros: _sessionCompletedPomodoros.value,
          estimatedPomodoros: _sessionCompletedPomodoros.value,
          isCompleted: true,
        );

        await _databaseService.insertTask(task.toMap());
      }

      // Recargar lista de tareas
      await loadTasks();
      
      // Notificar al controlador de estadísticas para que recargue
      try {
        final statisticsController = Get.find<StatisticsController>();
        await statisticsController.loadStatistics();
        Get.log('📊 Estadísticas actualizadas después de completar tarea');
      } catch (e) {
        Get.log('⚠️ No se pudo actualizar estadísticas: $e');
      }

      Get.snackbar(
        '¡Tarea Completada!',
        '${_currentTaskTitle.value} - ${_sessionCompletedPomodoros.value} pomodoros',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
        duration: const Duration(seconds: 3),
        icon: Icon(
          Icons.check_circle,
          color: Get.theme.colorScheme.onPrimary,
        ),
      );

      // Resetear sesión después de guardar
      resetSession();
    } catch (e) {
      Get.log('Error al guardar tarea: $e');
      Get.snackbar(
        'Error',
        'No se pudo guardar la tarea',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  // Cargar tareas de la base de datos (reactivo)
  Future<void> loadTasks() async {
    try {
      final allTasksData = await _databaseService.getTasks();
      _tasks.value = allTasksData.map((map) => Task.fromMap(map)).toList();
      
      final completedTasksData = await _databaseService.getTasks(isCompleted: true);
      _completedTasks.value = completedTasksData.map((map) => Task.fromMap(map)).toList();
      
      Get.log('Tareas cargadas: ${_tasks.length} total, ${_completedTasks.length} completadas');
    } catch (e) {
      Get.log('Error al cargar tareas: $e');
    }
  }

  // Obtener tareas completadas (mantener por compatibilidad)
  Future<List<Task>> getCompletedTasks() async {
    await loadTasks(); // Recargar desde BD
    return _completedTasks;
  }

  // Obtener todas las tareas (mantener por compatibilidad)
  Future<List<Task>> getAllTasks() async {
    await loadTasks(); // Recargar desde BD
    return _tasks;
  }

  // Crear nueva tarea ANTES de iniciar el pomodoro
  Future<void> createTask(String title, {int estimatedPomodoros = 1}) async {
    if (title.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'El título de la tarea no puede estar vacío',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    try {
      final task = Task(
        title: title.trim(),
        estimatedPomodoros: estimatedPomodoros,
        completedPomodoros: 0,
        isCompleted: false,
      );

      final selectionRevision = _taskSelectionRevision;
      final taskId = await _databaseService.insertTask(task.toMap());
      // Conservar la tarea guardada sin reactivar una selección borrada/editada.
      if (selectionRevision != _taskSelectionRevision) {
        await loadTasks();
        return;
      }
      _taskSelectionRevision++;
      
      // Crear tarea con ID asignado
      final taskWithId = task.copyWith(id: taskId);
      
      // Establecer como tarea actual
      _currentTask.value = taskWithId;
      _currentTaskTitle.value = title;
      _sessionCompletedPomodoros.value = 0;
      _sessionCompletedBreaks.value = 0;
      _sessionTotalWorkTime.value = 0;

      // Actualizar lista reactiva
      await loadTasks();

      Get.snackbar(
        'Tarea Creada',
        'Puedes empezar a trabajar en: $title',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primaryContainer,
        colorText: Get.theme.colorScheme.onPrimaryContainer,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.log('Error al crear tarea: $e');
      Get.snackbar(
        'Error',
        'No se pudo crear la tarea',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  // Actualizar tarea existente en la base de datos
  Future<void> updateTaskInDatabase() async {
    if (_currentTask.value == null) return;

    try {
      final updatedTask = _currentTask.value!.copyWith(
        completedPomodoros: _sessionCompletedPomodoros.value,
        updatedAt: DateTime.now(),
      );

      await _databaseService.updateTask(
        updatedTask.id!,
        updatedTask.toMap(),
      );

      // El usuario puede haber desvinculado la tarea mientras se guardaba.
      if (_currentTask.value?.id == updatedTask.id) {
        _currentTask.value = updatedTask;
      }
      
      // Recargar lista
      await loadTasks();
    } catch (e) {
      Get.log('Error al actualizar tarea: $e');
    }
  }

  // Obtener historial de sesiones
  Future<List<PomodoroSession>> getSessionHistory({
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    try {
      final sessions = await _databaseService.getSessions(
        startDate: startDate,
        endDate: endDate,
        limit: limit,
      );
      
      return sessions.map((map) => PomodoroSession.fromMap(map)).toList();
    } catch (e) {
      Get.log('Error al obtener historial de sesiones: $e');
      return [];
    }
  }

  // Sincronizar con Firebase (temporalmente comentado)
  Future<void> syncWithFirebase() async {
    try {
      // await _firebaseService.syncUserSettings();
      Get.snackbar('Sincronización', 'Firebase temporalmente deshabilitado');
    } catch (e) {
      Get.log('Error al sincronizar con Firebase: $e');
    }
  }
}
