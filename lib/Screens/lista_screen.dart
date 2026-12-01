import 'package:flutter/material.dart';
import 'package:frizalia/Models/producto.dart';
import 'package:frizalia/Utils/app_colors.dart';
import 'package:frizalia/Widgets/item_pedido_card.dart';

class ListaScreen extends StatefulWidget {
  final List<Producto> productos;
  final Map<int, int> cantidades;
  final double subtotal;
  final ValueChanged<Producto> onDisminuir;
  final ValueChanged<Producto> onAumentar;
  final VoidCallback onBuscar;
  final ValueChanged<bool>? onEnviando;
  final Future<String> Function(int minutosLlegada) onSolicitar;
  const ListaScreen({
    super.key,
    required this.productos,
    required this.cantidades,
    required this.subtotal,
    required this.onDisminuir,
    required this.onAumentar,
    required this.onBuscar,
    this.onEnviando,
    required this.onSolicitar,
  });

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  bool _enviando = false;

  @override
  Widget build(BuildContext context) {
    final totalUnidades = widget.cantidades.values.fold<int>(
      0,
      (sum, quantity) => sum + quantity,
    );

    return PopScope(
      canPop: !_enviando,
      child: Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.texto,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Mi pedido',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.borde),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.productos.length} ${widget.productos.length == 1 ? 'producto' : 'productos'} · $totalUnidades unidades',
                style: const TextStyle(
                  color: AppColors.gris,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: widget.productos.isEmpty
                    ? _listaVacia()
                    : ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: widget.productos.length,
                        separatorBuilder: (ctx, idx) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final producto = widget.productos[index];
                          final cantidad = widget.cantidades[producto.id] ?? 0;
                          return ItemPedidoCard(
                            producto: producto,
                            cantidad: cantidad,
                            onDisminuir: _enviando ? null : () => widget.onDisminuir(producto),
                            onAumentar: _enviando || cantidad >= producto.stock
                                ? null : () => widget.onAumentar(producto),
                          );
                        },
                      ),
              ),
              if (widget.productos.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borde),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total del pedido',
                        style: TextStyle(
                          color: AppColors.texto,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${widget.subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.texto,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _enviando ? null : _solicitarRecogida,
                    icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                    label: Text(_enviando ? 'Enviando...' : 'Solicitar recogida'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.rosaFuerte,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _listaVacia() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              color: AppColors.rosaSuave,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_basket_outlined,
              size: 42,
              color: AppColors.rosaFuerte,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Tu lista está vacía',
            style: TextStyle(
              color: AppColors.texto,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Agrega tus sabores favoritos para comenzar.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.gris),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _enviando ? null : widget.onBuscar,
            icon: const Icon(Icons.search),
            label: const Text('Explorar productos'),
          ),
        ],
      ),
    );
  }

  Future<void> _solicitarRecogida() async {
    if (_enviando || widget.productos.isEmpty) return;
    int minutos = 20;
    final elegido = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Solicitar recogida'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('¿En cuántos minutos llegarás al local?'),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: '20',
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                suffixText: 'min',
                helperText: 'Entre 1 y 180 minutos',
              ),
              onChanged: (valor) => minutos = int.tryParse(valor.trim()) ?? 0,
            ),
            const SizedBox(height: 12),
            const Text('El pedido se paga en caja. El negocio debe aceptarlo.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (minutos < 1 || minutos > 180) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('Ingresa de 1 a 180 minutos.')),
                );
                return;
              }
              Navigator.pop(dialogContext, minutos);
            },
            child: const Text('Enviar solicitud'),
          ),
        ],
      ),
    );
    if (!mounted || elegido == null || _enviando) return;
    setState(() => _enviando = true);
    widget.onEnviando?.call(true);
    try {
      final folio = await widget.onSolicitar(elegido);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.check_circle_outline, color: Colors.green),
          title: const Text('Solicitud registrada'),
          content: Text('Folio: $folio\nEstado: Pendiente de aceptación.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _enviando = false);
        widget.onEnviando?.call(false);
      }
    }
  }
}
