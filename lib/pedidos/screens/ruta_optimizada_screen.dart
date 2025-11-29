import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../screens/mapa_ruta_screen.dart';
import '../screens/mapa_ruta_osm_screen.dart';

class RutaOptimizadaScreen extends StatefulWidget {
  final List<dynamic> rutas;
  final List<Pedido> pedidos;

  const RutaOptimizadaScreen({
    super.key,
    required this.rutas,
    required this.pedidos,
  });

  @override
  State<RutaOptimizadaScreen> createState() => _RutaOptimizadaScreenState();
}

class _RutaOptimizadaScreenState extends State<RutaOptimizadaScreen> {
  int _rutaSeleccionada = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.rutas.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Rutas'),
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.map_outlined,
                size: 80,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'No hay rutas disponibles',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final ruta = widget.rutas[_rutaSeleccionada];
    final paradas = ruta['paradas'] ?? [];
    final distanciaTotal = ruta['distancia_total_km'] ?? 0.0;
    final tiempoEstimado = ruta['tiempo_estimado_min'] ?? 0.0;
    final fecha = ruta['fecha'] ?? '';
    final estado = ruta['estado'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text('Ruta ${_rutaSeleccionada + 1} de ${widget.rutas.length}'),
        elevation: 0,
        actions: [
          if (widget.rutas.length > 1)
            PopupMenuButton<int>(
              icon: const Icon(Icons.list),
              tooltip: 'Seleccionar Ruta',
              onSelected: (index) {
                setState(() => _rutaSeleccionada = index);
              },
              itemBuilder: (context) => List.generate(
                widget.rutas.length,
                (index) => PopupMenuItem(
                  value: index,
                  child: Row(
                    children: [
                      Icon(
                        Icons.route,
                        color: index == _rutaSeleccionada
                            ? Colors.deepPurple
                            : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text('Ruta ${index + 1}'),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Card de resumen con gradiente
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.route, color: Colors.white, size: 28),
                      SizedBox(width: 8),
                      Text(
                        'Resumen de la Ruta',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$fecha - $estado',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatCard(
                        icon: Icons.straighten,
                        label: 'Distancia',
                        value: '${distanciaTotal.toStringAsFixed(1)} km',
                      ),
                      _buildStatCard(
                        icon: Icons.access_time,
                        label: 'Tiempo',
                        value: '${tiempoEstimado.toStringAsFixed(0)} min',
                      ),
                      _buildStatCard(
                        icon: Icons.location_on,
                        label: 'Paradas',
                        value: '${paradas.length}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Lista de paradas
          Expanded(
            child: paradas.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.map_outlined,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay paradas en esta ruta',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: paradas.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (context, index) {
                      final parada = paradas[index];
                      final pedido = parada['pedido'];
                      final orden = parada['orden'];
                      final distancia = parada['distancia_desde_anterior_km'] ?? 0.0;
                      final tiempo = parada['tiempo_desde_anterior_min'] ?? 0.0;
                      final isFirst = index == 0;
                      final isLast = index == paradas.length - 1;
                      
                      return Stack(
                        children: [
                          // Línea conectora
                          if (!isLast)
                            Positioned(
                              left: 35,
                              top: 70,
                              bottom: -10,
                              child: Container(
                                width: 2,
                                color: Colors.deepPurple.shade200,
                              ),
                            ),
                          // Card del pedido
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isFirst
                                      ? Colors.green.shade300
                                      : isLast
                                          ? Colors.red.shade300
                                          : Colors.deepPurple.shade100,
                                  width: 2,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                leading: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: isFirst
                                        ? Colors.green.shade100
                                        : isLast
                                            ? Colors.red.shade100
                                            : Colors.deepPurple.shade100,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        isFirst
                                            ? Icons.play_circle_filled
                                            : isLast
                                                ? Icons.flag
                                                : Icons.location_on,
                                        color: isFirst
                                            ? Colors.green.shade700
                                            : isLast
                                                ? Colors.red.shade700
                                                : Colors.deepPurple.shade700,
                                        size: 24,
                                      ),
                                      Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isFirst
                                              ? Colors.green.shade700
                                              : isLast
                                                  ? Colors.red.shade700
                                                  : Colors.deepPurple.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                title: Text(
                                  pedido?['nombre_cliente'] ?? 'Cliente desconocido',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 16,
                                          color: Colors.grey.shade600,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            pedido?['direccion_entrega'] ?? 'Sin dirección',
                                            style: TextStyle(color: Colors.grey.shade700),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.route,
                                          size: 14,
                                          color: Colors.grey.shade500,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '$distancia km - $tiempo min',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Convertir paradas a formato de ruta para el mapa
                  final rutaParaMapa = paradas.map((p) {
                    final ped = p['pedido'];
                    return {
                      'lat': ped['lat'],
                      'lng': ped['lng'],
                      'nombre_cliente': ped['nombre_cliente'],
                      'direccion_entrega': ped['direccion_entrega'],
                    };
                  }).toList();
                  
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MapaRutaOSMScreen(
                        ruta: List<Map<String, dynamic>>.from(rutaParaMapa),
                        pedidos: widget.pedidos,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.map, size: 24),
                label: const Text(
                  'Ver en Mapa',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }
}
