import 'package:frizalia/Models/producto.dart';

class Favorito {
  final int idFavorito;
  final int idUsuario;
  final Producto producto;
  final String origen;
  final bool activo;
  final bool disponible;
  final int frecuenciaPedidos;
  final DateTime? fechaCreacion;
  final DateTime? fechaActualizacion;

  const Favorito({
    required this.idFavorito,
    required this.idUsuario,
    required this.producto,
    required this.origen,
    required this.activo,
    required this.disponible,
    required this.frecuenciaPedidos,
    this.fechaCreacion,
    this.fechaActualizacion,
  });

  int get idProducto => producto.id;

  bool get esAutomatico => origen == 'AUTOMATICO';

  bool get esManual => origen == 'MANUAL';

  bool get puedeAgregarAlCarrito =>
      activo && disponible && producto.stock > 0;

  factory Favorito.fromJson(Map<String, dynamic> json) {
    return Favorito(
      idFavorito:
          int.tryParse('${json['id_favorito']}') ?? 0,

      idUsuario:
          int.tryParse('${json['id_usuario']}') ?? 0,

      producto: Producto.fromJson(json),

      origen: '${json['origen'] ?? 'MANUAL'}',

      activo: json['activo'] == 1 ||
          json['activo'] == true,

      disponible: json['disponible'] == 1 ||
          json['disponible'] == true,

      frecuenciaPedidos:
          int.tryParse('${json['frecuencia_pedidos']}') ?? 0,

      fechaCreacion: DateTime.tryParse(
        '${json['fecha_creacion'] ?? ''}',
      ),

      fechaActualizacion: DateTime.tryParse(
        '${json['fecha_actualizacion'] ?? ''}',
      ),
    );
  }
}