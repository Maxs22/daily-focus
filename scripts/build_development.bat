@echo off
REM Script para compilar Daily Focus en modo DESARROLLO
REM Usa IDs de prueba de Google

echo ========================================
echo   Daily Focus - Build de Desarrollo
echo ========================================
echo.

echo [1/3] Limpiando proyecto...
call flutter clean

echo.
echo [2/3] Obteniendo dependencias...
call flutter pub get

echo.
echo [3/3] Ejecutando app en modo debug...
echo      (Usando IDs de prueba de Google)
call flutter run

pause

