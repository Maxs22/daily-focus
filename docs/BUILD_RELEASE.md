# Guía de Build para Producción

## 📋 Requisitos Previos

1. Flutter instalado y configurado
2. Android Studio o Android SDK
3. Cuenta de Google Play Console (para publicación)

## 🔐 Configuración de Firma (Signing)

### 1. Generar Keystore

Ejecuta el siguiente comando en la terminal (desde cualquier ubicación):

```bash
keytool -genkey -v -keystore upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Información que te pedirá:**
- Password del keystore (mínimo 6 caracteres) - **¡GUÁRDALO!**
- Password de la key (puede ser el mismo) - **¡GUÁRDALO!**
- Nombre y apellido
- Nombre de la organización
- Ciudad, estado, país

**⚠️ IMPORTANTE:**
- Guarda el archivo `upload-keystore.jks` en una ubicación segura
- Guarda las contraseñas en un lugar seguro (password manager)
- **NUNCA** subas este archivo a Git
- Si pierdes este archivo, no podrás actualizar tu app en la Play Store

### 2. Mover el Keystore

Mueve el archivo `upload-keystore.jks` a la carpeta `android/` de tu proyecto:

```bash
mv upload-keystore.jks android/
```

### 3. Crear key.properties

Crea el archivo `android/key.properties` (basado en `key.properties.example`):

```properties
storePassword=TU_PASSWORD_AQUI
keyPassword=TU_PASSWORD_AQUI
keyAlias=upload
storeFile=../upload-keystore.jks
```

Reemplaza `TU_PASSWORD_AQUI` con las contraseñas que usaste al generar el keystore.

**⚠️ Este archivo tampoco debe subirse a Git (ya está en .gitignore)**

## 🏗️ Compilar Release

### Build APK (para testing)

```bash
flutter build apk --release
```

El APK se generará en: `build/app/outputs/flutter-apk/app-release.apk`

### Build App Bundle (para Play Store)

```bash
flutter build appbundle --release
```

El bundle se generará en: `build/app/outputs/bundle/release/app-release.aab`

**Nota:** Google Play Store requiere App Bundles (.aab), no APKs.

## ✅ Verificar Ofuscación

Para verificar que la ofuscación está funcionando:

1. Descompila el APK con una herramienta como `apktool`
2. Verifica que los nombres de clases estén ofuscados (a, b, c, etc.)
3. Revisa el archivo `build/app/outputs/mapping/release/mapping.txt` - contiene el mapeo de ofuscación

## 🔍 ProGuard

El archivo `android/app/proguard-rules.pro` contiene las reglas de ofuscación:

- ✅ Ofusca código Java/Kotlin
- ✅ Reduce tamaño del APK
- ✅ Protege Flutter, Firebase, AdMob, etc.
- ✅ Elimina logs de debug en producción
- ✅ Mantiene información de líneas para debugging

## 📊 Configuración Actual

### Build Types

**Debug:**
- `applicationId`: com.dailyfocus.app.daily_focus.debug
- Ofuscación: ❌ Deshabilitada
- Debugging: ✅ Habilitado
- Firma: Debug keystore

**Release:**
- `applicationId`: com.dailyfocus.app.daily_focus
- Ofuscación: ✅ Habilitada (ProGuard)
- Debugging: ❌ Deshabilitado
- Firma: Release keystore (si existe)
- Optimización: ✅ Habilitada
- Reducción de recursos: ✅ Habilitada

## 🚀 Subir a Play Store

1. Ve a [Google Play Console](https://play.google.com/console)
2. Crea una nueva aplicación
3. Completa la información requerida
4. Sube el archivo `.aab` en la sección de Releases
5. Completa las pantallas de la tienda (descripciones, imágenes, etc.)

## 🛠️ Comandos Útiles

### Limpiar build anterior
```bash
flutter clean
flutter pub get
```

### Ver información de la app
```bash
flutter doctor -v
```

### Analizar tamaño del APK
```bash
flutter build apk --analyze-size
```

## 🔒 Seguridad

### Archivos que NUNCA deben estar en Git:

- ❌ `android/key.properties`
- ❌ `android/upload-keystore.jks`
- ❌ `android/app/google-services.json` (si contiene datos sensibles)
- ❌ Cualquier archivo `.env` con APIs keys

### Ya están en .gitignore:

- ✅ `android/key.properties`
- ✅ `android/*.jks`
- ✅ `android/*.keystore`

## 📝 Checklist Pre-Release

Antes de publicar, verifica:

- [ ] Version code incrementado en `pubspec.yaml`
- [ ] Version name actualizado
- [ ] Keystore configurado correctamente
- [ ] Probado en modo release: `flutter run --release`
- [ ] Sin errores de ProGuard
- [ ] AdMob ID real configurado (no test)
- [ ] Permisos correctos en AndroidManifest.xml
- [ ] Iconos y splash screen configurados
- [ ] Screenshots y descripciones listas
- [ ] Política de privacidad publicada

## 🐛 Troubleshooting

### Error: "Keystore not found"
- Verifica que `upload-keystore.jks` esté en `android/`
- Verifica que `storeFile` en `key.properties` sea `../upload-keystore.jks`

### Error de ProGuard
- Revisa `android/app/proguard-rules.pro`
- Agrega reglas específicas si alguna librería causa problemas

### APK muy grande
- Usa App Bundle en lugar de APK
- Ejecuta `flutter build appbundle --release` con `--split-per-abi` si es necesario

## 📚 Referencias

- [Flutter Build Modes](https://flutter.dev/docs/testing/build-modes)
- [Android App Signing](https://developer.android.com/studio/publish/app-signing)
- [ProGuard Rules](https://www.guardsquare.com/manual/configuration/usage)
