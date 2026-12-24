# Daily Focus - Aplicación Pomodoro

Una aplicación de productividad profesional que implementa la técnica Pomodoro para mejorar tu enfoque y productividad diaria.

## 🚀 Características

- **Timer Pomodoro**: Timer configurable de 25 minutos con descansos cortos y largos
- **Modo Intervalos**: Entrenamiento por intervalos (Tabata, HIIT) con ejercicios seleccionables, avisos sonoros y opción de ocultar los ejercicios
- **Arquitectura MVVM**: Implementada con GetX para gestión de estado eficiente
- **Almacenamiento Local**: GetStorage para configuración y SQLite para historial
- **Sincronización**: Firebase para sincronizar datos entre dispositivos
- **Notificaciones**: Sistema completo de notificaciones locales
- **Temas Personalizables**: Múltiples colores y modo oscuro
- **Anuncios Discretos**: Banner ads integrados sin molestar al usuario
- **Configuración Avanzada**: Ajustes completos de duraciones, sonidos y preferencias

## 🛠️ Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo multiplataforma
- **GetX**: Gestión de estado y navegación
- **GetStorage**: Almacenamiento local de configuración
- **SQLite**: Base de datos local para historial de sesiones
- **Firebase**: Autenticación y sincronización en la nube
- **Firebase Firestore**: Base de datos en la nube
- **Flutter Local Notifications**: Notificaciones locales
- **Google Mobile Ads**: Monetización con anuncios
- **Google Fonts**: Tipografías personalizadas

## 📱 Pantallas Principales

### Pantalla Principal (Pomodoro)
- Timer circular con progreso visual
- Controles de inicio, pausa y detención
- Selector de tipo de timer (Pomodoro, Receso, Descanso)
- Progreso hacia meta diaria
- Estadísticas de sesión actual

### Pantalla de Intervalos
- Rutinas listas (Tabata piernas, Cuerpo completo, Core) con un toque
- **Armar rutina**: elegir ejercicios de la biblioteca propia, trabajo, descanso, rondas y preparación
- Interruptor **Mostrar ejercicios**: apagado, funciona como un temporizador de intervalos puro
- Durante el entrenamiento: ejercicio actual con animación de dos poses y "Sigue: ..."
- Avisos: cuenta regresiva 3-2-1, inicio de trabajo, inicio de descanso y fin; respetan los ajustes de sonido y vibración
- Las rutinas propias se guardan en el dispositivo
- Limitación actual: el temporizador no tiene servicio en segundo plano; mantener la app abierta durante el entrenamiento

### Pantalla de Configuración
- **Duraciones**: Configuración de tiempos para Pomodoro, recesos y descansos
- **Temas de Color**: 15 colores personalizables
- **Sonidos**: Temas de sonido para notificaciones y alarmas
- **Otros Ajustes**: Vibración, auto-inicio, notificaciones, mantener pantalla encendida

## 🏗️ Arquitectura

La aplicación sigue una arquitectura MVVM modular:

```
lib/
├── core/
│   ├── constants/          # Constantes de la aplicación
│   ├── services/           # Servicios principales
│   ├── theme/             # Temas de la aplicación
│   └── utils/             # Utilidades comunes
├── modules/
│   ├── pomodoro/
│   │   ├── controllers/   # Controladores GetX
│   │   ├── models/        # Modelos de datos
│   │   └── views/         # Pantallas y widgets
│   └── settings/
│       ├── controllers/   # Controladores de configuración
│       ├── models/        # Modelos de configuración
│       └── views/         # Pantallas de configuración
└── main.dart             # Punto de entrada
```

## 🔧 Configuración

### 1. Configuración de Firebase

