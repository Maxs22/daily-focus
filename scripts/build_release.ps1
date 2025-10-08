# Script para compilar versión de producción de Daily Focus
# Uso: .\scripts\build_release.ps1 -type [apk|appbundle]

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('apk', 'appbundle', 'both')]
    [string]$type = 'appbundle',
    
    [Parameter(Mandatory=$false)]
    [switch]$clean = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$analyze = $false
)

Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  Daily Focus - Build de Producción" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Verificar que estamos en el directorio correcto
if (-not (Test-Path "pubspec.yaml")) {
    Write-Host "❌ Error: Ejecuta este script desde la raíz del proyecto" -ForegroundColor Red
    exit 1
}

# Verificar Flutter
Write-Host "🔍 Verificando Flutter..." -ForegroundColor Yellow
$flutterVersion = flutter --version 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Flutter no está instalado o no está en el PATH" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Flutter encontrado" -ForegroundColor Green
Write-Host ""

# Verificar keystore
$keystorePath = "android/upload-keystore.jks"
$keyPropertiesPath = "android/key.properties"

if (-not (Test-Path $keyPropertiesPath)) {
    Write-Host "⚠️  ADVERTENCIA: No se encontró android/key.properties" -ForegroundColor Yellow
    Write-Host "   La app se firmará con las claves de debug" -ForegroundColor Yellow
    Write-Host ""
} else {
    Write-Host "✅ Configuración de firma encontrada" -ForegroundColor Green
}
Write-Host ""

# Limpiar build anterior si se solicita
if ($clean) {
    Write-Host "🧹 Limpiando builds anteriores..." -ForegroundColor Yellow
    flutter clean
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Error al limpiar" -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ Limpieza completada" -ForegroundColor Green
    Write-Host ""
}

# Obtener dependencias
Write-Host "📦 Obteniendo dependencias..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error al obtener dependencias" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Dependencias obtenidas" -ForegroundColor Green
Write-Host ""

# Función para compilar APK
function Build-Apk {
    Write-Host "🏗️  Compilando APK..." -ForegroundColor Yellow
    Write-Host "   Esto puede tomar varios minutos..." -ForegroundColor Gray
    Write-Host ""
    
    if ($analyze) {
        flutter build apk --release --analyze-size
    } else {
        flutter build apk --release
    }
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Error al compilar APK" -ForegroundColor Red
        return $false
    }
    
    $apkPath = "build\app\outputs\flutter-apk\app-release.apk"
    if (Test-Path $apkPath) {
        $apkSize = (Get-Item $apkPath).Length / 1MB
        Write-Host "✅ APK compilado exitosamente" -ForegroundColor Green
        Write-Host "   Ubicación: $apkPath" -ForegroundColor Cyan
        Write-Host "   Tamaño: $([math]::Round($apkSize, 2)) MB" -ForegroundColor Cyan
    } else {
        Write-Host "❌ APK no encontrado en la ruta esperada" -ForegroundColor Red
        return $false
    }
    return $true
}

# Función para compilar App Bundle
function Build-AppBundle {
    Write-Host "🏗️  Compilando App Bundle..." -ForegroundColor Yellow
    Write-Host "   Esto puede tomar varios minutos..." -ForegroundColor Gray
    Write-Host ""
    
    flutter build appbundle --release
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Error al compilar App Bundle" -ForegroundColor Red
        return $false
    }
    
    $aabPath = "build\app\outputs\bundle\release\app-release.aab"
    if (Test-Path $aabPath) {
        $aabSize = (Get-Item $aabPath).Length / 1MB
        Write-Host "✅ App Bundle compilado exitosamente" -ForegroundColor Green
        Write-Host "   Ubicación: $aabPath" -ForegroundColor Cyan
        Write-Host "   Tamaño: $([math]::Round($aabSize, 2)) MB" -ForegroundColor Cyan
    } else {
        Write-Host "❌ App Bundle no encontrado en la ruta esperada" -ForegroundColor Red
        return $false
    }
    return $true
}

# Compilar según el tipo solicitado
$success = $true

switch ($type) {
    'apk' {
        $success = Build-Apk
    }
    'appbundle' {
        $success = Build-AppBundle
    }
    'both' {
        $success = (Build-Apk) -and (Build-AppBundle)
    }
}

Write-Host ""
Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan

if ($success) {
    Write-Host "  ✅ BUILD COMPLETADO EXITOSAMENTE" -ForegroundColor Green
    Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "📝 Siguientes pasos:" -ForegroundColor Yellow
    Write-Host "   1. Prueba la build en un dispositivo real" -ForegroundColor White
    Write-Host "   2. Verifica que todas las funcionalidades trabajen" -ForegroundColor White
    Write-Host "   3. Sube a Google Play Console si está listo" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host "  ❌ BUILD FALLÓ" -ForegroundColor Red
    Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "💡 Consejos:" -ForegroundColor Yellow
    Write-Host "   - Ejecuta: flutter clean && flutter pub get" -ForegroundColor White
    Write-Host "   - Revisa los logs arriba para más detalles" -ForegroundColor White
    exit 1
}

Write-Host ""
