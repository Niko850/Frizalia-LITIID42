import 'dart:async';

import 'package:flutter/material.dart';

import 'package:frizalia/Screens/lista_screen.dart';
import 'package:frizalia/Screens/login_screen.dart';
import 'package:frizalia/Screens/perfil_screen.dart';

import 'package:frizalia/Models/producto.dart';
import 'package:frizalia/Models/favorito.dart';
import 'package:frizalia/Services/favoritos_service.dart';
import 'package:frizalia/Services/api_service.dart';
import 'package:frizalia/Services/carrito_cache.dart';
import 'package:frizalia/Services/producto_service.dart';
import 'package:frizalia/Utils/app_colors.dart';

import 'package:frizalia/Widgets/bottom_nav_widget.dart';
import 'package:frizalia/Widgets/favoritos_view.dart';
import 'package:frizalia/Widgets/home_view.dart';
import 'package:frizalia/Widgets/pedidos_recientes_sheet.dart';
import 'package:frizalia/Widgets/productos_grid.dart';
import 'package:frizalia/Widgets/search_view.dart';

class HomeScreen extends StatefulWidget {
  final String correo;

  const HomeScreen({super.key, required this.correo});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Producto> productos = [];
  final Map<int, int> seleccionados = {};

  late ProductoService productoService;

  int pagina = 0;
  bool _enviandoPedido = false;
  late String _correo;

  String categoria = 'Todos';
  String busqueda = '';
  List<String> categorias = [];
  bool cargandoCatalogo = true;
  String? errorCatalogo;

  final _favoritosService = FavoritosService();
  final _favoritos = ValueNotifier<List<Favorito>>([]);
  final _ocupado = ValueNotifier<bool>(false);
  final _errorFavoritos = ValueNotifier<String?>(null);
  bool _favoritosListos = false;
  OverlayEntry? _notificacion;
  Timer? _temporizadorNotificacion;
  Timer? _temporizadorSalida;
  ValueNotifier<bool>? _visibilidadNotificacion;

  @override
  void dispose() {
    _retirarNotificacion();
    _favoritos.dispose();
    _ocupado.dispose();
    _errorFavoritos.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _correo = widget.correo;

    seleccionados.addAll(CarritoCache.instance.obtenerCantidades(_correo));

    productoService = ProductoService(
      productos: productos,
      seleccionados: seleccionados,
    );
    cargarCatalogo();
    cargarFavoritos();
  }

  void _persistirPedidoEnCurso() {
    CarritoCache.instance.guardarEstado(
      correo: _correo,
      cantidades: seleccionados,
    );
  }

  List<Producto> _productosParaPedido() => productoService.seleccionadosLista();

  double _totalParaPedido() => productoService.totalCompra();

