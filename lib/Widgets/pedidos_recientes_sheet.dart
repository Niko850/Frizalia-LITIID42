import 'package:flutter/material.dart';
import 'package:frizalia/Screens/mis_ordenes_screen.dart';
import 'package:frizalia/Utils/app_colors.dart';

Future<void> mostrarPedidosRecientesSheet({
  required BuildContext context,
  void Function(String mensaje)? onMensaje,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.fondo,
    showDragHandle: true,
    builder: (ctx) => SizedBox(
      height: MediaQuery.sizeOf(ctx).height * .72,
      child: Column(children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(children: [
          const Expanded(child: Text('Pedidos recientes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
        ])),
        const Expanded(child: ListaSolicitudes(limite: 5)),
      ]),
    ),
  );
}
