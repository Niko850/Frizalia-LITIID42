import 'package:flutter/material.dart';
import 'package:frizalia/Models/favorito.dart';
import 'package:frizalia/Models/producto.dart';
import 'package:frizalia/Utils/app_colors.dart';

class FavoritosView extends StatelessWidget {
  const FavoritosView({
    super.key,
    required this.favoritos,
    required this.isLoading,
    required this.onAgregar,
    required this.onExplorar,
    required this.onToggleFavorito,
    required this.onRetry,
    this.error,
  });

  final List<Favorito> favoritos;
  final bool isLoading;
  final String? error;
  final void Function(Producto) onAgregar;
  final VoidCallback onExplorar;
  final void Function(int) onToggleFavorito;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading && favoritos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: onRetry,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          const Text(
            'Mis favoritos',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.texto,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Encuentra tus productos preferidos.',
            style: TextStyle(color: AppColors.gris),
          ),
          const SizedBox(height: 16),
          if (isLoading) const LinearProgressIndicator(),
          if (error != null) ...[
            Text(error!, style: const TextStyle(color: AppColors.texto)),
            TextButton(
              onPressed: isLoading ? null : onRetry,
              child: const Text('Reintentar'),
            ),
          ],
          if (favoritos.isEmpty && error == null) ...[
            const SizedBox(height: 48),
            const Icon(
              Icons.favorite_border,
              size: 58,
              color: AppColors.rosaFuerte,
            ),
            const SizedBox(height: 14),
            const Text(
              'Aún no tienes favoritos',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Agrega tus productos preferidos o realiza tres pedidos del mismo producto.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: onExplorar,
                child: const Text('Explorar productos'),
              ),
            ),
          ],
          for (final favorito in favoritos) _tarjeta(favorito),
        ],
      ),
    );
  }

  Widget _tarjeta(Favorito favorito) {
    final producto = favorito.producto;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borde),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.rosaSuave,
              borderRadius: BorderRadius.circular(13),
            ),
            child: producto.imagenUrl == null
                ? Text(producto.imagen, style: const TextStyle(fontSize: 25))
                : ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.network(
                      producto.imagenUrl!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Text(producto.imagen),
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.texto,
                  ),
                ),
                Text(
                  favorito.frecuenciaPedidos > 0
                      ? 'Pedido ${favorito.frecuenciaPedidos} veces'
                      : 'Agregado manualmente',
                  style: const TextStyle(color: AppColors.gris, fontSize: 12),
                ),
                if (!favorito.puedeAgregarAlCarrito)
                  Text(
                    favorito.disponible ? 'Sin existencias' : 'No disponible',
                    style: const TextStyle(color: AppColors.gris, fontSize: 12),
                  ),
                Text(
                  '\$${producto.precio.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Quitar de favoritos',
            onPressed: isLoading || error != null
                ? null
                : () => onToggleFavorito(producto.id),
            icon: const Icon(Icons.favorite),
            color: AppColors.rosaFuerte,
          ),
          IconButton(
            tooltip: 'Agregar al carrito',
            onPressed: favorito.puedeAgregarAlCarrito
                ? () => onAgregar(producto)
                : null,
            icon: const Icon(Icons.add_shopping_cart_rounded),
            color: AppColors.rosaFuerte,
          ),
        ],
      ),
    );
  }
}
