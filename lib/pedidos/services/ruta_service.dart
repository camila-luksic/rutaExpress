import 'dart:convert';
import 'package:http/http.dart' as http;

class RutaService {
  final String baseUrl;
  final String token;

  RutaService({
    this.baseUrl = 'https://m7hxb46nzb.us-east-1.awsapprunner.com',
    required this.token,
  });

  Future<Map<String, dynamic>?> crearPedido({
    required String nombreCliente,
    required String direccionEntrega,
    required double lat,
    required double lng,
  }) async {
    final url = Uri.parse('$baseUrl/api/pedidos/');
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode({
        'nombre_cliente': nombreCliente,
        'direccion_entrega': direccionEntrega,
        'lat': lat,
        'lng': lng,
      }),
    );

    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return jsonDecode(resp.body);
    }
    return null;
  }

  Future<List<dynamic>?> obtenerPedidos() async {
    final url = Uri.parse('$baseUrl/api/pedidos');
    final resp = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      return data is List ? data : data['pedidos'] ?? data['results'] ?? [];
    }
    return null;
  }

  Future<List<dynamic>?> obtenerRutas() async {
    final url = Uri.parse('$baseUrl/api/rutas/');
    final resp = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      return data is List ? data : [];
    }
    return null;
  }

  Future<Map<String, dynamic>?> optimizarRutas() async {
    final url = Uri.parse('$baseUrl/api/rutas/optimizar/');
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return jsonDecode(resp.body);
    }
    return null;
  }

  Future<Map<String, dynamic>?> obtenerMatrizCostos() async {
    final url = Uri.parse('$baseUrl/api/rutas/matriz-costos/');
    final resp = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    if (resp.statusCode == 200) {
      return jsonDecode(resp.body);
    }
    return null;
  }
}
