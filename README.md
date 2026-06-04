# FROST ALERT
## Sistema Inteligente de Alertas Tempranas Contra Heladas

Aplicación móvil profesional para Android, desarrollada en **Flutter + Dart + SQLite**, diseñada para monitorear en tiempo real las condiciones climáticas que puedan provocar heladas y emitir alertas automáticas a los agricultores.

---

## Características principales

- Inicio de sesión y cierre de sesión
- Dashboard con temperatura, humedad ambiental, humedad del suelo, presión atmosférica y nivel de riesgo de helada
- Gestión completa de sensores (CRUD)
- Monitoreo en tiempo real (simulación, WiFi y Bluetooth)
- Historial de lecturas con gráficos
- Sistema automático de alertas por nivel de riesgo
- Mapa interactivo con ubicación de sensores (OpenStreetMap)
- Generación de reportes PDF y Excel
- Configuración (modo oscuro, notificaciones, frecuencia, Bluetooth, WiFi, API)
- Arquitectura MVVM con Provider
- Base de datos SQLite local con 4 tablas
- Compatible con DHT11, DHT22, DS18B20, BMP280 y sensor capacitivo
- Conectividad con ESP32 (WiFi) y HC-05/HC-06 (Bluetooth)
- API REST en formato JSON
- **Preparado para IA**: predicción de heladas, análisis climático y recomendaciones

---

## Lógica de alertas

| Condición | Nivel |
|-----------|-------|
| Temperatura ≤ 2°C y humedad ≥ 70% | Riesgo ALTO |
| Temperatura entre 2°C y 5°C | Riesgo MODERADO |
| Temperatura > 5°C | SIN RIESGO |

---

## Cuentas de prueba

| Usuario | Contraseña | Rol |
|---------|------------|-----|
| `admin` | `admin123` | Administrador |
| `agricultor` | `user123` | Usuario |

---

## Estructura del proyecto

```
lib/
├── main.dart
├── models/        # User, Sensor, Reading, Alert
├── database/      # DatabaseHelper (SQLite)
├── services/      # Auth, Bluetooth, WiFi, PDF, Excel, Notifications
├── providers/     # Auth, Sensor, Reading, Alert, Settings (MVVM)
├── screens/       # 10 pantallas completas
├── widgets/       # Componentes reutilizables
├── utils/         # Constantes, tema, helpers
└── routes/        # (preparado para GoRouter)
```

---

## Compilación

### Requisitos
- Flutter SDK 3.10 o superior
- Android Studio
- Android SDK 21+
- Java 11+

### Pasos

1. **Instalar Flutter** desde https://flutter.dev
2. **Clonar/extraer** este proyecto
3. **Generar la carpeta platform**:
   ```bash
   cd frost_alert
   flutter create . --org com.frostalert
   ```
4. **Configurar Android**:
   - Editar `android/app/build.gradle` y poner `minSdkVersion 21`
   - Editar `android/app/src/main/AndroidManifest.xml` para añadir permisos
5. **Instalar dependencias**:
   ```bash
   flutter pub get
   ```
6. **Ejecutar en modo debug**:
   ```bash
   flutter run
   ```
7. **Generar APK release**:
   ```bash
   flutter build apk --release
   ```
   El APK se generará en `build/app/outputs/flutter-apk/app-release.apk`

---

## Permisos Android requeridos

Añadir en `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE"/>
<uses-permission android:name="android.permission.CHANGE_WIFI_STATE"/>
<uses-permission android:name="android.permission.BLUETOOTH"/>
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN"/>
<uses-permission android:name="android.permission.BLUETOOTH_SCAN"/>
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

---

## Formato JSON esperado desde ESP32 (API REST)

```json
{
  "sensorId": 1,
  "temperature": 1.8,
  "ambientHumidity": 75.0,
  "soilHumidity": 45.0,
  "atmosphericPressure": 1013.2,
  "timestamp": "2026-06-03T10:30:00Z"
}
```

Endpoint configurable en la pantalla de Configuración.

---

## Colores del sistema

- Verde oscuro: `#1B5E20`
- Verde: `#2E7D32`
- Verde claro: `#66BB6A`
- Acento: `#81C784`
- Blanco y gris claro de fondo

---

## Roadmap IA

La arquitectura permite agregar en futuras versiones:
- Predicción de heladas con TensorFlow Lite (ya incluida la dependencia)
- Modelos de redes neuronales para análisis de series temporales
- Recomendaciones automáticas según el cultivo
- Análisis climático histórico

---

## Licencia

Proyecto educativo y demostrativo. Uso libre.
