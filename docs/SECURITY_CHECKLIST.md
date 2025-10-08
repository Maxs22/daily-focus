# ✅ Checklist de Seguridad para Producción

## 🔒 Configuración Actual

### ✅ Ofuscación
- [x] ProGuard habilitado en release builds
- [x] Reglas de ProGuard configuradas (`android/app/proguard-rules.pro`)
- [x] Ofuscación de código: `isMinifyEnabled = true`
- [x] Reducción de recursos: `isShrinkResources = true`
- [x] Optimización: ProGuard optimize

### ✅ Protección de Archivos Sensibles (.gitignore)
- [x] `android/key.properties` - Configuración de firma
- [x] `android/*.jks` - Keystores
- [x] `android/*.keystore` - Keystores alternativos
- [x] `.env*` - Variables de entorno
- [x] `google-services.json` - Configuración Firebase
- [x] ProGuard mapping files

### ✅ Configuración de Build
- [x] Build types separados (debug/release)
- [x] Application ID suffix para debug (`.debug`)
- [x] Firma con keystore release (si existe)
- [x] Fallback a debug keystore para desarrollo
- [x] MultidexEnabled activado

### 📱 Permisos Android
Configurados en `AndroidManifest.xml`:
- [x] INTERNET - Para anuncios y sincronización
- [x] VIBRATE - Para feedback táctil
- [x] WAKE_LOCK - Para notificaciones
- [x] POST_NOTIFICATIONS - Android 13+
- [x] SCHEDULE_EXACT_ALARM - Para timers precisos
- [x] USE_FULL_SCREEN_INTENT - Notificaciones que despiertan
- [x] FOREGROUND_SERVICE - Para timer en background

## 🚨 Antes de Publicar

### 1. Configuración de Firma

**CRÍTICO:** Debes crear tu keystore para producción:

```bash
keytool -genkey -v -keystore upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Luego:
1. Mueve `upload-keystore.jks` a `android/`
2. Crea `android/key.properties` con tus credenciales
3. **NUNCA** subas estos archivos a Git

### 2. IDs de AdMob

**Actual en AndroidManifest.xml:**
```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-9060321586438242~1420669787"/>
```

**Verifica que:**
- [ ] Este ID es correcto y pertenece a tu cuenta
- [ ] No es un ID de prueba
- [ ] Los IDs de anuncios en el código también son reales

### 3. Firebase (si aplica)

Si usas Firebase:
- [ ] `google-services.json` con las credenciales correctas
- [ ] Firebase project configurado correctamente
- [ ] Reglas de seguridad de Firestore revisadas

### 4. Version Code & Name

En `pubspec.yaml`:
```yaml
version: 1.0.0+1  # nombre+code
```

Antes de cada release:
- [ ] Incrementar version code (el número después del +)
- [ ] Actualizar version name si es necesario

### 5. Información de la App

Verifica en `AndroidManifest.xml`:
- [ ] `android:label` es el nombre correcto
- [ ] `android:icon` apunta al icono correcto
- [ ] `applicationId` es único y correcto

## 🧪 Testing Pre-Release

Antes de publicar, SIEMPRE:

### Build y Testing
- [ ] Ejecutar `flutter clean`
- [ ] Ejecutar `flutter pub get`
- [ ] Compilar con `flutter build appbundle --release`
- [ ] Build sin errores de ProGuard
- [ ] Instalar el APK en dispositivo real
- [ ] Probar TODAS las funcionalidades

### Funcionalidades Críticas
- [ ] Timer funciona correctamente
- [ ] Notificaciones aparecen
- [ ] Sonidos y vibraciones funcionan
- [ ] Base de datos guarda correctamente
- [ ] Estadísticas se calculan bien
- [ ] Anuncios se muestran (si aplica)
- [ ] Configuraciones se guardan
- [ ] No hay crashes

### Performance
- [ ] App inicia rápido (< 3 segundos)
- [ ] No hay stuttering en UI
- [ ] Timer no se retrasa
- [ ] Background funciona correctamente
- [ ] Batería: uso razonable

## 🔍 Verificar Ofuscación

Después de compilar, verifica que la ofuscación funciona:

```bash
# Extraer APK
unzip build/app/outputs/flutter-apk/app-release.apk -d build/apk-extracted

# Revisar mapping file (para debugging)
cat build/app/outputs/mapping/release/mapping.txt
```

La ofuscación está funcionando si:
- Las clases tienen nombres como `a.b.c` en lugar de nombres descriptivos
- El tamaño del APK es menor que sin ofuscación
- Existe el archivo `mapping.txt`

## 📝 Información Sensible

### NUNCA Subir a Git:
- ❌ Keystores (*.jks, *.keystore)
- ❌ key.properties
- ❌ Contraseñas o API keys
- ❌ google-services.json (si tiene datos sensibles)
- ❌ Archivos .env con credenciales reales

### OK para Git (ya está configurado):
- ✅ proguard-rules.pro
- ✅ build.gradle.kts
- ✅ AndroidManifest.xml (sin secretos)
- ✅ key.properties.example (sin datos reales)
- ✅ Documentación

## 🎯 Archivos Creados/Modificados

### Nuevos Archivos
1. `android/app/proguard-rules.pro` - Reglas de ofuscación
2. `android/key.properties.example` - Ejemplo de configuración de firma
3. `docs/BUILD_RELEASE.md` - Guía completa de build
4. `docs/SECURITY_CHECKLIST.md` - Este archivo
5. `scripts/build_release.ps1` - Script Windows
6. `scripts/build_release.sh` - Script Linux/Mac
7. `scripts/README.md` - Documentación de scripts

### Archivos Modificados
1. `android/app/build.gradle.kts` - Ofuscación y firma
2. `.gitignore` - Protección de archivos sensibles

## 🚀 Comandos Rápidos

### Build de Producción
```powershell
# Windows
.\scripts\build_release.ps1

# Linux/Mac
./scripts/build_release.sh appbundle
```

### Limpiar y Rebuildar
```bash
flutter clean
flutter pub get
flutter build appbundle --release
```

### Verificar Configuración
```bash
# Ver version
flutter --version

# Verificar dependencias
flutter doctor -v

# Analizar tamaño
flutter build apk --release --analyze-size
```

## 📚 Documentación

Para más detalles, consulta:
- `docs/BUILD_RELEASE.md` - Guía paso a paso
- `scripts/README.md` - Uso de scripts
- [Flutter Build Modes](https://flutter.dev/docs/testing/build-modes)
- [Android App Signing](https://developer.android.com/studio/publish/app-signing)

## ⚠️ Importante

**SI PIERDES EL KEYSTORE:**
- 😱 No podrás actualizar tu app en Play Store
- 😱 Tendrás que publicar como nueva app (nuevo package name)
- 😱 Perderás todos los usuarios, reviews y datos

**BACKUP DEL KEYSTORE:**
1. Copia `upload-keystore.jks` a un lugar seguro
2. Guarda las contraseñas en un password manager
3. Considera usar Google Play App Signing (recomendado)

---

**Última actualización:** 2025-10-08
**Estado:** ✅ Configuración completa y lista para producción
