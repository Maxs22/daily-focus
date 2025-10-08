# Arquitectura de Daily Focus

## 📐 Patrón de Arquitectura: MVVM (Model-View-ViewModel)

La aplicación sigue el patrón **MVVM** utilizando **GetX** como framework de gestión de estado.

### Estructura de Carpetas

```
lib/
├── core/                           # Capa de núcleo/infraestructura
│   ├── services/                   # Servicios singleton (infraestructura)
│   │   ├── storage_service.dart    # Persistencia con GetStorage
│   │   ├── database_service.dart   # Persistencia con SQLite
│   │   ├── notification_service.dart
│   │   └── ads_service.dart
│   ├── theme/                      # Temas de la aplicación
│   └── constants/                  # Constantes globales
│
└── modules/                        # Módulos de funcionalidad
    ├── pomodoro/                   # Módulo Pomodoro
    │   ├── models/                 # MODEL - Entidades de negocio
    │   │   ├── pomodoro_timer.dart
    │   │   └── pomodoro_session.dart
    │   ├── controllers/            # VIEWMODEL - Lógica de presentación
    │   │   └── pomodoro_controller.dart
    │   └── views/                  # VIEW - UI Components
    │       ├── pomodoro_home_screen.dart
    │       └── widgets/
    │
    ├── statistics/                 # Módulo Estadísticas
    │   ├── controllers/            # VIEWMODEL
    │   │   └── statistics_controller.dart
    │   └── views/                  # VIEW
    │       └── statistics_screen.dart
    │
    └── settings/                   # Módulo Configuración
        ├── controllers/            # VIEWMODEL
        │   └── settings_controller.dart
        └── views/                  # VIEW
            ├── settings_screen.dart
            └── widgets/
```

---

## 🎯 Principios SOLID Aplicados

### 1. **S - Single Responsibility Principle (Responsabilidad Única)**

Cada clase tiene una única responsabilidad:

- **StorageService**: Solo gestiona preferencias con GetStorage
- **DatabaseService**: Solo gestiona SQLite
- **NotificationService**: Solo gestiona notificaciones locales
- **AdsService**: Solo gestiona anuncios de Google Ads
- **PomodoroController**: Solo gestiona la lógica del temporizador Pomodoro
- **SettingsController**: Solo gestiona la configuración de la app
- **StatisticsController**: Solo gestiona estadísticas y métricas

### 2. **O - Open/Closed Principle (Abierto/Cerrado)**

Las clases están abiertas para extensión pero cerradas para modificación:

```dart
// Ejemplo: AppTheme acepta cualquier color sin modificar su código
static ThemeData lightTheme(Color seedColor) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
    // ...
  );
}
```

### 3. **L - Liskov Substitution Principle (Sustitución de Liskov)**

Los controllers extienden `GetxController` y pueden ser sustituidos sin romper la funcionalidad:

```dart
class PomodoroController extends GetxController { }
class SettingsController extends GetxController { }
class StatisticsController extends GetxController { }
```

### 4. **I - Interface Segregation Principle (Segregación de Interfaces)**

Los servicios exponen solo los métodos necesarios:

```dart
// StorageService expone getters/setters específicos
int get pomodoroDuration;
set pomodoroDuration(int value);

// DatabaseService expone métodos específicos
Future<List<dynamic>> getSessionsBetween(DateTime start, DateTime end);
Future<int> insertSession(Map<String, dynamic> session);
```

### 5. **D - Dependency Inversion Principle (Inversión de Dependencias)**

Los módulos de alto nivel no dependen de módulos de bajo nivel. Ambos dependen de abstracciones:

```dart
class PomodoroController extends GetxController {
  // ✅ CORRECTO: Inyección de dependencias lazy
  StorageService get _storage => Get.find<StorageService>();
  NotificationService get _notificationService => Get.find<NotificationService>();
  DatabaseService get _databaseService => Get.find<DatabaseService>();
  
  // ❌ INCORRECTO (evitado):
  // final StorageService _storage = StorageService();
}
```

---

## 🏗️ Implementación de MVVM

### **MODEL (Modelo)**

Representa las entidades de negocio y lógica de dominio:

```dart
// Entidades puras sin dependencias de UI
class PomodoroSession {
  final int? id;
  final DateTime startTime;
  final int duration;
  final PomodoroType type;
  final String? taskDescription;
  // ...
}

class PomodoroTimer {
  final int remainingSeconds;
  final TimerState state;
  final PomodoroType type;
  // ...
}
```

### **VIEW (Vista)**

Componentes de UI que solo se encargan de mostrar datos:

```dart
class PomodoroHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PomodoroController>();
    
    return Scaffold(
      // ✅ Solo UI, no lógica de negocio
      body: Obx(() => PomodoroTimerWidget()),
    );
  }
}
```

