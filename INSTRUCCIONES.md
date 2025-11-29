# RutaExpress - Optimizador de Rutas de Entrega

Aplicación móvil para optimizar rutas de entrega para PYMES usando programación lineal (Simplex, Modelo de Transporte y Asignación).

## 🚀 Características

- **Autenticación**: Login y registro de usuarios con almacenamiento seguro de tokens
- **Gestión de Pedidos**: Crear y visualizar pedidos con coordenadas GPS
- **Optimización de Rutas**: Cálculo automático de la ruta más eficiente
- **Visualización**: Vista detallada de la ruta optimizada con orden de entrega

## 📋 Requisitos

- Flutter SDK 3.9.2+
- Backend API corriendo en `http://172.29.96.1:8000` (ajustar en `AuthService`)
- Dispositivo Android/iOS o emulador

## 🛠️ Instalación

1. Instalar dependencias:
```bash
flutter pub get
```

2. Ejecutar la aplicación:
```bash
flutter run
```

## 📱 Uso

### 1. Login/Registro

Al abrir la app verás la pantalla de login. Puedes:
- Iniciar sesión con credenciales existentes
- Crear una nueva cuenta usando el botón "Crear cuenta"

**Ejemplo de credenciales:**
```json
{
  "username": "admin_pyme1",
  "password": "123456"
}
```

**Ejemplo de registro:**
```json
{
  "username": "admin_pyme1",
  "password": "123456",
  "first_name": "Camila",
  "last_name": "Lopez",
  "email": "camila@example.com",
  "rol": "ADMIN_PYME",
  "pyme_id": 1
}
```

### 2. Gestionar Pedidos

Desde la pantalla principal (Home):
1. Toca **"Gestionar Pedidos"**
2. Usa el botón flotante **+** para agregar un nuevo pedido
3. Completa el formulario:
   - Nombre del cliente
   - Dirección de entrega
   - Latitud y Longitud

**Ejemplo de pedido:**
```json
{
  "nombre_cliente": "Luis Herrera",
  "direccion_entrega": "Plaza 24 de Septiembre, Centro, Santa Cruz",
  "lat": -17.7830,
  "lng": -63.1821
}
```

### 3. Optimizar Rutas

1. En la pantalla de Pedidos, toca el ícono de **ruta** (🗺️) en el AppBar
2. El sistema calculará la ruta óptima usando el endpoint `/api/rutas/optimizar`
3. Verás:
   - Distancia total
   - Tiempo estimado
   - Orden de entregas numerado
   - Coordenadas de cada parada

## 🔧 Configuración del Backend

La app espera los siguientes endpoints:

### Autenticación
- `POST /api/auth/login` - Login de usuario
- `POST /api/auth/register` - Registro de usuario

### Pedidos
- `GET /api/pedidos` - Listar pedidos
- `POST /api/pedidos` - Crear pedido

### Optimización
- `POST /api/rutas/optimizar` - Calcular ruta óptima

### Cambiar URL del Backend

Editar `lib/auth/services/auth_service.dart`:
```dart
AuthService({this.baseUrl = 'http://TU_IP:PUERTO'})
```

## 📁 Estructura del Proyecto

```
lib/
├── auth/
│   ├── screens/
│   │   ├── login.dart          # Pantalla de login
│   │   ├── register.dart       # Pantalla de registro
│   │   └── home_screen.dart    # Pantalla principal
│   └── services/
│       └── auth_service.dart   # Servicio de autenticación
├── screens/
│   ├── pedidos_screen.dart     # Gestión de pedidos
│   └── ruta_optimizada_screen.dart  # Visualización de ruta
├── services/
│   └── ruta_service.dart       # Servicio de pedidos y rutas
├── models/
│   └── pedido.dart             # Modelo de datos de pedido
└── main.dart                   # Punto de entrada
```

## 🧮 Fundamentos de Investigación Operativa

Esta aplicación implementa conceptos de:

### Modelo de Transporte
- Minimización de distancia total recorrida
- Asignación óptima de recursos (vehículos a pedidos)

### Método Simplex
- Base teórica para la optimización lineal
- Resolución de problemas de programación lineal

### Problema de Asignación
- Asignación de pedidos a rutas
- Optimización de secuencia de entregas

## 🗺️ Próximas Mejoras

- [ ] Integración con Google Maps API para visualización en mapa
- [ ] Integración con OpenStreetMap
- [ ] Cálculo de distancias reales usando rutas de carretera
- [ ] Múltiples vehículos
- [ ] Ventanas de tiempo de entrega
- [ ] Exportación de rutas en PDF

## 📝 Notas Técnicas

- **Token**: Se guarda en `SharedPreferences` y se envía en el header `Authorization: Bearer <token>`
- **Coordenadas**: Latitud y longitud en formato decimal (-90 a 90, -180 a 180)
- **Optimización**: El backend debe implementar el algoritmo de optimización (TSP, VRP, etc.)

## 🐛 Troubleshooting

### Error de conexión
- Verificar que el backend esté corriendo
- Verificar la URL en `AuthService` (usar IP local en emulador Android: `10.0.2.2`)
- En iOS usar la IP real de la máquina

### Token no se guarda
- Verificar que el backend devuelve el campo `token`, `access`, o `access_token`
- Revisar logs en consola

### Pedidos no se cargan
- Verificar que el endpoint `/api/pedidos` devuelve un array o un objeto con campo `pedidos`/`results`
