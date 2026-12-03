import 'package:frizalia/Models/favorito.dart';
import 'package:frizalia/Services/api_service.dart';

class FavoritosService {
  final ApiService _api = ApiService.instance;

  Future<List<Favorito>> obtenerFavoritos() async {
    return _api.obtenerFavoritos();
  }

  Future<void> agregarFavorito(int idProducto) async {
    await _api.agregarFavorito(idProducto);
  }

  Future<void> eliminarFavorito(int idProducto) async {
    await _api.eliminarFavorito(idProducto);
  }

  Future<void> alternarFavorito({
    required int idProducto,
    required bool esFavorito,
  }) async {
    if (esFavorito) {
      await eliminarFavorito(idProducto);
    } else {
      await agregarFavorito(idProducto);
    }
  }
}