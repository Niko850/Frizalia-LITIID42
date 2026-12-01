import 'package:flutter/material.dart';
import 'package:frizalia/Services/api_service.dart';
import 'package:frizalia/Utils/app_colors.dart';

class MisOrdenesScreen extends StatelessWidget {
  const MisOrdenesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.fondo,
    appBar: AppBar(title: const Text('Mis pedidos')),
    body: const ListaSolicitudes(),
  );
}

// Compartido entre el historial y el panel de pedidos recientes.
class ListaSolicitudes extends StatefulWidget {
  final int? limite;
  const ListaSolicitudes({super.key, this.limite});

  @override
  State<ListaSolicitudes> createState() => _ListaSolicitudesState();
}

class _ListaSolicitudesState extends State<ListaSolicitudes> {
  List<Map<String, dynamic>> _pedidos = [];
  bool _cargando = true;
  bool _enviando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    if (!mounted) return;
    setState(() { _cargando = true; _error = null; });
    try {
      final pedidos = await ApiService.instance.obtenerMisSolicitudes();
      if (!mounted) return;
      setState(() => _pedidos = pedidos);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _cancelar(int id, String folio) async {
    if (_enviando) return;
    var motivo = '';
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Cancelar $folio'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('El negocio revisará tu solicitud de cancelación.'),
          const SizedBox(height: 12),
          TextField(maxLength: 1000, maxLines: 3,
            decoration: const InputDecoration(labelText: 'Motivo de cancelación'),
            onChanged: (valor) => motivo = valor.trim()),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Volver')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Solicitar')),
        ],
      ),
    );
    if (!mounted || confirmar != true || _enviando) return;
    if (motivo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Indica un motivo.')));
      return;
    }
    setState(() => _enviando = true);
    try {
      await ApiService.instance.cancelarSolicitud(idSolicitud: id, motivo: motivo);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cancelación solicitada.')));
      await _cargar();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  String _estado(String estado) => switch (estado) {
    'PENDIENTE' => 'Pendiente',
    'ACEPTADA' => 'Aceptada',
    'EN_PREPARACION' => 'En preparación',
    'LISTA' => 'Lista para recoger',
    'ENTREGADA' => 'Entregada',
    'RECHAZADA' => 'Rechazada',
    'CANCELADA' => 'Cancelada',
    _ => estado,
  };

  Color _colorEstado(String estado) => switch (estado) {
    'ENTREGADA' || 'LISTA' => Colors.green.shade800,
    'CANCELADA' || 'RECHAZADA' => Colors.red.shade700,
    'PENDIENTE' => Colors.orange.shade900,
    _ => AppColors.rosaFuerte,
  };

  String _fecha(dynamic valor) {
    final fecha = DateTime.tryParse('$valor')?.toLocal();
    if (fecha == null) return 'Fecha no disponible';
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(fecha.day)}/${dos(fecha.month)}/${fecha.year} · ${dos(fecha.hour)}:${dos(fecha.minute)}';
  }

  Widget _tarjeta(Map<String, dynamic> pedido) {
    final id = int.tryParse('${pedido['id_solicitud']}');
    final folio = '${pedido['folio'] ?? 'Pedido #$id'}';
    final estado = '${pedido['estado'] ?? ''}';
    final cancelacion = '${pedido['estado_cancelacion'] ?? 'NINGUNA'}';
    final total = double.tryParse('${pedido['total']}') ?? 0;
    final productos = (pedido['productos'] is List ? pedido['productos'] as List : []).whereType<Map>();
    final puedeCancelar =
        (estado == 'PENDIENTE' || estado == 'ACEPTADA') &&
        cancelacion != 'SOLICITADA' && cancelacion != 'APROBADA';
    final textoCancelacion = switch (cancelacion) {
      'SOLICITADA' => 'Cancelación pendiente de revisión',
      'APROBADA' => 'Cancelación aprobada',
      'RECHAZADA' => 'Cancelación rechazada',
      _ => '',
    };
    final motivo = '${pedido['motivo_cancelacion'] ?? ''}';
    final rechazo = '${pedido['motivo_rechazo'] ?? ''}';
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Expanded(child: Text(folio, style: const TextStyle(fontWeight: FontWeight.bold))),
            Flexible(child: Text(_estado(estado), textAlign: TextAlign.end, style: TextStyle(color: _colorEstado(estado), fontWeight: FontWeight.bold)))]),
          const SizedBox(height: 8),
          Text(_fecha(pedido['fecha_solicitud']), style: const TextStyle(color: AppColors.gris)),
          if (pedido['minutos_llegada'] != null) Text('Llegada indicada: ${pedido['minutos_llegada']} min'),
          const SizedBox(height: 8),
          for (final p in productos) Text('${p['cantidad']} × ${p['nombre_producto'] ?? 'Producto'}'),
          if (textoCancelacion.isNotEmpty) ...[
            const SizedBox(height: 8), Text(textoCancelacion, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (motivo.isNotEmpty) Text('Motivo: $motivo'),
          ],
          if (estado == 'RECHAZADA' && rechazo.isNotEmpty) Text('Motivo del rechazo: $rechazo'),
          const Divider(),
          Row(children: [const Expanded(child: Text('Total')), Text('\$${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))]),
          if (puedeCancelar && id != null) OutlinedButton.icon(
            onPressed: _enviando || _cargando ? null : () => _cancelar(id, folio),
            icon: const Icon(Icons.close), label: const Text('Solicitar cancelación')),
        ],
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pedidos = widget.limite == null ? _pedidos : _pedidos.take(widget.limite!).toList();
    if (_cargando && _pedidos.isEmpty) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(padding: const EdgeInsets.all(16), physics: const AlwaysScrollableScrollPhysics(), children: [
        Row(children: [const Expanded(child: Text('Estado de tus pedidos')), IconButton(onPressed: _cargando || _enviando ? null : _cargar, icon: const Icon(Icons.refresh), tooltip: 'Actualizar')]),
        if (_cargando) const LinearProgressIndicator(),
        if (_error != null) ...[Text(_error!), TextButton(onPressed: _cargar, child: const Text('Reintentar'))],
        if (_error == null && pedidos.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Aún no tienes pedidos.'))),
        for (final pedido in pedidos) _tarjeta(pedido),
      ]),
    );
  }
}
