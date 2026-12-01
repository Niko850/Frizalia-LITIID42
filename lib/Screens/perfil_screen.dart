import 'package:flutter/material.dart';
import 'package:frizalia/Services/api_service.dart';
import 'package:frizalia/Utils/app_colors.dart';
import 'mis_ordenes_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String nombre;
  final String correo;
  final VoidCallback? onCerrarSesion;
  final VoidCallback onFavoritos;
  final ValueChanged<Map<String, dynamic>> onActualizado;

  const ProfileScreen({super.key, required this.nombre, required this.correo,
    this.onCerrarSesion, required this.onFavoritos, required this.onActualizado});

  Future<void> _editar(BuildContext context) async {
    try {
      final cuenta = await ApiService.instance.obtenerPerfil();
      if (!context.mounted) return;
      final resultado = await Navigator.push<Map<String, dynamic>>(context,
        MaterialPageRoute(builder: (_) => _EditarPerfil(cuenta: cuenta)));
      if (resultado != null && context.mounted) onActualizado(resultado);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
      }
    }
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.fondo,
    child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Perfil', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 26),
      const CircleAvatar(radius: 46, backgroundColor: AppColors.avatar,
        child: Icon(Icons.person, size: 54, color: AppColors.rosaFuerte)),
      const SizedBox(height: 16),
      Text(nombre, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Text(correo, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.gris)),
      const SizedBox(height: 28),
      Card(color: Colors.white, child: ListTile(
        leading: const Icon(Icons.receipt_long, color: AppColors.rosaFuerte),
        title: const Text('Mis pedidos'), trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push<void>(context, MaterialPageRoute(builder: (_) => const MisOrdenesScreen())))),
      Card(color: Colors.white, child: ListTile(
        leading: const Icon(Icons.favorite_outline, color: AppColors.rosaFuerte),
        title: const Text('Favoritos'), trailing: const Icon(Icons.chevron_right), onTap: onFavoritos)),
      Card(color: Colors.white, child: ListTile(
        leading: const Icon(Icons.edit_outlined, color: AppColors.rosaFuerte),
        title: const Text('Editar perfil y contraseña'), trailing: const Icon(Icons.chevron_right),
        onTap: () => _editar(context))),
      const SizedBox(height: 24),
      FilledButton.icon(onPressed: onCerrarSesion,
        style: FilledButton.styleFrom(backgroundColor: AppColors.amarillo, foregroundColor: AppColors.texto,
          minimumSize: const Size.fromHeight(50)),
        icon: const Icon(Icons.logout), label: const Text('Cerrar sesión')),
    ]),
  );
}

class _EditarPerfil extends StatefulWidget {
  final Map<String, dynamic> cuenta;
  const _EditarPerfil({required this.cuenta});
  @override
  State<_EditarPerfil> createState() => _EditarPerfilState();
}

class _EditarPerfilState extends State<_EditarPerfil> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nombre, _correo, _telefono;
  final _actual = TextEditingController();
  final _nueva = TextEditingController();
  final _confirmar = TextEditingController();
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: '${widget.cuenta['nombre'] ?? ''}');
    _correo = TextEditingController(text: '${widget.cuenta['correo'] ?? ''}');
    _telefono = TextEditingController(text: '${widget.cuenta['telefono'] ?? ''}');
  }

  @override
  void dispose() {
    for (final c in [_nombre, _correo, _telefono, _actual, _nueva, _confirmar]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando || !_form.currentState!.validate()) return;
    setState(() { _guardando = true; _error = null; });
    try {
      final cuenta = await ApiService.instance.actualizarPerfil(nombre: _nombre.text,
        correo: _correo.text, telefono: _telefono.text, passwordActual: _actual.text,
        passwordNueva: _nueva.text.isEmpty ? null : _nueva.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil actualizado.')));
      setState(() => _guardando = false);
      Navigator.pop(context, cuenta);
    } catch (e) {
      if (mounted) setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _guardando = false; });
    }
  }

  Widget _campo(String etiqueta, TextEditingController controller, {bool secreto = false,
    String? Function(String?)? validar, int? max, TextInputType? teclado}) => Padding(
      padding: const EdgeInsets.only(bottom: 16), child: TextFormField(controller: controller,
        enabled: !_guardando, obscureText: secreto, maxLength: max, keyboardType: teclado,
        validator: validar, decoration: InputDecoration(labelText: etiqueta, border: const OutlineInputBorder())));

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_guardando,
    child: Scaffold(backgroundColor: AppColors.fondo, appBar: AppBar(title: const Text('Editar perfil')),
      body: Form(key: _form, child: ListView(padding: const EdgeInsets.all(20), children: [
        _campo('Nombre', _nombre, max: 100, validar: (v) => v == null || v.trim().isEmpty ? 'Introduce tu nombre' : null),
        _campo('Correo', _correo, max: 150, teclado: TextInputType.emailAddress,
          validar: (v) => !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim() ?? '') ? 'Correo no válido' : null),
        _campo('Teléfono (opcional)', _telefono, max: 20, teclado: TextInputType.phone),
        const Divider(),
        _campo('Contraseña actual', _actual, secreto: true, validar: (v) => v == null || v.isEmpty ? 'Introduce tu contraseña actual' : null),
        _campo('Nueva contraseña (opcional)', _nueva, secreto: true,
          validar: (v) => (v ?? '').isNotEmpty && v!.length < 8 ? 'Mínimo 8 caracteres' : null),
        _campo('Confirmar nueva contraseña', _confirmar, secreto: true,
          validar: (v) => v != _nueva.text ? 'Las contraseñas no coinciden' : null),
        if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_error!, style: const TextStyle(color: Colors.red))),
        FilledButton(onPressed: _guardando ? null : _guardar,
          child: Text(_guardando ? 'Guardando...' : 'Guardar cambios')),
      ]))),
  );
}
