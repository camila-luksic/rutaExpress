import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../services/ruta_service.dart';
import '../models/pedido.dart';
import 'ruta_optimizada_screen.dart';
import 'seleccionar_ubicacion_screen.dart';
import 'matriz_costos_screen.dart';

class PedidosScreen extends StatefulWidget {
  final RutaService rutaService;
  const PedidosScreen({super.key, required this.rutaService});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  List<Pedido> _pedidos = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _cargarPedidos();
  }

  Future<void> _cargarPedidos() async {
    setState(() => _loading = true);
    final data = await widget.rutaService.obtenerPedidos();
    setState(() {
      _loading = false;
      if (data != null) {
        _pedidos = data.map((e) => Pedido.fromJson(e)).toList();
      }
    });
  }

  Future<void> _agregarPedido() async {
    final resultado = await Navigator.of(context).push<Pedido>(
      MaterialPageRoute(
        builder: (_) => _FormularioPedido(rutaService: widget.rutaService),
      ),
    );
    if (resultado != null) {
      _cargarPedidos();
    }
  }

  Future<void> _optimizarRutas() async {
    if (_pedidos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay pedidos para optimizar')),
      );
      return;
    }

    setState(() => _loading = true);
    // Primero optimizar
    final resultadoOpt = await widget.rutaService.optimizarRutas();
    if (resultadoOpt == null) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al optimizar rutas')),
      );
      return;
    }
    
    // Luego obtener las rutas
    final rutas = await widget.rutaService.obtenerRutas();
    setState(() => _loading = false);

    if (rutas != null && rutas.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RutaOptimizadaScreen(
            rutas: rutas,
            pedidos: _pedidos,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encontraron rutas')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.grid_on),
            onPressed: _loading ? null : () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MatrizCostosScreen(rutaService: widget.rutaService),
                ),
              );
            },
            tooltip: 'Matriz de Costos',
          ),
          IconButton(
            icon: const Icon(Icons.route),
            onPressed: _loading ? null : _optimizarRutas,
            tooltip: 'Optimizar Rutas',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pedidos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.delivery_dining_outlined,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hay pedidos',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Agrega tu primer pedido',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _cargarPedidos,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pedidos.length,
                    itemBuilder: (context, index) {
                      final pedido = _pedidos[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple.shade700,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            pedido.nombreCliente,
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
                                    Icons.location_on,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      pedido.direccionEntrega,
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                      ),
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
                                    Icons.gps_fixed,
                                    size: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${pedido.lat.toStringAsFixed(4)}, ${pedido.lng.toStringAsFixed(4)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Icon(
                            Icons.chevron_right,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _agregarPedido,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Pedido'),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }
}

class _FormularioPedido extends StatefulWidget {
  final RutaService rutaService;
  const _FormularioPedido({required this.rutaService});

  @override
  State<_FormularioPedido> createState() => _FormularioPedidoState();
}

class _FormularioPedidoState extends State<_FormularioPedido> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtl = TextEditingController();
  final _direccionCtl = TextEditingController();
  final _latCtl = TextEditingController();
  final _lngCtl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nombreCtl.dispose();
    _direccionCtl.dispose();
    _latCtl.dispose();
    _lngCtl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final resultado = await widget.rutaService.crearPedido(
      nombreCliente: _nombreCtl.text.trim(),
      direccionEntrega: _direccionCtl.text.trim(),
      lat: double.parse(_latCtl.text.trim()),
      lng: double.parse(_lngCtl.text.trim()),
    );
    setState(() => _loading = false);

    if (resultado != null) {
      Navigator.of(context).pop(Pedido.fromJson(resultado));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al crear pedido')),
      );
    }
  }

  Future<void> _abrirMapa() async {
    double? latInicial;
    double? lngInicial;

    // Si ya hay coordenadas ingresadas, usarlas como punto inicial
    if (_latCtl.text.isNotEmpty && _lngCtl.text.isNotEmpty) {
      latInicial = double.tryParse(_latCtl.text);
      lngInicial = double.tryParse(_lngCtl.text);
    }

    final LatLng? ubicacion = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => SeleccionarUbicacionScreen(
          latInicial: latInicial,
          lngInicial: lngInicial,
        ),
      ),
    );

    if (ubicacion != null) {
      setState(() {
        _latCtl.text = ubicacion.latitude.toString();
        _lngCtl.text = ubicacion.longitude.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Pedido'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con icono
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delivery_dining,
                    size: 50,
                    color: Colors.deepPurple.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Información del Cliente',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreCtl,
                decoration: InputDecoration(
                  labelText: 'Nombre del Cliente',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _direccionCtl,
                decoration: InputDecoration(
                  labelText: 'Dirección de Entrega',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                maxLines: 2,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 24),
              const Text(
                'Coordenadas GPS',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Selecciona una ubicación en el mapa',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
              // Botón para abrir el mapa
              Container(
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.deepPurple.shade200,
                    width: 2,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _abrirMapa,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _latCtl.text.isEmpty ? Icons.map_outlined : Icons.map,
                          size: 48,
                          color: Colors.deepPurple.shade700,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _latCtl.text.isEmpty
                              ? 'Toca para seleccionar en el mapa'
                              : 'Ubicación seleccionada',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple.shade700,
                          ),
                        ),
                        if (_latCtl.text.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${double.parse(_latCtl.text).toStringAsFixed(4)}, ${double.parse(_lngCtl.text).toStringAsFixed(4)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _guardar,
                        icon: const Icon(Icons.save),
                        label: const Text(
                          'Guardar Pedido',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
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
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
