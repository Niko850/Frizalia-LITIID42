import 'package:flutter/material.dart';

import 'package:frizalia/Screens/lista_screen.dart';
import 'package:frizalia/Screens/login_screen.dart';
import 'package:frizalia/Screens/perfil_screen.dart';

import 'package:frizalia/Models/producto.dart';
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

  final Map<String, int> frecuenciaPedidos = {};
  final Set<String> favoritosManuales = {};
  bool cargandoFavoritos = false;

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

  Future<void> cargarMasPedidos() async {
    if (mounted) setState(() => cargandoFavoritos = true);
    try {
      final solicitudes = await ApiService.instance.obtenerMisSolicitudes();
      final conteo = <String, int>{};

      for (final solicitud in solicitudes) {
        final rawProductos = solicitud['productos'];
        if (rawProductos is List) {
          for (final rawItem in rawProductos) {
            if (rawItem is! Map) continue;
            final nombre = '${rawItem['nombre_producto'] ?? ''}'.trim();
            if (nombre.isEmpty) continue;
            final cantidad = int.tryParse('${rawItem['cantidad'] ?? 1}') ?? 1;
            conteo[nombre] =
                (conteo[nombre] ?? 0) + (cantidad > 0 ? cantidad : 1);
          }
        }
      }

      if (mounted) {
        setState(() {
          frecuenciaPedidos
            ..clear()
            ..addAll(conteo);
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => cargandoFavoritos = false);
    }
  }

  void toggleFavoritoManual(String nombreProducto) {
    setState(() {
      if (favoritosManuales.contains(nombreProducto)) {
        favoritosManuales.remove(nombreProducto);
      } else {
        favoritosManuales.add(nombreProducto);
      }
    });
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
    if (nuevaPagina == 2) {
      cargarCatalogo();
    }
  }

  void agregarProducto(Producto producto) {
    final indice = productos.indexWhere((p) => p.id == producto.id);
    if (indice < 0) {
      mostrarMensaje('El producto ya no está disponible');
      return;
    }
    producto = productos[indice];

    final agregado = productoService.agregarProducto(producto);
    if (!agregado) {
      mostrarMensaje('No hay más unidades disponibles');
      return;
    }

    _persistirPedidoEnCurso();
    setState(() {});
    mostrarMensaje('${producto.nombre} agregado al carrito');
  }

  Widget _carrito() {
    if (cargandoCatalogo) return const Center(child: CircularProgressIndicator());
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
    await cargarMasPedidos();
    if (!mounted) return;
    await Navigator.push<void>(context, MaterialPageRoute(builder: (ctx) => Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(title: const Text('Favoritos')),
      body: FavoritosView(catalogo: productos, frecuenciaPedidos: frecuenciaPedidos,
        favoritosManuales: favoritosManuales, isLoading: cargandoFavoritos,
        onToggleFavorito: toggleFavoritoManual, onAgregar: agregarProducto,
        onExplorar: () { Navigator.pop(ctx); cambiarPagina(1); }),
    )));
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> cerrarSesion() async {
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
