# Configuración Rápida - RutaExpress

## ⚡ Inicio Rápido

### 1. Instalar dependencias
```powershell
cd C:\Users\Camila\Downloads\Operativa\Front\rutaexpress
flutter pub get
```

### 2. Configurar URL del Backend

Edita `lib\auth\services\auth_service.dart` línea 8:
```dart
AuthService({this.baseUrl = 'http://172.29.96.1:8000'})
```

Cambia la IP según tu backend:
- **Backend local (misma máquina)**: `http://localhost:8000`
- **Emulador Android**: `http://10.0.2.2:8000`
- **Dispositivo físico**: `http://TU_IP_LOCAL:8000`

### 3. Ejecutar la app
```powershell
flutter run
```

## 🔑 Endpoints del Backend

Tu app Flutter ahora usa estos endpoints:

### Autenticación
```
POST /api/auth/login
POST /api/auth/register
```

### Pedidos
```
GET  /api/pedidos          # Listar todos los pedidos
POST /api/pedidos          # Crear nuevo pedido
```

### Optimización
```
POST /api/rutas/optimizar  # Optimizar rutas de entrega
```

## 📦 Formato de Datos

### Login Request
```json
{
  "username": "admin_pyme1",
  "password": "123456"
}
```

### Register Request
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

### Login/Register Response (esperado)
```json
{
  "token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  // o cualquiera de estos campos:
  "access": "...",
  "access_token": "..."
}
```

### Crear Pedido Request
```json
{
  "nombre_cliente": "Luis Herrera",
  "direccion_entrega": "Plaza 24 de Septiembre, Centro, Santa Cruz",
  "lat": -17.7830,
  "lng": -63.1821
}
```

### Optimizar Rutas Response (esperado)
```json
{
  "ruta_optimizada": [
    {
      "lat": -17.7830,
      "lng": -63.1821,
      "nombre_cliente": "Luis Herrera",
      "direccion_entrega": "Plaza 24 de Septiembre..."
    },
    ...
  ],
  "distancia_total": 15.5,
  "tiempo_estimado": 45
}
```

## 🛡️ Headers HTTP

Todas las peticiones a `/api/pedidos` y `/api/rutas/optimizar` incluyen:
```
Authorization: Bearer <token>
Content-Type: application/json
```

## 🧪 Flujo de Prueba

1. **Login**: Abre la app → ingresa usuario/contraseña → toca "Entrar"
2. **Home**: Verás pantalla principal con botón "Gestionar Pedidos"
3. **Crear Pedido**: Toca "+" → completa formulario → "Guardar"
4. **Ver Pedidos**: Lista de todos los pedidos creados
5. **Optimizar**: Toca ícono de ruta (🗺️) en AppBar
6. **Ver Ruta**: Orden optimizado con distancia y tiempo

## 📱 Pantallas de la App

```
LoginScreen
    ↓ (login exitoso)
HomeScreen
    ↓ (botón "Gestionar Pedidos")
PedidosScreen
    ├→ Botón "+" → FormularioPedido
    └→ Ícono ruta → RutaOptimizadaScreen
```

## 🐞 Debug

Si hay errores al ejecutar, verifica en consola y revisa:

1. **Error de red**: Backend no está corriendo o URL incorrecta
2. **Error 401**: Token inválido o expirado (vuelve a hacer login)
3. **Error 404**: Endpoint incorrecto (verifica rutas en backend)
4. **Token null**: Respuesta de login no contiene campo `token`/`access`

## 📂 Archivos Principales Creados

```
lib/
├── auth/
│   ├── services/auth_service.dart      ✅ Login, Register, Token
│   └── screens/
│       ├── login.dart                  ✅ Pantalla de login
│       ├── register.dart               ✅ Pantalla de registro
│       └── home_screen.dart            ✅ Pantalla principal
├── services/
│   └── ruta_service.dart               ✅ Pedidos y optimización
├── models/
│   └── pedido.dart                     ✅ Modelo de datos
├── screens/
│   ├── pedidos_screen.dart             ✅ CRUD de pedidos
│   └── ruta_optimizada_screen.dart     ✅ Visualización de ruta
└── main.dart                           ✅ Configuración app
```

## ✨ Características Implementadas

- ✅ Login y Registro
- ✅ Almacenamiento de token (SharedPreferences)
- ✅ Crear pedidos (nombre, dirección, lat, lng)
- ✅ Listar pedidos
- ✅ Optimizar rutas (llamada a API)
- ✅ Visualizar ruta optimizada
- ✅ Cerrar sesión

## 🚀 Próximos Pasos Sugeridos

1. **Backend**: Implementar algoritmo de optimización (TSP/VRP)
2. **Mapas**: Integrar Google Maps o OpenStreetMap
3. **Validación**: Mejorar validación de coordenadas
4. **Edición**: Permitir editar/eliminar pedidos
5. **Múltiples rutas**: Soporte para varios vehículos

---

📄 Ver más detalles en **INSTRUCCIONES.md**
