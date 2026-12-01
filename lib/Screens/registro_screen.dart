import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:frizalia/Screens/pantalla_principal.dart';
import 'package:frizalia/Services/api_service.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final _password = TextEditingController();
  final _confirmacion = TextEditingController();

  bool _cargando = false;
  bool _mostrarPassword = false;
  bool _mostrarConfirmacion = false;

  static const _rosa = Color(0xFFC21865);
  static const _amarillo = Color(0xFFF6E7AC);

  @override
  void dispose() {
    for (final controller in [
      _nombre, _apellido, _correo, _telefono, _password, _confirmacion,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _nombreCompleto => [
    _nombre.text.trim(),
    _apellido.text.trim(),
  ].where((parte) => parte.isNotEmpty).join(' ');

  Future<void> _registrar() async {
    if (_cargando || !_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _cargando = true);
    try {
      final correo = _correo.text.trim().toLowerCase();
      await ApiService.instance.registrarCliente(
        nombre: _nombreCompleto,
        correo: correo,
        password: _password.text,
        telefono: _telefono.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomeScreen(correo: correo)),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F9),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF0F5), Colors.white, Color(0xFFFFF8DC)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formulario,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Volver',
                            onPressed: _cargando ? null : () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const Spacer(),
                          const Text('FRIZALIA', style: TextStyle(color: _rosa, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                        ],
                      ),
                      Center(
                        child: Container(
                          width: 104,
                          height: 88,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: const Color(0xFFF5C8D9), width: 2),
                          ),
                          child: Image.asset('assets/logo_frizalia.png', fit: BoxFit.contain),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Crear una cuenta', textAlign: TextAlign.center, style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      const Text('Disfruta tus sabores favoritos y realiza tus pedidos.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF777078), fontSize: 14)),
                      const SizedBox(height: 24),
                      _campo(_nombre, 'Nombre', Icons.person_outline, validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) return 'Ingresa tu nombre';
                        if (_nombreCompleto.length > 100) return 'El nombre completo supera 100 caracteres';
                        return null;
                      }, capitalizacion: TextCapitalization.words),
                      _campo(_apellido, 'Apellido (opcional)', Icons.person_outline, capitalizacion: TextCapitalization.words),
                      _campo(_correo, 'Correo electrónico', Icons.alternate_email, teclado: TextInputType.emailAddress, validator: (valor) {
                        final correo = (valor ?? '').trim();
                        if (correo.length > 150 || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(correo)) return 'Ingresa un correo válido';
                        return null;
                      }),
                      _campo(_telefono, 'Teléfono (opcional)', Icons.phone_outlined, teclado: TextInputType.phone, validator: (valor) {
                        if ((valor ?? '').trim().length > 20) return 'Máximo 20 caracteres';
                        return null;
                      }),
                      _campo(_password, 'Contraseña', Icons.lock_outline, ocultar: !_mostrarPassword, sufijo: _botonVisibilidad(_mostrarPassword, () => setState(() => _mostrarPassword = !_mostrarPassword)), validator: (valor) {
                        final password = valor ?? '';
                        if (password.length < 8) return 'Mínimo 8 caracteres';
                        if (utf8.encode(password).length > 72) return 'La contraseña supera 72 bytes';
                        return null;
                      }),
                      _campo(_confirmacion, 'Confirmar contraseña', Icons.lock_outline, ocultar: !_mostrarConfirmacion, sufijo: _botonVisibilidad(_mostrarConfirmacion, () => setState(() => _mostrarConfirmacion = !_mostrarConfirmacion)), validator: (valor) => valor != _password.text ? 'Las contraseñas no coinciden' : null),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _cargando ? null : _registrar,
                          style: ElevatedButton.styleFrom(backgroundColor: _amarillo, foregroundColor: const Color(0xFF30242D), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                          child: _cargando
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: _rosa))
                              : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Crear cuenta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), SizedBox(width: 8), Icon(Icons.arrow_forward_rounded)]),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _cargando ? null : () => Navigator.pop(context),
                        child: const Text('¿Ya tienes cuenta? Iniciar sesión', style: TextStyle(color: _rosa)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _botonVisibilidad(bool visible, VoidCallback cambiar) {
    return IconButton(
      tooltip: visible ? 'Ocultar contraseña' : 'Mostrar contraseña',
      onPressed: cambiar,
      icon: Icon(visible ? Icons.visibility_outlined : Icons.visibility_off_outlined),
    );
  }

  Widget _campo(
    TextEditingController controller,
    String etiqueta,
    IconData icono, {
    TextInputType teclado = TextInputType.text,
    TextCapitalization capitalizacion = TextCapitalization.none,
    bool ocultar = false,
    Widget? sufijo,
    String? Function(String?)? validator,
  }) {
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFF2DDE5)),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: !_cargando,
        keyboardType: teclado,
        textCapitalization: capitalizacion,
        obscureText: ocultar,
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: TextInputAction.next,
        validator: validator,
        decoration: InputDecoration(
          labelText: etiqueta,
          prefixIcon: Icon(icono, color: const Color(0xFF91878D)),
          suffixIcon: sufijo,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          border: borde,
          enabledBorder: borde,
          focusedBorder: borde.copyWith(borderSide: const BorderSide(color: _rosa)),
          errorMaxLines: 2,
        ),
      ),
    );
  }
}
