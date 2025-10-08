# Script para crear el keystore de Daily Focus
# Ejecutar desde: android\crear_keystore.ps1

Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  Creación de Keystore para Daily Focus" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

Write-Host "📝 Información requerida:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Contraseña del keystore (mínimo 6 caracteres)" -ForegroundColor White
Write-Host "   - Debe ser SEGURA y ÚNICA" -ForegroundColor Gray
Write-Host "   - ⚠️  GUÁRDALA EN UN LUGAR SEGURO" -ForegroundColor Red
Write-Host ""
Write-Host "2. Contraseña de la key (puede ser la misma)" -ForegroundColor White
Write-Host ""
Write-Host "3. Información personal/organización:" -ForegroundColor White
Write-Host "   - Nombre y apellido" -ForegroundColor Gray
Write-Host "   - Unidad organizacional (puedes dejar vacío con '.')" -ForegroundColor Gray
Write-Host "   - Organización (puedes dejar vacío con '.')" -ForegroundColor Gray
Write-Host "   - Ciudad" -ForegroundColor Gray
Write-Host "   - Estado/Provincia" -ForegroundColor Gray
Write-Host "   - Código de país (AR para Argentina, MX para México, etc.)" -ForegroundColor Gray
Write-Host ""
Write-Host "════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

$continue = Read-Host "¿Estás listo para crear el keystore? (S/N)"
if ($continue -ne "S" -and $continue -ne "s") {
    Write-Host "❌ Cancelado" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "🔐 Iniciando creación del keystore..." -ForegroundColor Yellow
Write-Host ""

# Buscar keytool
$keytoolPath = "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"

if (-not (Test-Path $keytoolPath)) {
    Write-Host "❌ No se encontró keytool en: $keytoolPath" -ForegroundColor Red
    Write-Host ""
    Write-Host "💡 Alternativas:" -ForegroundColor Yellow
    Write-Host "   1. Instala Android Studio si no lo tienes" -ForegroundColor White
    Write-Host "   2. O instala Java JDK desde:" -ForegroundColor White
    Write-Host "      https://www.oracle.com/java/technologies/downloads/" -ForegroundColor Cyan
    exit 1
}

Write-Host "✅ keytool encontrado" -ForegroundColor Green
Write-Host ""
Write-Host "Ejecutando comando..." -ForegroundColor Yellow
Write-Host ""

# Ejecutar keytool
& $keytoolPath -genkey -v -keystore upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  ✅ ¡Keystore creado exitosamente!" -ForegroundColor Green
    Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "📄 Archivo creado: upload-keystore.jks" -ForegroundColor Cyan
    Write-Host "📍 Ubicación: android\upload-keystore.jks" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "⚠️  IMPORTANTE:" -ForegroundColor Red
    Write-Host "   1. Guarda la contraseña en un lugar SEGURO" -ForegroundColor Yellow
    Write-Host "   2. NUNCA subas este archivo a Git (ya está en .gitignore)" -ForegroundColor Yellow
    Write-Host "   3. Haz una copia de backup del archivo .jks" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "📝 Siguiente paso:" -ForegroundColor Yellow
    Write-Host "   Ahora voy a crear el archivo key.properties..." -ForegroundColor White
    Write-Host ""
    
    # Crear key.properties
    Write-Host "════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Para crear key.properties necesito:" -ForegroundColor Yellow
    Write-Host ""
    
    $storePassword = Read-Host "Contraseña del keystore (la que acabas de crear)" -AsSecureString
    $keyPassword = Read-Host "Contraseña de la key (la que acabas de crear)" -AsSecureString
    
    # Convertir SecureString a texto plano
    $storePasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($storePassword))
    $keyPasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($keyPassword))
    
    # Crear key.properties
    $keyPropertiesContent = @"
storePassword=$storePasswordPlain
keyPassword=$keyPasswordPlain
keyAlias=upload
storeFile=../upload-keystore.jks
"@
    
    Set-Content -Path "key.properties" -Value $keyPropertiesContent
    
    Write-Host ""
    Write-Host "✅ key.properties creado" -ForegroundColor Green
    Write-Host ""
    Write-Host "════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  🎉 ¡Configuración completa!" -ForegroundColor Green
    Write-Host "════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "✅ Archivos creados:" -ForegroundColor Green
    Write-Host "   - android\upload-keystore.jks" -ForegroundColor Cyan
    Write-Host "   - android\key.properties" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "🚀 Ahora puedes compilar tu app para producción:" -ForegroundColor Yellow
    Write-Host "   .\scripts\build_release.ps1" -ForegroundColor Cyan
    Write-Host ""
    
} else {
    Write-Host ""
    Write-Host "❌ Error al crear el keystore" -ForegroundColor Red
    Write-Host ""
    Write-Host "💡 Verifica que:" -ForegroundColor Yellow
    Write-Host "   - Las contraseñas tengan al menos 6 caracteres" -ForegroundColor White
    Write-Host "   - Completaste todos los campos requeridos" -ForegroundColor White
    exit 1
}
