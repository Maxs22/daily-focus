import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:liquid_glass_bottom_bar/liquid_glass_bottom_bar.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Core services
import 'core/services/storage_service.dart';
import 'core/services/database_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/sound_service.dart';
import 'core/services/ads_service.dart';
import 'core/theme/theme_controller.dart';

// Controllers
import 'modules/pomodoro/controllers/pomodoro_controller.dart';
import 'modules/settings/controllers/settings_controller.dart';

// Views
import 'modules/pomodoro/views/pomodoro_home_screen.dart';
import 'modules/pomodoro/views/onboarding_screen.dart';
import 'modules/statistics/views/statistics_screen.dart';
import 'modules/settings/views/settings_screen.dart';
import 'modules/interval/views/interval_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Cargar variables de entorno según el modo
  try {
    final envFile = kReleaseMode ? '.env.production' : '.env.development';
    await dotenv.load(fileName: envFile);
    print('✅ Variables de entorno cargadas desde: $envFile');
  } catch (e) {
    print('⚠️ No se pudo cargar .env, usando valores por defecto: $e');
  }
  
  // Inicializar timezone para notificaciones programadas
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('America/Mexico_City')); // Ajusta según tu zona horaria
  
  // Configurar orientación
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Inicializar servicios básicos
  await _initializeServices();
  
  runApp(const DailyFocusApp());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (Get.isRegistered<AdsService>()) Get.find<AdsService>().init();
  });
}

Future<void> _initializeServices() async {
  try {
    // Inicializar GetStorage
    await GetStorage.init();
    
    // Crear e inicializar servicios locales
    final storageService = StorageService();
    await storageService.init();
    Get.put(storageService, permanent: true);
    
    final databaseService = DatabaseService();
    await databaseService.database; // Inicializar base de datos
    Get.put(databaseService, permanent: true);
    
    final notificationService = NotificationService();
    await notificationService.init();
    Get.put(notificationService, permanent: true);

    // Inicializar servicio de sonido y vibración
    final soundService = SoundService();
    await soundService.init();
    Get.put(soundService, permanent: true);

    // Register only: consent and SDK work must not block the first frame.
    Get.put(AdsService(), permanent: true);

    // Registrar controladores
    Get.put(ThemeController(), permanent: true);
    Get.put(PomodoroController(), permanent: true);
    Get.put(SettingsController(), permanent: true);
    
    print('✅ Servicios inicializados correctamente');
  } catch (e) {
    print('❌ Error inicializando servicios: $e');
    // Continuar con la aplicación
  }
}

class DailyFocusApp extends StatelessWidget {
  const DailyFocusApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final storageService = Get.find<StorageService>();
    
    // Verificar si es el primer lanzamiento
    final isFirstLaunch = storageService.isFirstLaunch;
    
    return Obx(() => GetMaterialApp(
      title: 'Daily Focus',
      debugShowCheckedModeBanner: false,
      theme: themeController.lightTheme,
      darkTheme: themeController.darkTheme,
      themeMode: themeController.themeMode,
      home: isFirstLaunch ? const OnboardingScreen() : const MainNavigationScreen(),
      defaultTransition: Transition.fade,
      transitionDuration: const Duration(milliseconds: 300),
    ));
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AdsService>()) {
      Get.find<AdsService>().setVisibleTab(_currentIndex);
    }
  }

  final List<Widget> _screens = [
    const PomodoroHomeScreen(),
    const StatisticsScreen(),
    IntervalHomeScreen(),
    const SettingsScreen(),
  ];

  @override
  void dispose() {
    if (Get.isRegistered<AdsService>()) {
      Get.find<AdsService>().setVisibleTab(null);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Necesario para el efecto glassmorphism
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: LiquidGlassBottomBar(
        items: const [
          LiquidGlassBottomBarItem(
            icon: Iconsax.timer_1_copy,
            activeIcon: Iconsax.timer_1_copy,
            label: 'Pomodoro',
          ),
          LiquidGlassBottomBarItem(
            icon: Iconsax.chart_copy,
            activeIcon: Iconsax.chart_copy,
            label: 'Estadísticas',
          ),
          LiquidGlassBottomBarItem(
            icon: Iconsax.flash_1_copy,
            activeIcon: Iconsax.flash_1_copy,
            label: 'Intervalos',
          ),
          LiquidGlassBottomBarItem(
            icon: Iconsax.setting_2_copy,
            activeIcon: Iconsax.setting_2_copy,
            label: 'Ajustes',
          ),
        ],
        currentIndex: _currentIndex,
        onTap: (index) {
          if (Get.isRegistered<AdsService>()) {
            Get.find<AdsService>().setVisibleTab(index);
          }
          setState(() {
            _currentIndex = index;
          });
        },
        activeColor: Theme.of(context).colorScheme.primary,
        barBlurSigma: 16,
        activeBlurSigma: 24,
        height: 74,
      ),
    );
  }
}