# Configuración de Google Maps API

## 🗺️ Obtener API Key de Google Maps

### Paso 1: Crear proyecto en Google Cloud Console

1. Ve a [Google Cloud Console](https://console.cloud.google.com/)
2. Crea un nuevo proyecto o selecciona uno existente
3. En el menú, ve a **APIs & Services** > **Library**
4. Busca y habilita estas APIs:
   - **Maps SDK for Android**
   - **Maps SDK for iOS** (si vas a compilar para iOS)

### Paso 2: Crear credenciales

1. Ve a **APIs & Services** > **Credentials**
2. Click en **Create Credentials** > **API Key**
3. Copia la API Key generada
4. (Recomendado) Restringe la API Key:
   - Click en la key recién creada
   - En "Application restrictions", selecciona:
     - **Android apps** (para Android)
     - **iOS apps** (para iOS)
   - En "API restrictions", selecciona:
     - **Restrict key** y elige **Maps SDK for Android/iOS**

### Paso 3: Configurar en la App

#### Para Android:

Edita `android/app/src/main/AndroidManifest.xml` línea 8:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="TU_GOOGLE_MAPS_API_KEY_AQUI"/>
```

Reemplaza `TU_GOOGLE_MAPS_API_KEY_AQUI` con tu API Key real.

#### Para iOS:

Edita `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("TU_GOOGLE_MAPS_API_KEY_AQUI")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

## 🆓 Alternativa: OpenStreetMap (Gratuito)

Si no quieres usar Google Maps (requiere cuenta y puede cobrar), puedes usar **Flutter Map** con OpenStreetMap:

### Cambiar a flutter_map:

1. Edita `pubspec.yaml`:
```yaml
dependencies:
  flutter_map: ^6.0.0
  latlong2: ^0.9.0
```

2. Reemplaza el contenido de `lib/screens/mapa_ruta_screen.dart` con implementación de OpenStreetMap.

## ⚙️ Instalación después de configurar

```powershell
cd C:\Users\Camila\Downloads\Operativa\Front\rutaexpress
flutter pub get
```

## 🚀 Ejecutar la app

```powershell
flutter run
```

## 🧪 Probar el mapa

1. Login en la app
2. Ir a "Gestionar Pedidos"
3. Agregar varios pedidos (mínimo 2)
4. Tocar botón de "Optimizar Rutas" (ícono 🗺️)
5. En pantalla de ruta optimizada, tocar **"Ver en Mapa"**
6. El mapa mostrará:
   - 🟢 Marcador verde = Inicio (primer pedido)
   - 🔵 Marcadores azules = Paradas intermedias
   - 🔴 Marcador rojo = Destino final
   - Línea punteada morada = Ruta optimizada

## 📱 Funcionalidades del Mapa

- **Zoom**: Pellizcar o usar botones +/-
- **Pan**: Arrastrar el mapa
- **Centrar**: Botón en AppBar para ajustar vista
- **Info**: Tocar marcadores para ver detalles del pedido
- **Leyenda**: Botón flotante (ℹ️) para ver significado de colores

## 🐛 Troubleshooting

### Mapa no se muestra (pantalla gris)

**Causa**: API Key no configurada o inválida

**Solución**:
1. Verifica que hayas reemplazado `TU_GOOGLE_MAPS_API_KEY` con tu key real
2. Verifica que las APIs estén habilitadas en Google Cloud Console
3. Espera 5-10 minutos después de crear la key (puede tardar en activarse)

### Error: "Google Play Services not available"

**Causa**: Emulador Android sin Google Play Services

**Solución**: 
- Usa un emulador con Google Play (imagen con Play Store)
- O usa un dispositivo físico

### Permisos de ubicación

Si necesitas mostrar ubicación actual, añade en `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

## 💰 Costos de Google Maps

- Google ofrece **$200 USD de crédito mensual gratis**
- Después de eso:
  - Maps SDK for Android/iOS: $7 por 1000 cargas de mapa
  - Para prototipos y desarrollo, el crédito gratuito es suficiente

## 📚 Documentación

- [Google Maps Flutter Plugin](https://pub.dev/packages/google_maps_flutter)
- [Google Maps Platform](https://developers.google.com/maps)
- [Flutter Map (OpenStreetMap)](https://pub.dev/packages/flutter_map)
