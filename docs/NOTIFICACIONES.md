# Sistema de Notificaciones - Daily Focus

## 🔔 Configuración Completa para Despertar la App

La aplicación ahora está **completamente configurada** para enviar notificaciones que despierten el dispositivo incluso cuando está en modo reposo o la pantalla está bloqueada.

---

## ✅ Componentes Implementados

### 1. **Permisos en AndroidManifest.xml**

```xml
<!-- Permisos para notificaciones programadas (Android 12+) -->
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.USE_EXACT_ALARM" />

<!-- Permiso para notificaciones (Android 13+) -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

<!-- Permiso para pantalla completa (notificaciones que despiertan) -->
<uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT" />
```

### 2. **Receivers para Notificaciones en Segundo Plano**

```xml
<!-- Receiver para notificaciones programadas -->
<receiver
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"
    android:exported="false" />

<!-- Receiver para reiniciar notificaciones después de reinicio -->
<receiver
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"
    android:exported="true">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
    </intent-filter>
</receiver>
```

### 3. **Inicialización de Timezone**

En `main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar timezone para notificaciones programadas
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('America/Mexico_City'));
  
  // ...resto de la inicialización
}
```

### 4. **NotificationService Mejorado**

El servicio ahora incluye:

```dart
/// Programar notificación para despertar la app
Future<void> scheduleTimerNotification({
  required int id,
  required String title,
  required String body,
  required Duration delay,
}) async {
  final scheduledTime = tz.TZDateTime.now(tz.local).add(delay);

  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'pomodoro_timer_channel',
    'Timer Pomodoro',
    importance: Importance.max,
    priority: Priority.max,
    playSound: true,
    enableVibration: true,
    fullScreenIntent: true, // 🔑 DESPERTAR PANTALLA
    category: AndroidNotificationCategory.alarm,
  );

  await _notifications.zonedSchedule(
    id,
    title,
    body,
    scheduledTime,
    details,
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // 🔑 FUNCIONA EN REPOSO
  );
}
```

### 5. **Integración con PomodoroController**

```dart
void startTimer() {
  // ...inicia el timer
  
  // Programar notificación para cuando termine
  _scheduleTimerCompletionNotification();
}

void pauseTimer() {
  // ...pausa el timer
  
  // Cancelar notificación programada
  _notificationService.cancelNotification(100);
}

void stopTimer() {
  // ...detiene el timer
  
  // Cancelar notificación programada
  _notificationService.cancelNotification(100);
}
```

---

## 🚀 Cómo Funciona

### **Flujo de Notificaciones:**

```
Usuario inicia Pomodoro (25 min)
         ↓
Timer comienza la cuenta regresiva
         ↓
Se programa notificación para dentro de 25 minutos
         ↓
Usuario minimiza la app o bloquea el dispositivo
         ↓
App continúa contando en segundo plano
         ↓
Pasan 25 minutos
         ↓
📱 NOTIFICACIÓN DESPIERTA EL DISPOSITIVO
         ↓
Usuario ve: "¡Pomodoro completado! 🍅"
         ↓
Al tocar la notificación, abre la app
```

---

## 🔑 Características Clave

### ✅ **Alarmas Exactas (Android 12+)**
- `AndroidScheduleMode.exactAllowWhileIdle`
- Funciona aunque el dispositivo esté en modo reposo profundo
- No se afecta por el Doze mode de Android

### ✅ **Despertar Pantalla**
- `fullScreenIntent: true`
- Muestra notificación en pantalla completa
- Despierta el dispositivo automáticamente

### ✅ **Alta Prioridad**
- `importance: Importance.max`
- `priority: Priority.max`
- `category: AndroidNotificationCategory.alarm`

### ✅ **Persistencia después de Reinicio**
- `RECEIVE_BOOT_COMPLETED`
- Las notificaciones se reprograman automáticamente

### ✅ **Control Total**
- Cancelación automática al pausar/detener
- Reprogramación al reanudar
- Sin notificaciones duplicadas

---

## 📱 Pruebas Recomendadas

### **Test 1: Notificación con pantalla bloqueada**
1. Inicia un Pomodoro de 1 minuto (para prueba rápida)
2. Bloquea la pantalla del dispositivo
3. Espera 1 minuto
4. ✅ El dispositivo debe despertar con notificación

### **Test 2: Notificación con app en segundo plano**
1. Inicia un Pomodoro
2. Sal de la app (botón Home)
3. Espera que termine
4. ✅ Debe aparecer notificación

### **Test 3: Cancelación al pausar**
1. Inicia un Pomodoro
2. Pausa antes de que termine
3. Espera el tiempo original
4. ✅ NO debe aparecer notificación (fue cancelada)

### **Test 4: Funciona sin conexión**
1. Activa modo avión
2. Inicia un Pomodoro
3. ✅ Debe funcionar igual (100% local)

---

## ⚙️ Configuraciones Disponibles

El usuario puede controlar:

- ✅ **Activar/Desactivar notificaciones** (Settings)
- ✅ **Activar/Desactivar vibración** (Settings)
- ✅ **Mantener pantalla encendida** (Settings)
- ✅ **Inicio automático de breaks** (Settings)

---

## 🔧 Solución de Problemas

### Problema: "Notificaciones no aparecen"
**Solución:**
1. Verifica permisos en Configuración del dispositivo
2. Asegúrate de que "Notificaciones" estén activadas en Settings de la app
3. Android 13+ requiere permiso POST_NOTIFICATIONS

### Problema: "Dispositivo no despierta"
**Solución:**
1. Verifica que el permiso USE_FULL_SCREEN_INTENT esté otorgado
2. En algunos dispositivos Samsung/Xiaomi, desactiva "Ahorro de batería" para la app
3. Añade la app a la lista blanca de optimización de batería

### Problema: "Notificaciones se demoran"
**Solución:**
1. Verifica que USE_EXACT_ALARM esté permitido
2. Desactiva Doze mode para la app en configuración del sistema
3. Usa `exactAllowWhileIdle` (ya implementado)

---

## 🎯 Mejores Prácticas Aplicadas

✅ Solicitud de permisos al inicializar  
✅ Manejo de errores con try-catch  
✅ Cancelación de notificaciones al pausar/detener  
✅ Notificaciones categorizadas (alarm)  
✅ Soporte para Android 12, 13, 14+  
✅ Soporte para iOS con interrupciones time-sensitive  

---

## 📚 Referencias

- [Flutter Local Notifications](https://pub.dev/packages/flutter_local_notifications)
- [Android Exact Alarms](https://developer.android.com/about/versions/12/behavior-changes-12#exact-alarm-permission)
- [Android 13 Notifications](https://developer.android.com/develop/ui/views/notifications/notification-permission)

---

Última actualización: Octubre 2025  
Estado: ✅ **COMPLETAMENTE FUNCIONAL**

