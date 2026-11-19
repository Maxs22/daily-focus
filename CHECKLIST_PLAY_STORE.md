# 📋 Checklist para Publicar en Google Play Store

## Estado: preparación pendiente, no autorización para publicar

Solo se realizó revisión estática: no se ejecutaron tests, análisis, scripts ni builds.
La lista de bloqueo y verificación manual está en [docs/play-console-release.md](docs/play-console-release.md).

- [x] Ofuscación ProGuard configurada en Gradle (sin verificar el artefacto)
- [x] Release exige firma propia sin fallback a debug; debug no exige credenciales release
- [x] Script conserva `-type apk|appbundle|both`, `-clean` y `-analyze` (solo tamaño del APK)
- [ ] Validar firma, certificado de carga y versión contra la aplicación existente en Play
- [ ] Verificar el SDK efectivo y requisitos vigentes de Google Play
- [ ] Resolver consentimiento/publicidad y completar declaraciones manuales de Console
- [ ] Publicar política revisada y comprobar URL/contacto reales
- [ ] Verificar artefacto y comportamiento en dispositivo cuando se autorice

Application ID configurado: `com.dailyfocus.app.daily_focus`. Su coincidencia con la app
existente y la configuración efectiva de AdMob deben comprobarse antes de subir.

---

## ⚠️ PENDIENTES CRÍTICOS

### 1. 🎨 ICONOS Y ASSETS (CRÍTICO)

#### Icono del Launcher
Actualmente: `android:icon="@mipmap/ic_launcher"` (icono por defecto)

**Necesitas crear:**
- ✅ Ya tienes: `assets/images/daily-focus.png`
- ❌ Falta: Iconos adaptivos para Android

