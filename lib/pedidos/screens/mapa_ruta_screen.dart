import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/pedido.dart';
import 'dart:async';

class MapaRutaScreen extends StatefulWidget {
  final List<Map<String, dynamic>> ruta;
  final List<Pedido> pedidos;

  const MapaRutaScreen({
    super.key,
    required this.ruta,
    required this.pedidos,
  });

  @override
  State<MapaRutaScreen> createState() => _MapaRutaScreenState();
}

class _MapaRutaScreenState extends State<MapaRutaScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  late LatLng _initialPosition;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  void _initializeMap() {
    if (widget.ruta.isEmpty) {
      _initialPosition = const LatLng(-17.7830, -63.1821); // Santa Cruz por defecto
      return;
    }

    // Posición inicial del primer pedido
    final firstStop = widget.ruta.first;
    _initialPosition = LatLng(
      (firstStop['lat'] ?? -17.7830).toDouble(),
      (firstStop['lng'] ?? -63.1821).toDouble(),
    );

    // Crear marcadores para cada parada
    _markers = widget.ruta.asMap().entries.map((entry) {
      final index = entry.key;
      final parada = entry.value;
      final lat = (parada['lat'] ?? 0.0).toDouble();
      final lng = (parada['lng'] ?? 0.0).toDouble();
      final pedido = _findPedido(parada);

      return Marker(
        markerId: MarkerId('parada_$index'),
        position: LatLng(lat, lng),
        infoWindow: InfoWindow(
          title: '${index + 1}. ${pedido?.nombreCliente ?? "Cliente"}',
          snippet: pedido?.direccionEntrega ?? 'Sin dirección',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          index == 0
              ? BitmapDescriptor.hueGreen // Inicio
              : index == widget.ruta.length - 1
                  ? BitmapDescriptor.hueRed // Fin
                  : BitmapDescriptor.hueBlue, // Intermedios
        ),
      );
    }).toSet();

    // Crear polilínea que conecta todos los puntos
    if (widget.ruta.length > 1) {
      final points = widget.ruta.map((parada) {
        return LatLng(
          (parada['lat'] ?? 0.0).toDouble(),
          (parada['lng'] ?? 0.0).toDouble(),
        );
      }).toList();

      _polylines = {
        Polyline(
          polylineId: const PolylineId('ruta'),
          points: points,
          color: Colors.deepPurple,
          width: 4,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      };
    }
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

  Future<void> _fitBounds() async {
    if (widget.ruta.isEmpty) return;

    final controller = await _controller.future;
    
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
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    controller.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50),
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
      body: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: CameraPosition(
          target: _initialPosition,
          zoom: 13,
        ),
        markers: _markers,
        polylines: _polylines,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
          // Ajustar vista después de crear el mapa
          Future.delayed(const Duration(milliseconds: 500), _fitBounds);
        },
        myLocationButtonEnabled: true,
        compassEnabled: true,
        zoomControlsEnabled: true,
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.small(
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
                        'La línea punteada muestra el orden de entrega optimizado.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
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
        ],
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