1. Crea un proyecto en [Firebase Console](https://console.firebase.google.com/)
2. Habilita Authentication (modo anónimo)
3. Habilita Firestore Database
4. Descarga los archivos de configuración:
   - `google-services.json` para Android
   - `GoogleService-Info.plist` para iOS
5. Actualiza `firebase_options.dart` con tus credenciales

### 2. Configuración de Anuncios

1. Crea una cuenta en [Google AdMob](https://admob.google.com/)
2. Crea una aplicación y obtén los IDs de unidades de anuncios
3. Actualiza los IDs en `app_constants.dart`:
   ```dart
   static const String bannerAdUnitIdAndroid = 'tu-id-android';
   static const String bannerAdUnitIdIOS = 'tu-id-ios';
   ```

### 3. Configuración de Notificaciones

Para Android, agrega en `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
```

## 🚀 Instalación

1. **Clona el repositorio**:
   ```bash
   git clone https://github.com/tu-usuario/daily_focus.git
   cd daily_focus
   ```

2. **Instala las dependencias**:
   ```bash
   flutter pub get
   ```

3. **Configura Firebase**:
   - Sigue los pasos de configuración de Firebase
   - Actualiza `firebase_options.dart`

4. **Ejecuta la aplicación**:
   ```bash
   flutter run
   ```

## 📦 Dependencias Principales

```yaml
dependencies:
  flutter:
    sdk: flutter
  get: ^4.6.6                    # Gestión de estado
  sqflite: ^2.3.2               # Base de datos local
  get_storage: ^2.1.1           # Almacenamiento local
  flutter_local_notifications: ^19.4.2  # Notificaciones
  firebase_core: ^3.6.0         # Firebase core
  firebase_auth: ^5.3.1         # Autenticación
  cloud_firestore: ^5.4.3       # Base de datos en la nube
  google_mobile_ads: ^6.0.0     # Anuncios
  google_fonts: ^6.2.1          # Tipografías
  intl: ^0.19.0                 # Internacionalización
```

## 🎨 Personalización

### Colores del Tema
La aplicación incluye 15 colores predefinidos que puedes personalizar en `app_constants.dart`:

```dart
static const List<String> themeColors = [
  '#4CAF50', // Verde
  '#2196F3', // Azul
  '#FF9800', // Naranja
  // ... más colores
];
```

### Sonidos
Puedes agregar nuevos temas de sonido modificando `app_constants.dart`:

```dart
static const List<String> soundThemes = [
  'classic',
  'nature',
  'digital',
  'minimal',
];
```

## 📊 Funcionalidades Avanzadas

### Sincronización en la Nube
- Autenticación anónima automática
- Sincronización de configuración entre dispositivos
- Historial de sesiones en la nube
- Estadísticas globales del usuario

### Sistema de Notificaciones
- Notificaciones cuando completa un Pomodoro
- Notificaciones cuando termina un descanso
- Notificación al alcanzar la meta diaria
- Recordatorios de descanso personalizables

### Anuncios Discretos
Hay banners arriba en Pomodoro y en Estadísticas (arriba y al final). Además, el modo Intervalos muestra un anuncio de pantalla completa al confirmar la selección de ejercicios (no al tocar Comenzar ni durante el entrenamiento), como máximo una vez cada 2 rutinas y con 3 minutos de separación; nunca en la primera sesión. Los IDs de producción se leen de `ADMOB_INTERSTITIAL_ANDROID` y `ADMOB_REWARDED_ANDROID` en `.env.production`; si faltan, esos anuncios quedan desactivados.

- Banner ads en la parte superior e inferior
- No interrumpen la experiencia del usuario
- Configurables por el usuario
- Optimizados para monetización

## 🧪 Testing

Para ejecutar las pruebas:

```bash
flutter test
```

## 📱 Plataformas Soportadas

- ✅ Android
- ✅ iOS
- ✅ Web (básico)

## 🤝 Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👨‍💻 Desarrollador

Desarrollado por **MaxsDev** - Especializado en aplicaciones de productividad y herramientas de desarrollo.

## 📞 Soporte

Si tienes problemas o sugerencias, por favor:
1. Abre un issue en GitHub
2. Contacta al desarrollador
3. Revisa la documentación

---

¡Gracias por usar Daily Focus! 🍅✨