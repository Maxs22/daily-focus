# 📋 Checklist para Publicar en Google Play Store

## ✅ Configuración Técnica (COMPLETADO)

- [x] Keystore de producción creado
- [x] Ofuscación ProGuard configurada
- [x] Firma de app configurada
- [x] Build scripts listos
- [x] .gitignore configurado
- [x] Package ID único: `com.dailyfocus.app.daily_focus`
- [x] AdMob ID configurado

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

Google requiere una URL con tu política de privacidad si:
- Solicitas permisos sensibles ✅ (tienes varios)
- Usas anuncios ✅ (AdMob)
- Recopilas datos de usuario ✅ (estadísticas locales)

**Opciones:**
1. Crear página web con la política
2. Usar GitHub Pages (gratis)
3. Usar generadores: [Privacy Policy Generator](https://www.privacypolicygenerator.info/)

**Tu app usa:**
- Notificaciones
- Almacenamiento local
- AdMob (recopila datos de publicidad)
- Permisos de alarmas, vibraciones, etc.

**Ubicación sugerida:**
- `docs/privacy-policy.md` → convertir a HTML
- Subir a: GitHub Pages, tu sitio web, Google Sites, etc.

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

Todos tus datos se almacenan localmente en tu dispositivo. No vendemos ni compartimos tu información personal.

💬 Contáctanos

¿Preguntas o sugerencias? Nos encantaría escucharte.
Email: [tu-email@ejemplo.com]

Descarga Daily Focus ahora y comienza a trabajar de forma más inteligente, no más dura.

#Pomodoro #Productividad #TimeManagement #Focus
```

---

### 6. 📱 INFORMACIÓN DE LA APLICACIÓN

**Categoría sugerida:** Productividad

**Clasificación de contenido:**
- Público: Todas las edades
- Sin violencia, sin contenido para adultos

**Precio:** Gratis (con anuncios)

---

### 7. 🧪 TESTING

Antes de publicar, probar en:
- [ ] Dispositivo físico real
- [ ] Android 8+ (mínimo soportado)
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

Esto genera: `build/app/outputs/bundle/release/app-release.aab`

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
2. Probar la app durante al menos 14 días
3. Corregir bugs encontrados

### Paso 7: Producción

1. Crear versión de producción
2. Elegir países/regiones
3. Enviar a revisión
4. Esperar aprobación (1-7 días)

---

## ⏱️ TIEMPO ESTIMADO

- ✅ Configuración técnica: **COMPLETADO**
- ⏳ Crear iconos: **30 minutos**
- ⏳ Tomar screenshots: **1 hora**
- ⏳ Escribir textos: **1 hora**
- ⏳ Política de privacidad: **1-2 horas**
- ⏳ Configurar Play Console: **2 horas**
- ⏳ Testing y correcciones: **1-2 días**
- ⏳ Revisión de Google: **1-7 días**

**TOTAL: ~1 semana**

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
1. ✅ Configurar nombre de app más amigable
2. ✅ Generar iconos del launcher
3. ✅ Crear política de privacidad
4. ✅ Tomar screenshots

### Media Prioridad (Antes de Publicar):
5. ✅ Escribir descripciones
6. ✅ Testing exhaustivo
7. ✅ Crear cuenta Play Console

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
