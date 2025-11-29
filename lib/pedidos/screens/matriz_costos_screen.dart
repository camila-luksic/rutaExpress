import 'package:flutter/material.dart';
import '../services/ruta_service.dart';

class MatrizCostosScreen extends StatefulWidget {
  final RutaService rutaService;

  const MatrizCostosScreen({super.key, required this.rutaService});

  @override
  State<MatrizCostosScreen> createState() => _MatrizCostosScreenState();
}

class _MatrizCostosScreenState extends State<MatrizCostosScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;
  bool _mostrarTiempo = false; // false = distancia, true = tiempo

  @override
  void initState() {
    super.initState();
    _cargarMatriz();
  }

  Future<void> _cargarMatriz() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await widget.rutaService.obtenerMatrizCostos();
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Matriz de Costos'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarMatriz,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                      const SizedBox(height: 16),
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _cargarMatriz,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _data == null
                  ? const Center(child: Text('No hay datos disponibles'))
                  : _buildContent(),
    );
  }

  Widget _buildContent() {
    final pyme = _data!['pyme'];
    final nodos = List<String>.from(_data!['nodos'] ?? []);
    final matrizCompleta = _data!['matriz_costos_completa'] as List<dynamic>;
    final totalPedidos = _data!['total_pedidos'] ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info de la PYME
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade700],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.store, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pyme['nombre'] ?? 'PYME',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Base de operaciones',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.delivery_dining, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '$totalPedidos pedidos pendientes',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Toggle distancia/tiempo
          Row(
            children: [
              const Text(
                'Matriz de Costos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    _buildToggleButton('Distancia', !_mostrarTiempo, () {
                      setState(() => _mostrarTiempo = false);
                    }),
                    _buildToggleButton('Tiempo', _mostrarTiempo, () {
                      setState(() => _mostrarTiempo = true);
                    }),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _mostrarTiempo ? 'Valores en minutos' : 'Valores en kilómetros',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),

          // Matriz
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(16),
              child: _buildMatriz(nodos, matrizCompleta),
            ),
          ),
          const SizedBox(height: 24),

          // Leyenda
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.deepPurple),
                      SizedBox(width: 8),
                      Text(
                        'Leyenda',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildLeyendaItem(Colors.deepPurple.shade100, 'Base (PYME)'),
                  const SizedBox(height: 8),
                  _buildLeyendaItem(Colors.grey.shade300, 'Diagonal (mismo nodo)'),
                  const SizedBox(height: 8),
                  _buildLeyendaItem(Colors.green.shade100, 'Distancia corta (< 2 km)'),
                  const SizedBox(height: 8),
                  _buildLeyendaItem(Colors.orange.shade100, 'Distancia media (2-4 km)'),
                  const SizedBox(height: 8),
                  _buildLeyendaItem(Colors.red.shade100, 'Distancia larga (> 4 km)'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildMatriz(List<String> nodos, List<dynamic> matriz) {
    final matrizBasePedidos = _data!['matriz_base_a_pedidos'] as Map<String, dynamic>?;
    final matrizEntrePedidos = _data!['matriz_entre_pedidos'] as Map<String, dynamic>?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          children: [
            _buildCeldaHeader('→'),
            ...nodos.map((nodo) => _buildCeldaHeader(_abreviarNodo(nodo))),
          ],
        ),
        // Data rows
        ...List.generate(nodos.length, (i) {
          return Row(
            children: [
              _buildCeldaHeader(_abreviarNodo(nodos[i])),
              ...List.generate(nodos.length, (j) {
                double valor;
                
                if (_mostrarTiempo) {
                  // Obtener tiempo
                  valor = _obtenerTiempo(i, j, matrizBasePedidos, matrizEntrePedidos);
                } else {
                  // Obtener distancia de la matriz completa
                  valor = (matriz[i][j] as num).toDouble();
                }
                
                return _buildCeldaValor(valor, i == j, i == 0 || j == 0);
              }),
            ],
          );
        }),
      ],
    );
  }

  double _obtenerTiempo(int i, int j, Map<String, dynamic>? basePedidos, Map<String, dynamic>? entrePedidos) {
    if (i == j) return 0.0;
    
    // De base a pedido (i=0)
    if (i == 0 && basePedidos != null) {
      final pedidoId = j.toString();
      if (basePedidos.containsKey(pedidoId)) {
        return (basePedidos[pedidoId]['tiempo_min'] as num).toDouble();
      }
    }
    
    // De pedido a base (j=0)
    if (j == 0 && basePedidos != null) {
      final pedidoId = i.toString();
      if (basePedidos.containsKey(pedidoId)) {
        return (basePedidos[pedidoId]['tiempo_min'] as num).toDouble();
      }
    }
    
    // Entre pedidos
    if (entrePedidos != null) {
      final origenId = i.toString();
      final destinoId = j.toString();
      if (entrePedidos.containsKey(origenId) && 
          entrePedidos[origenId] is Map &&
          (entrePedidos[origenId] as Map).containsKey(destinoId)) {
        return ((entrePedidos[origenId] as Map)[destinoId]['tiempo_min'] as num).toDouble();
      }
    }
    
    return 0.0;
  }

  String _abreviarNodo(String nodo) {
    if (nodo.contains('Base')) return 'Base';
    if (nodo.contains('Pedido')) {
      final match = RegExp(r'Pedido (\d+)').firstMatch(nodo);
      if (match != null) return 'P${match.group(1)}';
    }
    return nodo.length > 6 ? '${nodo.substring(0, 5)}.' : nodo;
  }

  Widget _buildCeldaHeader(String texto) {
    return Container(
      width: 60,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        border: Border.all(color: Colors.deepPurple.shade200),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          color: Colors.deepPurple.shade700,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildCeldaValor(double valor, bool esDiagonal, bool esBase) {
    Color bgColor;
    
    if (esDiagonal) {
      bgColor = Colors.grey.shade300;
    } else if (esBase) {
      bgColor = Colors.deepPurple.shade50;
    } else if (valor < 2) {
      bgColor = Colors.green.shade50;
    } else if (valor < 4) {
      bgColor = Colors.orange.shade50;
    } else {
      bgColor = Colors.red.shade50;
    }

    return Container(
      width: 60,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        valor.toStringAsFixed(2),
        style: TextStyle(
          fontSize: 11,
          fontWeight: esDiagonal ? FontWeight.normal : FontWeight.w500,
          color: esDiagonal ? Colors.grey.shade500 : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildLeyendaItem(Color color, String texto) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade300),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          texto,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}
