class CarritoCache {
  CarritoCache._();
  static final CarritoCache instance = CarritoCache._();

  final Map<String, Map<int, int>> _cantidadesPorCorreo = {};

  String _clave(String correo) => correo.trim().toLowerCase();

  void guardarEstado({
    required String correo,
    required Map<int, int> cantidades,
  }) {
    _cantidadesPorCorreo[_clave(correo)] = {
      for (final item in cantidades.entries)
        if (item.value > 0) item.key: item.value,
    };
  }

  Map<int, int> obtenerCantidades(String correo) =>
      Map<int, int>.from(_cantidadesPorCorreo[_clave(correo)] ?? {});

  void limpiarEstado(String correo) {
    _cantidadesPorCorreo.remove(_clave(correo));
  }
}
