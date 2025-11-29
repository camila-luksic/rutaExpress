import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/pedido.dart';

class MapaRutaOSMScreen extends StatefulWidget {
  final List<Map<String, dynamic>> ruta;
  final List<Pedido> pedidos;

  const MapaRutaOSMScreen({
    super.key,
    required this.ruta,
    required this.pedidos,
  });

  @override
  State<MapaRutaOSMScreen> createState() => _MapaRutaOSMScreenState();
}

class _MapaRutaOSMScreenState extends State<MapaRutaOSMScreen> {
  final MapController _mapController = MapController();
  late LatLng _initialPosition;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  void _initializeMap() {
    if (widget.ruta.isEmpty) {
      _initialPosition = const LatLng(-17.7830, -63.1821); // Santa Cruz
    } else {
      final firstStop = widget.ruta.first;
      _initialPosition = LatLng(
        (firstStop['lat'] ?? -17.7830).toDouble(),
        (firstStop['lng'] ?? -63.1821).toDouble(),
      );
    }
  }

  List<Marker> _buildMarkers() {
    return widget.ruta.asMap().entries.map((entry) {
      final index = entry.key;
      final parada = entry.value;
      final lat = (parada['lat'] ?? 0.0).toDouble();
      final lng = (parada['lng'] ?? 0.0).toDouble();
      final pedido = _findPedido(parada);

      Color color;
      if (index == 0) {
        color = Colors.green; // Inicio
      } else if (index == widget.ruta.length - 1) {
        color = Colors.red; // Fin
      } else {
        color = Colors.blue; // Intermedios
      }

      return Marker(
        point: LatLng(lat, lng),
        width: 80,
        height: 80,
        child: GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('${index + 1}. ${pedido?.nombreCliente ?? "Cliente"}'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pedido?.direccionEntrega ?? 'Sin dirección'),
                    const SizedBox(height: 8),
                    Text(
                      'Coords: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            );
          },
          child: Column(
            children: [
              Icon(Icons.location_on, color: color, size: 40),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color, width: 2),
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  List<LatLng> _buildPolylinePoints() {
    return widget.ruta.map((parada) {
      return LatLng(
        (parada['lat'] ?? 0.0).toDouble(),
        (parada['lng'] ?? 0.0).toDouble(),
      );
    }).toList();
  }

  Pedido? _findPedido(dynamic parada) {
    if (parada is! Map) return null;
    final lat = parada['lat'];
    final lng = parada['lng'];
    if (lat == null || lng == null) return null;

    return widget.pedidos.firstWhere(
      (p) => (p.lat - lat).abs() < 0.0001 && (p.lng - lng).abs() < 0.0001,
      orElse: () => Pedido(
        nombreCliente: 'Desconocido',
        direccionEntrega: 'Sin dirección',
        lat: lat.toDouble(),
        lng: lng.toDouble(),
      ),
    );
  }

  void _fitBounds() {
    if (widget.ruta.isEmpty) return;

    double minLat = widget.ruta.first['lat'].toDouble();
    double maxLat = widget.ruta.first['lat'].toDouble();
    double minLng = widget.ruta.first['lng'].toDouble();
    double maxLng = widget.ruta.first['lng'].toDouble();

    for (final parada in widget.ruta) {
      final lat = parada['lat'].toDouble();
      final lng = parada['lng'].toDouble();
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lng < minLng) minLng = lng;
      if (lng > maxLng) maxLng = lng;
    }

    final bounds = LatLngBounds(
      LatLng(minLat, minLng),
      LatLng(maxLat, maxLng),
    );

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(50),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Ruta'),
        actions: [
          IconButton(
            icon: const Icon(Icons.center_focus_strong),
            onPressed: _fitBounds,
            tooltip: 'Centrar mapa',
          ),
        ],
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _initialPosition,
          initialZoom: 13,
          onMapReady: () {
            Future.delayed(const Duration(milliseconds: 500), _fitBounds);
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.rutaexpress.app',
          ),
          if (widget.ruta.length > 1)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: _buildPolylinePoints(),
                  color: Colors.deepPurple,
                  strokeWidth: 4,
                  borderColor: Colors.deepPurple.withOpacity(0.3),
                  borderStrokeWidth: 6,
                ),
              ],
            ),
          MarkerLayer(markers: _buildMarkers()),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'legend',
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Leyenda'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLegendItem(Colors.green, 'Inicio'),
                  _buildLegendItem(Colors.blue, 'Paradas'),
                  _buildLegendItem(Colors.red, 'Destino final'),
                  const SizedBox(height: 8),
                  const Text(
                    'La línea morada muestra el orden de entrega optimizado.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Powered by OpenStreetMap',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cerrar'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.info_outline),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(Icons.location_on, color: color, size: 20),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
