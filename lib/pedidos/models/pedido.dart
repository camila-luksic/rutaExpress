class Pedido {
  final int? id;
  final String nombreCliente;
  final String direccionEntrega;
  final double lat;
  final double lng;

  Pedido({
    this.id,
    required this.nombreCliente,
    required this.direccionEntrega,
    required this.lat,
    required this.lng,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'],
      nombreCliente: json['nombre_cliente'] ?? '',
      direccionEntrega: json['direccion_entrega'] ?? '',
      lat: (json['lat'] ?? 0.0).toDouble(),
      lng: (json['lng'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre_cliente': nombreCliente,
      'direccion_entrega': direccionEntrega,
      'lat': lat,
      'lng': lng,
    };
  }
}
