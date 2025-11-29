# 🗺️ Integración de Mapas - RutaExpress

## ✅ Implementación Completa

Se ha agregado soporte para **dos proveedores de mapas**:

### 1. **OpenStreetMap** (Recomendado - Gratuito)
- ✅ No requiere API Key
- ✅ 100% gratuito
- ✅ Funciona inmediatamente
- ✅ Ya configurado y listo para usar

### 2. **Google Maps** (Opcional)
- Requiere API Key de Google Cloud
- $200 USD crédito mensual gratis
- Mejor rendimiento y features
- Requiere configuración adicional

---

## 🚀 Inicio Rápido (OpenStreetMap)

### 1. Instalar dependencias
```powershell
cd C:\Users\Camila\Downloads\Operativa\Front\rutaexpress
flutter pub get
```

### 2. Ejecutar la app
```powershell
flutter run
```

### 3. Probar el mapa
1. Login con tus credenciales
2. Ir a **"Gestionar Pedidos"**
3. Agregar al menos 2 pedidos con coordenadas
4. Tocar ícono de ruta (🗺️) en AppBar → **"Optimizar"**
5. En la pantalla de ruta optimizada, tocar:
   - **"Ver en Mapa (OpenStreetMap)"** → Funciona sin configuración
   - **"Google Maps"** → Requiere API Key (ver más abajo)

---

## 📦 Archivos Creados

### Nuevos archivos de mapas:
```
lib/pedidos/screens/
├── mapa_ruta_screen.dart        # Google Maps (requiere API Key)
└── mapa_ruta_osm_screen.dart    # OpenStreetMap (sin API Key)
```

### Archivos actualizados:
```
pubspec.yaml                      # Dependencias: google_maps_flutter, flutter_map, latlong2
lib/pedidos/screens/
└── ruta_optimizada_screen.dart   # Botones para elegir proveedor de mapa
android/app/src/main/
└── AndroidManifest.xml           # Configuración de API Key (placeholder)
```

---

## 🎨 Características del Mapa

### Marcadores de Color:
- 🟢 **Verde**: Punto de inicio (primer pedido)
- 🔵 **Azul**: Paradas intermedias
- 🔴 **Rojo**: Destino final (último pedido)

### Línea de Ruta:
- Línea **morada/púrpura** conecta todos los puntos
- Muestra el orden optimizado de entregas

### Controles:
- **Zoom**: Pellizcar o botones +/-
- **Pan**: Arrastrar el mapa
- **Centrar**: Botón en AppBar ajusta vista automáticamente
- **Info**: Tocar marcadores para ver detalles
- **Leyenda**: Botón flotante (ℹ️) explica los colores

---

## ⚙️ Configurar Google Maps (Opcional)

Si prefieres usar Google Maps en lugar de OpenStreetMap:

### Paso 1: Obtener API Key

1. Ir a [Google Cloud Console](https://console.cloud.google.com/)
2. Crear/seleccionar proyecto
3. Habilitar **Maps SDK for Android** y **Maps SDK for iOS**
4. Crear credenciales → **API Key**
5. Copiar la key

### Paso 2: Configurar Android

Editar `android/app/src/main/AndroidManifest.xml` línea 8:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="AIzaSyC...TU_KEY_REAL_AQUI"/>
```

### Paso 3: Configurar iOS (si usas iOS)

Editar `ios/Runner/AppDelegate.swift`:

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
    GMSServices.provideAPIKey("TU_KEY_REAL_AQUI")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

---

## 🧪 Ejemplo de Uso Completo

### 1. Crear pedidos de prueba:

**Pedido 1:**
```
Cliente: Luis Herrera
Dirección: Plaza 24 de Septiembre, Centro, Santa Cruz
Lat: -17.7830
Lng: -63.1821
```

**Pedido 2:**
```
Cliente: María García
Dirección: Equipetrol, Santa Cruz
Lat: -17.7556
Lng: -63.1825
```

**Pedido 3:**
```
Cliente: Carlos Pérez
Dirección: Av. Banzer, Santa Cruz
Lat: -17.7900
Lng: -63.1700
```

### 2. Optimizar ruta:
- Tocar ícono de ruta en AppBar
- Backend calculará la ruta óptima

### 3. Ver en mapa:
- Tocar **"Ver en Mapa (OpenStreetMap)"**
- Verás los 3 pedidos conectados por una línea morada
- El orden mostrado es el optimizado por el backend

---

## 📊 Comparación de Proveedores

| Característica | OpenStreetMap | Google Maps |
|---------------|---------------|-------------|
| **Costo** | Gratis | $200 crédito/mes |
| **API Key** | No requiere | Sí requiere |
| **Configuración** | Ninguna | Manual |
| **Rendimiento** | Bueno | Excelente |
| **Datos** | Comunitarios | Google |
| **Funciones** | Básicas | Avanzadas |
| **Recomendado para** | Desarrollo/Testing | Producción |

---

## 🐛 Solución de Problemas

### Mapa no se muestra (pantalla blanca)

**OpenStreetMap:**
- Verificar conexión a internet
- Tiles se descargan desde `tile.openstreetmap.org`

**Google Maps:**
- Verificar que la API Key esté configurada correctamente
- Verificar que Maps SDK esté habilitado en Google Cloud
- Esperar 5-10 minutos después de crear la key

### No aparecen los marcadores

- Verificar que el backend devuelva coordenadas válidas
- Verificar formato de respuesta: `lat` y `lng` como números
- Ver logs en consola para errores

### Línea de ruta no conecta los puntos

- Verificar que hay al menos 2 pedidos
- Verificar que el array `ruta_optimizada` esté en la respuesta

---

## 📱 Dependencias Agregadas

```yaml
dependencies:
  google_maps_flutter: ^2.5.0    # Google Maps
  flutter_map: ^6.0.0            # OpenStreetMap
  latlong2: ^0.9.0               # Coordenadas lat/lng
  http: ^1.2.0                   # Actualizado para compatibilidad
```

---

## 🎯 Próximos Pasos Sugeridos

- [ ] Agregar marcadores personalizados con números
- [ ] Mostrar distancia entre cada parada
- [ ] Integrar geocoding (dirección → coordenadas)
- [ ] Agregar cálculo de ruta real (no línea recta)
- [ ] Exportar ruta como KML/GPX
- [ ] Navegación turn-by-turn
- [ ] Modo offline con tiles descargados

---

## 📚 Recursos

- [Google Maps Flutter](https://pub.dev/packages/google_maps_flutter)
- [Flutter Map](https://pub.dev/packages/flutter_map)
- [OpenStreetMap](https://www.openstreetmap.org/)
- [Google Maps Platform](https://developers.google.com/maps)

---

**Nota**: La app usa OpenStreetMap por defecto para facilitar el desarrollo. Puedes cambiar a Google Maps siguiendo las instrucciones arriba.
