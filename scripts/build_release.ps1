<#
.SYNOPSIS
Compila Daily Focus en release; no publica ni certifica preparación para Google Play.
.DESCRIPTION
Ejecutar desde la raíz. Requiere Flutter/Java/Android configurados y firma release
completa en android/key.properties. Gradle valida la firma antes de clean/pub get;
no hay fallback a debug. Los errores nativos detienen el script con salida 1.
.PARAMETER type
apk, appbundle (predeterminado) o both. both detiene la secuencia si falla el APK.
.PARAMETER clean
Ejecuta flutter clean después de validar la firma.
.PARAMETER analyze
Añade --analyze-size solo al APK; no cambia el App Bundle ni ejecuta flutter analyze.
.EXAMPLE
.\scripts\build_release.ps1 -type both -clean
#>

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('apk', 'appbundle', 'both')]
    [string]$type = 'appbundle',
    
    [Parameter(Mandatory=$false)]
    [switch]$clean = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$analyze = $false
)

$ErrorActionPreference = 'Stop'

# No dejar stdout nativo en el pipeline de las funciones Build-*:
# una salida de texto junto a $false se evaluaría como éxito.
function Invoke-NativeChecked {
    param([string]$Command, [string[]]$Arguments, [string]$Step)
    try {
        & $Command @Arguments | Out-Host
        if ($LASTEXITCODE -ne 0) {
            Write-Host "❌ Falló: $Step (código $LASTEXITCODE). No continuar ni subir artefactos anteriores." -ForegroundColor Red
            exit 1
        }
    } catch {
        Write-Host "❌ No se pudo ejecutar: $Step. Revisa herramientas y entorno; no compartas credenciales." -ForegroundColor Red
        exit 1
    }
}

Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  Daily Focus - Build de Producción" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Verificar que estamos en el directorio correcto
if (-not (Test-Path "pubspec.yaml")) {
    Write-Host "❌ Error: Ejecuta este script desde la raíz del proyecto" -ForegroundColor Red
    exit 1
}

# Rechazar ausencia de firma antes de ejecutar herramientas o modificar builds.
if (-not (Test-Path "android/key.properties" -PathType Leaf)) {
    Write-Host "❌ Falta android/key.properties. Configura storeFile, storePassword, keyAlias y keyPassword sin publicar sus valores. Release no admite firma debug." -ForegroundColor Red
    exit 1
}

Write-Host "🔍 Verificando Flutter..." -ForegroundColor Yellow
Invoke-NativeChecked -Command 'flutter' -Arguments @('--version') -Step 'verificar Flutter'

# Reutilizar la validación Gradle: formato Java Properties y rutas idénticos al build.
# No se presupone un nombre o una ubicación fija para el keystore.
Write-Host "🔐 Validando configuración de firma release..." -ForegroundColor Yellow
Invoke-NativeChecked -Command '.\android\gradlew.bat' -Arguments @('-p', 'android', ':app:validateReleaseSigning', '--console=plain') -Step 'validar firma release con Gradle (requiere Java y entorno Android/Flutter)'
Write-Host "✅ Configuración de firma presente; certificado y contraseñas se verificarán al compilar" -ForegroundColor Green
Write-Host ""

# Limpiar build anterior si se solicita
if ($clean) {
    Write-Host "🧹 Limpiando builds anteriores..." -ForegroundColor Yellow
    Invoke-NativeChecked -Command 'flutter' -Arguments @('clean') -Step 'limpiar builds'
    Write-Host "✅ Limpieza completada" -ForegroundColor Green
    Write-Host ""
}

# Obtener dependencias
Write-Host "📦 Obteniendo dependencias..." -ForegroundColor Yellow
Invoke-NativeChecked -Command 'flutter' -Arguments @('pub', 'get') -Step 'obtener dependencias'
Write-Host "✅ Dependencias obtenidas" -ForegroundColor Green
Write-Host ""

# Función para compilar APK
function Build-Apk {
    Write-Host "🏗️  Compilando APK..." -ForegroundColor Yellow
    Write-Host "   Esto puede tomar varios minutos..." -ForegroundColor Gray
    Write-Host ""
    
    if ($analyze) {
        Invoke-NativeChecked -Command 'flutter' -Arguments @('build', 'apk', '--release', '--analyze-size') -Step 'compilar APK con análisis de tamaño'
    } else {
        Invoke-NativeChecked -Command 'flutter' -Arguments @('build', 'apk', '--release') -Step 'compilar APK'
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
    
    Invoke-NativeChecked -Command 'flutter' -Arguments @('build', 'appbundle', '--release') -Step 'compilar App Bundle'
    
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
    Write-Host "   3. Revisa docs/play-console-release.md antes de cualquier subida manual" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host "  ❌ BUILD FALLÓ" -ForegroundColor Red
    Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "💡 Consejos:" -ForegroundColor Yellow
    Write-Host "   - No uses artefactos anteriores; corrige el error antes de volver a compilar" -ForegroundColor White
    Write-Host "   - Revisa los logs arriba para más detalles" -ForegroundColor White
    exit 1
}

Write-Host ""