**Herramienta recomendada:** [Icon Kitchen](https://icon.kitchen/) o Flutter Launcher Icons

**Tamaños necesarios:**
- mipmap-mdpi: 48x48 px
- mipmap-hdpi: 72x72 px  
- mipmap-xhdpi: 96x96 px
- mipmap-xxhdpi: 144x144 px
- mipmap-xxxhdpi: 192x192 px
- Feature Graphic: 1024x500 px (para Play Store)

#### Comando para generar automáticamente:
```yaml
# Agregar a pubspec.yaml:
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  android: true
  ios: false
  image_path: "assets/images/daily-focus.png"
  adaptive_icon_foreground: "assets/images/daily-focus.png"
  adaptive_icon_background: "#1A1A1A"
```

Luego ejecutar:
```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

---

### 2. 📸 SCREENSHOTS (CRÍTICO)

**Google Play Store requiere:**
- Mínimo 2 screenshots (máximo 8)
- Resolución recomendada: 1080 x 1920 px o 1080 x 2340 px
- Formato: PNG o JPG (24 bits, sin alpha)

**Screenshots sugeridos para Daily Focus:**
1. Pantalla principal con timer
2. Vista de estadísticas/progreso
3. Configuración/ajustes
4. Onboarding o tutorial
5. Lista de tareas completadas

**Cómo obtenerlos:**
- Usa un emulador o dispositivo físico
- Captura con las funcionalidades principales
- Edita con texto descriptivo (opcional pero recomendado)

---

### 3. 📝 NOMBRE DE LA APP (IMPORTANTE)

**Actual:** `android:label="daily_focus"`

**Recomendación:** Cambiar a un nombre más amigable:
- "Daily Focus"
- "Daily Focus - Pomodoro Timer"
- "Focus Daily - Productivity"

**Modificar en:**
- `android/app/src/main/AndroidManifest.xml` línea 30

---

### 4. 🔒 POLÍTICA DE PRIVACIDAD (OBLIGATORIO)

**Fuente revisada:** `index.html` (español). Publicarla no se ha verificado.

- [ ] Publicar la página con fecha de vigencia y contacto público real; comprobar acceso sin login.
- [ ] Usar la misma URL pública en Console y donde corresponda dentro de la app.
- [ ] No declarar «sin recopilación» por almacenar sesiones localmente: AdMob puede transmitir datos a Google.
- [ ] Revisar Data safety con la versión/configuración efectiva del SDK; no copiar respuestas genéricas.
- [ ] Resolver el flujo de consentimiento ausente y el público/regiones antes de publicar.

SQLite/GetStorage no tienen cifrado propio implementado. No hay sincronización Firebase,
exportación de estadísticas ni borrado integral desde la interfaz. Restablecer configuración
no borra las sesiones. No hay exclusión de anuncios personalizados conectada a la interfaz.

---

### 5. 📄 TEXTOS DE MARKETING

**Descripción corta (80 caracteres máx):**
```
Mejora tu productividad con la técnica Pomodoro. Timer, estadísticas y más.
```

**Descripción completa (4000 caracteres máx):**
```
🍅 Daily Focus - Tu Compañero de Productividad

Transforma tu forma de trabajar con la técnica Pomodoro, el método probado por millones de profesionales en todo el mundo.

✨ CARACTERÍSTICAS PRINCIPALES:

⏱️ Timer Pomodoro Personalizable
• Sesiones de trabajo de 25 minutos (configurable)
• Descansos cortos y largos automáticos
• Notificaciones al completar cada sesión
• Continúa funcionando en segundo plano

📊 Estadísticas Detalladas
• Seguimiento diario, semanal y mensual
• Visualiza tu progreso con gráficos
• Establece metas diarias
• Historial completo de sesiones

✅ Gestión de Tareas
• Asigna pomodoros a tareas específicas
• Marca tareas como completadas
• Estima tiempo necesario por tarea

🎨 Diseño Moderno y Minimalista
• Interfaz limpia y fácil de usar
• Modo oscuro/claro
• Animaciones suaves
• Experiencia fluida

🔔 Notificaciones Inteligentes
• Alertas al completar pomodoros
• Recordatorios de descansos
• Funciona aunque cierres la app

🎯 ¿Por qué la Técnica Pomodoro?

La técnica Pomodoro te ayuda a:
• Mantener el enfoque en una tarea
• Evitar distracciones y procrastinación
• Tomar descansos regulares
• Mejorar la gestión del tiempo
• Aumentar tu productividad

📱 Perfecto Para:
• Estudiantes
• Desarrolladores
• Diseñadores
• Escritores
• Freelancers
• Cualquier profesional que busque mejorar su productividad

🆓 GRATIS Y SIN SUSCRIPCIONES

Daily Focus es completamente gratuito. Mejora tu productividad sin barreras.

📝 Tu Privacidad Es Importante

Las sesiones, tareas y preferencias se guardan localmente. La app incluye publicidad de Google AdMob, que puede transmitir datos a Google. Consulta la política de privacidad publicada para más información.

💬 Contáctanos

¿Preguntas o sugerencias? Nos encantaría escucharte.
Email: [tu-email@ejemplo.com]

Descarga Daily Focus ahora y comienza a trabajar de forma más inteligente, no más dura.

#Pomodoro #Productividad #TimeManagement #Focus
```

---

### 6. 📱 INFORMACIÓN DE LA APLICACIÓN

**Categoría sugerida:** Productividad

**Clasificación de contenido y público:** pendientes de evaluación humana.
No seleccionar «todas las edades» ni respuestas del cuestionario sin revisar anuncios,
público objetivo, regiones y requisitos de consentimiento. Ver la guía de lanzamiento.

**Precio:** Gratis (con anuncios)

---

### 7. 🧪 TESTING

Antes de publicar, probar en:
- [ ] Dispositivo físico real
- [ ] Versión mínima Android efectiva de la build (no asumir Android 8+)
- [ ] Diferentes tamaños de pantalla
- [ ] Modo oscuro y claro
- [ ] Notificaciones funcionan
- [ ] Timer continúa en background
- [ ] Base de datos guarda correctamente
- [ ] Anuncios se muestran (si aplica)

---

### 8. 💰 CUENTA DE DESARROLLADOR

**Requerido:**
- Cuenta de Google Play Console
- Pago único: $25 USD
- Link: https://play.google.com/console/signup

---

## 🚀 PASOS PARA PUBLICAR

### Paso 1: Compilar App Bundle

```powershell
cd C:\Users\Maxim\Desktop\MaxsDev\daily_focus
.\scripts\build_release.ps1
```

Solo cuando se autorice compilar y el comando termine correctamente, la salida esperada es
`build/app/outputs/bundle/release/app-release.aab`. No se ha generado en esta revisión.

El script rechaza la ausencia de `android/key.properties` antes de ejecutar herramientas.
Gradle valida propiedades no vacías y existencia del keystore antes de `clean`/`pub get`;
requiere un entorno Java/Android/Flutter ya configurado. La validez de contraseñas y
certificado se verifica al firmar, no con la comprobación de presencia.
Los fallos nativos detienen el script con salida 1, sin anunciar éxito ni usar un AAB anterior.
`-analyze` solo añade `--analyze-size` al APK; no ejecuta `flutter analyze`.

### Paso 2: Crear App en Play Console

1. Ve a [Google Play Console](https://play.google.com/console)
2. Click en "Crear aplicación"
3. Completa información básica:
   - Nombre: Daily Focus
   - Idioma predeterminado: Español
   - Tipo: Aplicación
   - Gratis o de pago: Gratis

### Paso 3: Completar Ficha de la Tienda

**Detalles principales:**
- Nombre de la app
- Descripción corta
- Descripción completa
- Iconos y gráficos
- Screenshots (mínimo 2)

**Categorización:**
- Categoría: Productividad
- Etiquetas

**Información de contacto:**
- Email
- Sitio web (opcional)
- Política de privacidad (OBLIGATORIO)

### Paso 4: Configurar Contenido

- Clasificación de contenido (cuestionario)
- Público objetivo
- Declaración de privacidad

### Paso 5: Subir App Bundle

1. Testing interno → Crear versión
2. Subir archivo .aab
3. Agregar notas de la versión
4. Guardar y revisar

### Paso 6: Testing

1. Testing interno: invitar testers
2. Comprobar en Console los requisitos de pruebas aplicables a esta cuenta; no asumir un plazo universal
3. Corregir bugs encontrados

### Paso 7: Producción

1. Crear versión de producción
2. Elegir países/regiones
3. Enviar a revisión
4. Esperar la decisión de Google; no hay plazo de aprobación garantizado

---

## Bloqueo de publicación

No hay fecha de lanzamiento comprometida ni preparación técnica certificada.
Resolver los pendientes de [la guía de lanzamiento](docs/play-console-release.md),
incluida la revisión de documentación de firma expuesta, antes de una subida manual.

---

## 📞 INFORMACIÓN DE CONTACTO NECESARIA

Para la ficha de la tienda, necesitarás:
- [ ] Email de contacto público
- [ ] Sitio web (opcional pero recomendado)
- [ ] URL de política de privacidad
- [ ] Dirección física (solo visible para Google)

---

## 🎯 PRIORIDAD DE TAREAS

### Alta Prioridad (Hacer Ahora):
1. [ ] Revisar nombre de app
2. [ ] Verificar iconos del launcher
3. [ ] Publicar y verificar política de privacidad
4. [ ] Tomar screenshots reales

### Media Prioridad (Antes de Publicar):
5. [ ] Revisar descripciones contra funciones reales (borrador, no listo para copiar)
6. [ ] Verificación funcional pendiente de autorización
7. [ ] Confirmar acceso y requisitos de la cuenta Play Console

### Baja Prioridad (Post-Lanzamiento):
8. ⏳ Feature graphic profesional
9. ⏳ Video promocional
10. ⏳ Sitio web dedicado

---

## 📚 RECURSOS ÚTILES

- [Play Console](https://play.google.com/console)
- [Políticas de Google Play](https://play.google.com/about/developer-content-policy/)
- [Generador de Política de Privacidad](https://www.privacypolicygenerator.info/)
- [Icon Kitchen](https://icon.kitchen/)
- [Screenshot Maker](https://screenshots.pro/)

---

**¿Necesitas ayuda con algún paso específico? ¡Dímelo y te asisto!**
