import 'package:flutter/material.dart';
import 'package:frizalia/Models/producto.dart';
import 'package:frizalia/Utils/app_colors.dart';
import 'package:frizalia/Widgets/estado_vacio.dart';

class ProductosGrid extends StatefulWidget {
  final List<Producto> productos;
  final Function(Producto) onAgregar;
  final Set<int> idsFavoritos;
  final void Function(int)? onToggleFavorito;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  const ProductosGrid({
    super.key,
    required this.productos,
    required this.onAgregar,
    this.idsFavoritos = const {},
    this.onToggleFavorito,
    this.isLoading = false,
    this.error,
    this.onRetry,
  });

  @override
  State<ProductosGrid> createState() => _ProductosGridState();
}

class _ProductosGridState extends State<ProductosGrid> {
  Widget _contenidoImagenProducto(Producto producto) {
    if (producto.imagenUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.network(
          producto.imagenUrl!,
          width: double.infinity,
          height: 115,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _iconoProducto(producto),
        ),
      );
    }

    return _iconoProducto(producto);
  }

  Widget _iconoProducto(Producto producto) {
    return Text(producto.imagen, style: const TextStyle(fontSize: 58));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.productos.isEmpty && widget.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (widget.productos.isEmpty && widget.error != null) {
      return Column(
        children: [
          EstadoVacioWidget(
            icono: Icons.wifi_off_outlined,
            titulo: 'No se pudo cargar el catálogo',
            descripcion: widget.error!,
          ),
          if (widget.onRetry != null)
            TextButton.icon(
              onPressed: widget.onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
        ],
      );
    }

    if (widget.productos.isEmpty) {
      return const EstadoVacioWidget(
        icono: Icons.icecream_outlined,
        titulo: '0 productos disponibles',
        descripcion: 'Todavía no hay productos registrados.',
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.productos.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 255,
      ),
      itemBuilder: (context, index) {
        final producto = widget.productos[index];

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borde),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 115,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: index.isEven
                      ? AppColors.rosaSuave
                      : AppColors.amarilloSuave,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(child: _contenidoImagenProducto(producto)),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: widget.idsFavoritos.contains(producto.id)
                              ? 'Quitar de favoritos'
                              : 'Agregar a favoritos',
                          onPressed: widget.onToggleFavorito == null
                              ? null
                              : () => widget.onToggleFavorito!(producto.id),
                          icon: Icon(
                            widget.idsFavoritos.contains(producto.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                          color: AppColors.rosaFuerte,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Text(
                producto.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.texto,
                ),
              ),

              Text(
                producto.presentacion.isEmpty
                    ? producto.descripcion
                    : producto.presentacion,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.gris, fontSize: 12),
              ),

              const Spacer(),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$${producto.precio.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  InkWell(
                    onTap: () => widget.onAgregar(producto),
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.amarillo,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.add),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
