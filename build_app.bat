@echo off
REM ============================================
REM Script de construcción para Frost Alert
REM ============================================

echo.
echo ==========================================
echo    FROST ALERT - Build Script
echo ==========================================
echo.

REM Paso 1: Verificar Flutter
echo [1/5] Verificando Flutter...
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo ERROR: Flutter no esta instalado.
    echo Descargalo desde https://flutter.dev
    pause
    exit /b 1
)
flutter --version

REM Paso 2: Limpiar build anterior
echo.
echo [2/5] Limpiando builds anteriores...
if exist build rmdir /s /q build

REM Paso 3: Instalar dependencias
echo.
echo [3/5] Instalando dependencias...
flutter pub get
if %errorlevel% neq 0 (
    echo ERROR: No se pudieron instalar las dependencias.
    pause
    exit /b 1
)

REM Paso 4: Generar APK
echo.
echo [4/5] Generando APK Release...
flutter build apk --release
if %errorlevel% neq 0 (
    echo ERROR: No se pudo generar el APK.
    pause
    exit /b 1
)

REM Paso 5: Mostrar ubicacion
echo.
echo [5/5] APK generado exitosamente!
echo.
echo Ubicacion: build\app\outputs\flutter-apk\app-release.apk
echo.

REM Preguntar si desea ejecutar
set /p RUN="¿Deseas ejecutar en un dispositivo conectado? (S/N): "
if /i "%RUN%"=="S" (
    flutter run --release
)

echo.
echo Proceso completado.
pause