  Future<void> cargarCatalogo() async {
    setState(() {
      cargandoCatalogo = true;
      errorCatalogo = null;
    });
    try {
      final productosNuevos = await ApiService.instance.obtenerProductos();
      final categoriasNuevas = await ApiService.instance.obtenerCategorias();
      if (!mounted) return;
      productos
        ..clear()
        ..addAll(productosNuevos);
      final stockPorId = {for (final p in productos) p.id: p.stock};
      seleccionados.removeWhere((id, cantidad) => !stockPorId.containsKey(id) || cantidad <= 0);
      seleccionados.updateAll((id, cantidad) => cantidad.clamp(0, stockPorId[id]!).toInt());
      _persistirPedidoEnCurso();
      categorias = categoriasNuevas;
      if (!categorias.contains(categoria) && categoria != 'Todos') {
        categoria = 'Todos';
      }
    } catch (error) {
      errorCatalogo = error.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) setState(() => cargandoCatalogo = false);
    }
  }

  Future<void> cargarFavoritos() async {
    if (!mounted || _ocupado.value) return;
    _ocupado.value = true;
    setState(() {});
    try {
      final lista = await _favoritosService.obtenerFavoritos();
      if (!mounted) return;
      _favoritos.value = lista;
      _favoritosListos = true;
      _errorFavoritos.value = null;
    } catch (error) {
      if (!mounted) return;
      _favoritosListos = false;
      _errorFavoritos.value = error.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) {
        _ocupado.value = false;
        setState(() {});
      }
    }
  }

  Future<void> alternarFavorito(int idProducto) async {
    if (!mounted || _ocupado.value || !_favoritosListos) return;
    _ocupado.value = true;
    setState(() {});
    try {
      await _favoritosService.alternarFavorito(
        idProducto: idProducto,
        esFavorito: _favoritos.value.any((f) => f.idProducto == idProducto),
      );
      final lista = await _favoritosService.obtenerFavoritos();
      if (!mounted) return;
      _favoritos.value = lista;
      _errorFavoritos.value = null;
    } catch (error) {
      if (!mounted) return;
      _favoritosListos = false;
      _errorFavoritos.value = error.toString().replaceFirst('Exception: ', '');
      mostrarMensaje(_errorFavoritos.value!, esError: true);
    } finally {
      if (mounted) {
        _ocupado.value = false;
        setState(() {});
      }
    }
  }

  List<Producto> get disponibles => productoService.disponibles();

  List<Producto> get filtrados =>
      productoService.filtrados(categoria: categoria, busqueda: busqueda);

  int get totalUnidadesCarrito =>
      seleccionados.values.fold(0, (acc, cant) => acc + cant);

  void cambiarPagina(int nuevaPagina) {
    if (_enviandoPedido) return;
    setState(() {
      pagina = nuevaPagina;
    });
    if (nuevaPagina < 2) cargarFavoritos();
    if (nuevaPagina == 2) {
      cargarCatalogo();
    }
  }

  void agregarProducto(Producto producto) {
    final indice = productos.indexWhere((p) => p.id == producto.id);
    if (indice < 0) {
      mostrarMensaje('El producto ya no está disponible', esError: true);
      return;
    }
    producto = productos[indice];

    final agregado = productoService.agregarProducto(producto);
    if (!agregado) {
      mostrarMensaje('No hay más unidades disponibles', esError: true);
      return;
    }

    _persistirPedidoEnCurso();
    setState(() {});
    mostrarMensaje('${producto.nombre} agregado al carrito');
  }

  Widget _carrito() {
    if (cargandoCatalogo) {
      return const Center(child: CircularProgressIndicator());
    }
    if (errorCatalogo != null) {
      return Center(child: TextButton.icon(onPressed: cargarCatalogo,
        icon: const Icon(Icons.refresh), label: const Text('Reintentar catálogo')));
    }
    return ListaScreen(
      productos: _productosParaPedido(), cantidades: seleccionados,
      subtotal: _totalParaPedido(),
      onDisminuir: (p) { setState(() => productoService.cambiarCantidad(p, -1)); _persistirPedidoEnCurso(); },
      onAumentar: agregarProducto,
      onBuscar: () => cambiarPagina(1),
      onEnviando: (valor) { if (mounted) setState(() => _enviandoPedido = valor); },
      onSolicitar: (minutos) async {
        final respuesta = await ApiService.instance.crearSolicitud(
          productos: _productosParaPedido(), cantidades: Map<int, int>.from(seleccionados), minutosLlegada: minutos);
        productoService.vaciarLista();
        CarritoCache.instance.limpiarEstado(_correo);
        if (mounted) setState(() {});
        return respuesta['folio']?.toString() ?? 'FRZ-${respuesta['id_solicitud'] ?? ''}';
      },
    );
  }

  Future<void> _abrirFavoritos() async {
    cargarFavoritos();
    if (!mounted) return;
    await Navigator.push<void>(context, MaterialPageRoute(builder: (ctx) => Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(title: const Text('Favoritos')),
      body: ListenableBuilder(
        listenable: Listenable.merge([_favoritos, _ocupado, _errorFavoritos]),
        builder: (_, _) => FavoritosView(
          favoritos: _favoritos.value,
          isLoading: _ocupado.value,
          error: _errorFavoritos.value,
          onRetry: cargarFavoritos,
          onToggleFavorito: alternarFavorito,
          onAgregar: agregarProducto,
          onExplorar: () { Navigator.pop(ctx); cambiarPagina(1); },
        ),
      ),
    )));
  }

  void _retirarNotificacion() {
    _temporizadorNotificacion?.cancel();
    _temporizadorSalida?.cancel();
    final entrada = _notificacion;
    final visibilidad = _visibilidadNotificacion;
    _notificacion = null;
    _visibilidadNotificacion = null;
    if (entrada != null) {
      entrada.remove();
      entrada.dispose();
    }
    if (visibilidad != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => visibilidad.dispose());
    }
  }

  void mostrarMensaje(String mensaje, {bool esError = false}) {
    if (!mounted) return;
    _retirarNotificacion();
    final overlay = Overlay.of(context, rootOverlay: true);
    final visible = ValueNotifier<bool>(false);
    _visibilidadNotificacion = visible;
    final entrada = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.paddingOf(context).top + 12,
        left: 16,
        right: 16,
        child: IgnorePointer(
          child: ValueListenableBuilder<bool>(
            valueListenable: visible,
            builder: (context, mostrar, child) => AnimatedSlide(
              offset: mostrar ? Offset.zero : const Offset(0, -0.3),
              duration: const Duration(milliseconds: 180),
              child: AnimatedOpacity(
                opacity: mostrar ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: child,
              ),
            ),
            child: Material(
              color: esError ? AppColors.rosaSuave : AppColors.amarillo,
              elevation: 4,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(esError ? Icons.error_outline : Icons.check_circle_outline,
                        color: esError ? AppColors.rosaFuerte : AppColors.texto),
                    const SizedBox(width: 10),
                    Expanded(child: Text(mensaje, style: const TextStyle(
                      color: AppColors.texto, fontWeight: FontWeight.w600,
                    ))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    _notificacion = entrada;
    overlay.insert(entrada);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_notificacion == entrada) visible.value = true;
    });
    _temporizadorNotificacion = Timer(const Duration(milliseconds: 1500), () {
      if (_notificacion != entrada) return;
      visible.value = false;
      _temporizadorSalida = Timer(const Duration(milliseconds: 180), _retirarNotificacion);
    });
  }

  Future<void> cerrarSesion() async {
    _retirarNotificacion();
    _persistirPedidoEnCurso();
    await ApiService.instance.cerrarSesion();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cantidadCarrito = totalUnidadesCarrito;

    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: SafeArea(
        child: IndexedStack(
          index: pagina,
          children: [
            HomeView(
              productos: disponibles,
              verTodos: () => cambiarPagina(1),
              listadoProductos: ProductosGrid(
                productos: disponibles,
                onAgregar: agregarProducto,
                idsFavoritos: _favoritos.value.map((f) => f.idProducto).toSet(),
                onToggleFavorito: _ocupado.value ? null :
                    (_favoritosListos ? alternarFavorito : (_) => cargarFavoritos()),
                isLoading: cargandoCatalogo,
                error: errorCatalogo,
                onRetry: cargarCatalogo,
              ),
            ),
            SearchView(
              categoria: categoria,
              categorias: categorias,
              resultados: filtrados.length,
              productosGrid: ProductosGrid(
                productos: filtrados,
                onAgregar: agregarProducto,
                idsFavoritos: _favoritos.value.map((f) => f.idProducto).toSet(),
                onToggleFavorito: _ocupado.value ? null :
                    (_favoritosListos ? alternarFavorito : (_) => cargarFavoritos()),
                isLoading: cargandoCatalogo,
                error: errorCatalogo,
                onRetry: cargarCatalogo,
              ),
              onBuscar: (valor) {
                setState(() {
                  busqueda = valor;
                });
              },
              onCategoriaSeleccionada: (valor) {
                setState(() {
                  categoria = valor;
                });
              },
            ),
            _carrito(),
            ProfileScreen(
              nombre:
                  ApiService.instance.usuario?['nombre'] as String? ??
                  'Cliente',
              correo: _correo,
              onCerrarSesion: cerrarSesion,
              onFavoritos: _abrirFavoritos,
              onActualizado: (cuenta) {
                final nuevoCorreo = cuenta['correo']?.toString() ?? _correo;
                CarritoCache.instance.limpiarEstado(_correo);
                setState(() => _correo = nuevoCorreo);
                _persistirPedidoEnCurso();
              },
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: pagina < 2
          ? FloatingActionButton.extended(
              heroTag: 'btnPedidosRecientes',
              onPressed: () => mostrarPedidosRecientesSheet(
                context: context,
                onMensaje: mostrarMensaje,
              ),
              backgroundColor: Colors.white,
              foregroundColor: AppColors.rosaFuerte,
              icon: const Icon(Icons.receipt_long_rounded),
              label: const Text('Pedidos recientes'),
            )
          : null,
      bottomNavigationBar: BottomNavWidget(
        paginaActual: pagina,
        cantidadCarrito: cantidadCarrito,
        onTap: cambiarPagina,
      ),
    );
  }
}