**Principios de la Vista:**
- ✅ No contiene lógica de negocio
- ✅ Solo muestra datos del ViewModel
- ✅ Usa `Obx()` o `GetBuilder()` para reactividad
- ✅ Delega acciones al Controller

### **VIEWMODEL (ViewModel/Controller)**

Contiene la lógica de presentación y gestiona el estado:

```dart
class PomodoroController extends GetxController {
  // Estado observable
  final Rx<PomodoroTimer> _currentTimer = Rx<PomodoroTimer>(...);
  final RxInt _completedPomodorosToday = 0.obs;
  
  // Getters públicos (exponen estado)
  PomodoroTimer get currentTimer => _currentTimer.value;
  int get completedPomodorosToday => _completedPomodorosToday.value;
  
  // Métodos públicos (acciones)
  void startTimer() { /* ... */ }
  void pauseTimer() { /* ... */ }
  void resetTimer() { /* ... */ }
  
  // Métodos privados (lógica interna)
  void _tick() { /* ... */ }
  Future<void> _saveSession() { /* ... */ }
}
```

**Principios del ViewModel:**
- ✅ Contiene toda la lógica de presentación
- ✅ Expone estado observable (`Rx`, `RxInt`, `RxBool`, etc.)
- ✅ Se comunica con servicios (capa de datos)
- ✅ No tiene referencias a widgets de Flutter
- ✅ Notifica cambios automáticamente (`update()` para GetBuilder)

---

## 🔄 Flujo de Datos

### Flujo MVVM en Daily Focus:

```
┌─────────────┐
│    VIEW     │
│  (Screen)   │
└──────┬──────┘
       │ Lee estado con Obx/GetBuilder
       │ Ejecuta acciones
       ↓
┌──────────────┐
│  VIEWMODEL   │
│ (Controller) │
└──────┬───────┘
       │ Usa servicios
       │ Manipula modelos
       ↓
┌──────────────┐
│   SERVICE    │
│  (Storage)   │
└──────┬───────┘
       │ Persiste datos
       ↓
┌──────────────┐
│    MODEL     │
│  (Entities)  │
└──────────────┘
```

### Ejemplo Completo de Flujo:

**1. Usuario presiona botón de tema oscuro:**
```dart
// VIEW - settings_screen.dart
Switch(
  value: controller.isDarkMode,
  onChanged: controller.updateDarkMode,  // ← Acción delegada al Controller
)
```

**2. Controller procesa y actualiza estado:**
```dart
// VIEWMODEL - settings_controller.dart
void updateDarkMode(bool isDark) {
  _isDarkMode.value = isDark;           // ← Actualiza estado observable
  _storage.isDarkMode = isDark;         // ← Persiste en Storage Service
  update();                              // ← Notifica a GetBuilder
}
```

**3. Service persiste los datos:**
```dart
// SERVICE - storage_service.dart
set isDarkMode(bool value) => _storage.write('is_dark_mode', value);
```

**4. La vista se actualiza automáticamente:**
```dart
// VIEW - main.dart
GetBuilder<SettingsController>(
  builder: (controller) {
    return GetMaterialApp(
      themeMode: controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      // ← Se reconstruye automáticamente cuando se llama update()
    );
  },
)
```

---

## 🎨 Reactividad con GetX

### **Obx vs GetBuilder**

**Usa `Obx()` cuando:**
- Necesitas reactividad automática
- Accedes directamente a variables observables (.obs)
- Widget simple o lista de widgets

```dart
Obx(() => Text('${controller.pomodoroDuration} minutos'))
```

**Usa `GetBuilder()` cuando:**
- Tienes widgets complejos (GridView.builder, ListView.builder)
- Los callbacks causan problemas con Obx
- Quieres control manual con `update()`

```dart
GetBuilder<SettingsController>(
  builder: (controller) {
    return GridView.builder(
      itemBuilder: (context, index) {
        // Acceso a controller.themeColor funciona correctamente
      },
    );
  },
)
```

---

## 📊 Módulos Implementados

### **Módulo Pomodoro**
- ✅ Timer con estados (stopped, running, paused, completed)
- ✅ Tipos de sesión (pomodoro, receso corto, descanso largo)
- ✅ Asignación de tareas por sesión
- ✅ Guardado automático en SQLite
- ✅ Notificaciones al completar

### **Módulo Estadísticas**
- ✅ Resumen diario (pomodoros, tiempo, tareas, racha)
- ✅ Gráfico circular de distribución
- ✅ Lista de tareas con tiempo invertido
- ✅ Historial de sesiones recientes
- ✅ Cálculo de racha de días consecutivos

