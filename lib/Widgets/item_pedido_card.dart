import 'package:flutter/material.dart';
import 'package:frizalia/Models/producto.dart';
import 'package:frizalia/Utils/app_colors.dart';

class ItemPedidoCard extends StatelessWidget {
  const ItemPedidoCard({
    super.key,
    required this.producto,
    required this.cantidad,
    required this.onDisminuir,
    required this.onAumentar,
  });

  final Producto producto;
  final int cantidad;
  final VoidCallback? onDisminuir;
  final VoidCallback? onAumentar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borde),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.rosaSuave,
              borderRadius: BorderRadius.circular(12),
            ),
            child: producto.imagenUrl == null
                ? Text(producto.imagen, style: const TextStyle(fontSize: 27))
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      producto.imagenUrl!,
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Text(producto.imagen, style: const TextStyle(fontSize: 27)),
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(producto.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                if (producto.presentacion.isNotEmpty)
                  Text(producto.presentacion, style: const TextStyle(color: AppColors.gris, fontSize: 12)),
                Text('\$${producto.precio.toStringAsFixed(2)} c/u',
                    style: const TextStyle(color: AppColors.gris, fontSize: 12)),
                Text('\$${(producto.precio * cantidad).toStringAsFixed(2)}',
                    style: const TextStyle(color: AppColors.rosaFuerte, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          IconButton(
            tooltip: cantidad == 1 ? 'Eliminar' : 'Disminuir cantidad',
            onPressed: onDisminuir,
            icon: Icon(cantidad == 1 ? Icons.delete_outline : Icons.remove),
          ),
          Text('$cantidad', style: const TextStyle(fontWeight: FontWeight.bold)),
          IconButton(
            tooltip: 'Aumentar cantidad',
            onPressed: onAumentar,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
