import 'package:flutter/material.dart';
import 'package:frizalia/Models/producto.dart';
import 'package:frizalia/Utils/app_colors.dart';

class HomeView extends StatelessWidget {
  final List<Producto> productos;
  final VoidCallback verTodos;
  final Widget listadoProductos;

  const HomeView({
    super.key,
    required this.productos,
    required this.verTodos,
    required this.listadoProductos,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 88),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FRIZALIA PALETERÍA',
                    style: TextStyle(
                      color: AppColors.rosaFuerte,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 7),

                  Text(
                    'Inicio',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: AppColors.texto,
                    ),
                  ),
                ],
              ),
            ),
            Image.asset('assets/logo_frizalia.png', width: 60),
          ],
        ),

        const SizedBox(height: 30),

        Container(
          padding: const EdgeInsets.all(23),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            gradient: const LinearGradient(
              colors: [Color(0xFFF9BBD7), Color(0xFFFFDDD0), Color(0xFFFFF0BC)],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FRIZALIA',
                      style: TextStyle(
                        color: AppColors.rosaFuerte,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      '${productos.length} productos disponibles',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.texto,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Descubre nuestros sabores',
                      style: TextStyle(color: AppColors.gris),
                    ),
                  ],
                ),
              ),
              const Text('🍦', style: TextStyle(fontSize: 60)),
            ],
          ),
        ),

        const SizedBox(height: 30),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Productos',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.texto,
              ),
            ),
            TextButton(
              onPressed: verTodos,
              child: const Text(
                'Ver todos',
                style: TextStyle(color: AppColors.rosaFuerte),
              ),
            ),
          ],
        ),

        const SizedBox(height: 15),

        listadoProductos,
      ],
    );
  }
}