### **Módulo Configuración**
- ✅ Duraciones personalizables
- ✅ 15 temas de color disponibles
- ✅ Modo oscuro
- ✅ Configuración de sonidos
- ✅ Configuración de notificaciones
- ✅ Todo guardado en GetStorage

---

## 💾 Capa de Persistencia

### **GetStorage (Preferencias)**
Usado para configuraciones rápidas:
- Duraciones del timer
- Color del tema
- Modo oscuro
- Preferencias de notificaciones

### **SQLite (Base de Datos)**
Usado para datos estructurados:
- Sesiones Pomodoro completadas
- Tareas y descripciones
- Estadísticas diarias
- Historial completo

---

## 🔧 Servicios (Singleton Pattern)

Todos los servicios usan el patrón Singleton:

```dart
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();
  
  // Una única instancia en toda la app
}
```

Registrados en el contenedor de GetX:

```dart
Get.put(StorageService(), permanent: true);
Get.put(DatabaseService(), permanent: true);
Get.put(NotificationService(), permanent: true);
```

---

## ✨ Características Implementadas

### **Sistema de Temas Dinámico**
- 15 colores predefinidos
- Modo claro/oscuro
- Cambio en tiempo real
- Persiste entre sesiones

### **Sistema de Tareas**
- Dialog al iniciar Pomodoro
- Opción "Pomodoro común" o tarea específica
- Tracking de tiempo por tarea
- Métricas detalladas

### **Navegación Glassmorphism**
- Efecto de vidrio líquido (iOS-style)
- Animaciones suaves
- 3 pestañas: Pomodoro, Estadísticas, Ajustes

### **Sin Firebase - 100% Local**
- Todo guardado en el dispositivo
- No requiere conexión a internet
- Mayor privacidad para el usuario
- Mejor rendimiento

---

## 🎯 Mejores Prácticas Aplicadas

### ✅ **Código Limpio**
- Nombres descriptivos de variables y métodos
- Comentarios donde es necesario
- Separación de responsabilidades
- Código DRY (Don't Repeat Yourself)

### ✅ **Inyección de Dependencias**
```dart
// ✅ CORRECTO - Lazy injection
StorageService get _storage => Get.find<StorageService>();

// ❌ EVITAR - Acoplamiento directo
final StorageService _storage = StorageService();
```

### ✅ **Encapsulación**
```dart
// Variables privadas con _
final RxInt _pomodoroDuration = 25.obs;

// Getters públicos para acceso
int get pomodoroDuration => _pomodoroDuration.value;

// Métodos públicos para modificación
void updatePomodoroDuration(int value) {
  _pomodoroDuration.value = value;
  _storage.pomodoroDuration = value;
}
```

### ✅ **Reactividad Correcta**
```dart
// Estado observable
final Rx<PomodoroTimer> _currentTimer = ...obs;

// Vista observa cambios
Obx(() => Text(controller.currentTimer.formattedTime))
```

---

## 🧪 Testing Ready

La arquitectura está lista para testing:

```dart
// Ejemplo de test unitario (futuro)
test('updateThemeColor should update storage and notify listeners', () {
  final controller = SettingsController();
  controller.updateThemeColor('#2196F3');
  
  expect(controller.themeColor, '#2196F3');
  verify(mockStorage.write('theme_color', '#2196F3'));
});
```

---

## 📝 Convenciones de Código

### **Nomenclatura**
- Clases: `PascalCase` (ej: `PomodoroController`)
- Métodos públicos: `camelCase` (ej: `startTimer()`)
- Métodos privados: `_camelCase` (ej: `_tick()`)
- Variables privadas: `_camelCase` (ej: `_currentTimer`)
- Constantes: `camelCase` (ej: `defaultPomodoroTime`)

### **Organización de Archivos**
- Un widget/clase por archivo
- Nombre de archivo = nombre de clase en snake_case
- Widgets reutilizables en carpeta `widgets/`

---

## 🚀 Próximas Mejoras Sugeridas

1. **Repository Pattern**: Abstraer la capa de datos
2. **Use Cases**: Separar lógica de negocio compleja
3. **Testing**: Agregar tests unitarios e integración
4. **CI/CD**: Automatizar builds y deploys
5. **Analytics**: Agregar métricas de uso

---

## 📚 Recursos

- **GetX**: https://pub.dev/packages/get
- **MVVM Pattern**: https://www.geeksforgeeks.org/mvvm-model-view-viewmodel-architecture-pattern-in-android/
- **SOLID Principles**: https://www.freecodecamp.org/news/solid-principles-explained-in-plain-english/
- **Flutter Architecture**: https://docs.flutter.dev/development/data-and-backend/state-mgmt/options

---

Última actualización: Octubre 2025
Autor: MaxsDev

