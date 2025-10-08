@echo off
REM Script para compilar Daily Focus en modo PRODUCCIÓN
REM Usa IDs reales de AdMob desde .env.production

echo ========================================
echo   Daily Focus - Build de Producción
echo ========================================
echo.

echo [1/4] Limpiando proyecto...
call flutter clean

echo.
echo [2/4] Obteniendo dependencias...
call flutter pub get

echo.
echo [3/4] Compilando APK de producción...
echo      (Usando IDs reales de AdMob)
call flutter build apk --release

echo.
echo [4/4] Build completado!
echo.
echo Archivo generado en:
echo build\app\outputs\flutter-apk\app-release.apk
echo.
echo ========================================
echo   ¡Build de Producción Exitoso! 🚀
echo ========================================
pause

