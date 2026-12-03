import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/empleados_store.dart';
import 'package:casa_fotoestudio_pos/data/productos_store.dart';
import 'package:casa_fotoestudio_pos/data/ventas_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/venta_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Decoración estándar de los paneles (igual que en el Dashboard).
BoxDecoration _panelDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: kBorderColor),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );

/// Un ítem agregado a la venta (producto de la tabla `productos`).
class _ItemVenta {
  _ItemVenta({
    required this.producto,
    required double precio,
    String? tipo,
    Set<String>? extras,
  })  : tipo = tipo ?? producto.tipos.first,
        extras = extras ?? <String>{},
        precioCtrl = TextEditingController(
          text: precio.toStringAsFixed(2).replaceAll('.', ','),
        );

  final ProductoCatalogo producto;
  final TextEditingController precioCtrl;
  String tipo;
  int cantidad = 1;
  final Set<String> extras;

  int get productoId => producto.id;
  String get nombre => producto.nombre;
  List<String> get tipos => producto.tipos;

  double get precio =>
      double.tryParse(precioCtrl.text.replaceAll(',', '.')) ?? 0;

  double get subtotal => precio * cantidad;

  void dispose() => precioCtrl.dispose();
}

/// Panel de "Nueva Venta" (el formulario).
///
/// Los productos se leen de MySQL (tabla `productos`) y al pulsar **Vender**
/// la venta se guarda con `POST /api/sales` (cabecera en `ventas` + detalle en
/// `detalle_venta`). Así aparece de inmediato en el Historial.
class NuevaVentaPanel extends StatefulWidget {
  const NuevaVentaPanel({super.key, this.cargarDatos = true});

  /// En los tests se apaga para no hacer peticiones HTTP.
  final bool cargarDatos;

  @override
  State<NuevaVentaPanel> createState() => _NuevaVentaPanelState();
}

class _NuevaVentaPanelState extends State<NuevaVentaPanel> {
  static const List<String> _metodosPago = [
    'Efectivo',
    'Tarjeta',
    'Transferencia',
    'QR',
    'Mixto',
  ];

  final TextEditingController _clienteCtrl = TextEditingController();
  final TextEditingController _detalleCtrl = TextEditingController();
  final TextEditingController _adelantoCtrl = TextEditingController();
  final TextEditingController _busquedaCtrl = TextEditingController();
  final TextEditingController _codigoCtrl = TextEditingController();

  final List<_ItemVenta> _items = [];

  bool _mostrarResultados = false;
  bool _guardando = false;
  String _metodoPago = 'Efectivo';
  String? _numeroVenta;

  @override
  void initState() {
    super.initState();
    _codigoCtrl.addListener(_alCambiarCodigo);
    if (widget.cargarDatos) {
      ProductosStore.instance.cargar();
      _cargarNumeroVenta();
    }
  }

  @override
  void dispose() {
    _codigoCtrl.removeListener(_alCambiarCodigo);
    _clienteCtrl.dispose();
    _detalleCtrl.dispose();
    _adelantoCtrl.dispose();
    _busquedaCtrl.dispose();
    _codigoCtrl.dispose();
    for (final it in _items) {
      it.dispose();
    }
    super.dispose();
  }

  void _alCambiarCodigo() {
    if (mounted) setState(() {});
  }

  Future<void> _cargarNumeroVenta() async {
    final String? numero = await VentasStore.instance.siguienteNumero();
    if (!mounted) return;
    setState(() => _numeroVenta = numero);
  }

  List<ProductoCatalogo> get _resultados =>
      ProductosStore.instance.buscar(_busquedaCtrl.text);

  /// Empleado dueño del código de 4 dígitos escrito.
  Empleado? get _vendedor =>
      EmpleadosStore.instance.porCodigo(_codigoCtrl.text.trim());

  double get _total => _items.fold<double>(0, (s, it) => s + it.subtotal);

  String _bs(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} Bs.';

  void _agregar(ProductoCatalogo p) {
    if (p.agotado) {
      _snack('${p.nombre} no tiene stock disponible');
      return;
    }
    setState(() {
      _items.add(_ItemVenta(producto: p, precio: p.precio));
      _busquedaCtrl.clear();
      _mostrarResultados = false;
    });
  }

  void _quitar(int i) {
    final item = _items[i];
    setState(() => _items.removeAt(i));
    WidgetsBinding.instance.addPostFrameCallback((_) => item.dispose());
  }

  void _snack(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  /// Notas de la venta + el adelanto (la tabla `ventas` no tiene columna
  /// propia para el adelanto, así que se archiva junto a las observaciones).
  String? _observaciones() {
    final List<String> partes = [];
    final String nota = _detalleCtrl.text.trim();
    if (nota.isNotEmpty) partes.add(nota);

    final double adelanto =
        double.tryParse(_adelantoCtrl.text.replaceAll(',', '.')) ?? 0;
    if (adelanto > 0) partes.add('Adelanto: ${_bs(adelanto)}');

    return partes.isEmpty ? null : partes.join('\n');
  }

  /// Registra la venta en la base de datos.
  Future<void> _vender({String estado = 'Completada'}) async {
    if (_guardando) return;

    if (_items.isEmpty) {
      _snack('Agrega al menos un producto a la venta');
      return;
    }

    final String codigo = _codigoCtrl.text.trim();
    if (codigo.length != 4) {
      _snack('Ingresa el código de 4 dígitos de quien realizó la venta');
      return;
    }

    final Empleado? empleado = EmpleadosStore.instance.porCodigo(codigo);
    if (empleado == null) {
      _snack('El código $codigo no corresponde a un empleado activo');
      return;
    }

    setState(() => _guardando = true);
    try {
      final String? cliente = _clienteCtrl.text.trim().isEmpty
          ? null
          : _clienteCtrl.text.trim();

      final VentaResumen venta = await VentasStore.instance.registrar(
        numeroVenta: _numeroVenta,
        vendedorCodigo: empleado.codigo,
        cliente: cliente,
        metodoPago: _metodoPago,
        observaciones: _observaciones(),
        estado: estado,
        items: [
          for (final it in _items)
            VentaItemInput(
              productoId: it.productoId,
              cantidad: it.cantidad,
              precioUnitario: it.precio,
              tipo: it.tipo,
              extras: it.extras.toList(),
            ),
        ],
      );

      EmpleadosStore.instance.sumarVenta(empleado.usuario, venta.total);

      _snack(
        'Venta ${venta.numeroVenta} de ${_bs(venta.total)} '
        'registrada por ${empleado.nombre}',
      );

      _limpiarFormulario();
      if (widget.cargarDatos) {
        // El stock cambió en MySQL: se refresca el catálogo y el N° siguiente.
        ProductosStore.instance.cargar(forzar: true);
        _cargarNumeroVenta();
      }
    } catch (e) {
      _snack(VentasStore.mensajeError(e));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  /// Limpia el formulario para la siguiente venta.
  void _limpiarFormulario() {
    final List<_ItemVenta> viejos = List<_ItemVenta>.of(_items);
    setState(() {
      _items.clear();
      _codigoCtrl.clear();
      _clienteCtrl.clear();
      _detalleCtrl.clear();
      _adelantoCtrl.clear();
      _busquedaCtrl.clear();
      _metodoPago = 'Efectivo';
      _mostrarResultados = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final it in viejos) {
        it.dispose();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _encabezado(),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: kBorderColor),
          const SizedBox(height: 18),
          _datosGenerales(),
          const SizedBox(height: 18),
          _buscador(),
          const SizedBox(height: 18),
          _listaItems(),
          const SizedBox(height: 18),
          _detalle(),
          const SizedBox(height: 18),
          _pie(),
        ],
      ),
    );
  }


  // ── Encabezado: título + número de venta ───────────────────────────
  Widget _encabezado() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Nueva Venta',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: kPrimaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'N° ${_numeroVenta ?? 'Automático'}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kPrimaryColor,
            ),
          ),
        ),
      ],
    );
  }

  // ── Vendedor / Cliente ─────────────────────────────────────────────
  Widget _datosGenerales() {
    final Widget vendedor = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VentaLabel('Vendedor'),
        const SizedBox(height: 6),
        ListenableBuilder(
          listenable: EmpleadosStore.instance,
          builder: (context, _) {
            final Empleado? empleado = _vendedor;
            return VentaDatoConsulta(
              texto: empleado?.nombre ?? 'Ingresa el código (4 dígitos)',
              detalle: empleado?.rol,
              icon: Icons.person_outline_rounded,
            );
          },
        ),
      ],
    );

    final Widget cliente = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VentaLabel('Cliente'),
        const SizedBox(height: 6),
        VentaField(
          controller: _clienteCtrl,
          hint: 'Nombre (opcional)',
          icon: Icons.person_add_alt_1_outlined,
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [vendedor, const SizedBox(height: 16), cliente],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: vendedor),
            const SizedBox(width: 20),
            Expanded(child: cliente),
          ],
        );
      },
    );
  }

  // ── Buscador de productos (catálogo de la base de datos) ───────────
  Widget _buscador() {
    return ListenableBuilder(
      listenable: ProductosStore.instance,
      builder: (context, _) {
        final ProductosStore store = ProductosStore.instance;
        final List<ProductoCatalogo> resultados = _resultados;
        final String consulta = _busquedaCtrl.text.trim();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const VentaLabel('Producto / Servicio'),
            const SizedBox(height: 6),
            VentaField(
              controller: _busquedaCtrl,
              hint: 'Impresión, Fotocopia...',
              icon: Icons.search_rounded,
              onChanged: (_) => setState(() => _mostrarResultados = true),
              onSubmitted: (_) {
                if (resultados.isNotEmpty) _agregar(resultados.first);
              },
            ),
            if (store.cargando && store.productos.isEmpty) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(
                minHeight: 3,
                color: kPrimaryColor,
                backgroundColor: kBorderColor,
              ),
            ],
            if (store.error != null && store.productos.isEmpty) ...[
              const SizedBox(height: 8),
              _AvisoCatalogo(
                mensaje: store.error!,
                onReintentar: () => store.cargar(forzar: true),
              ),
            ],
            if (_mostrarResultados && resultados.isNotEmpty) ...[
              const SizedBox(height: 8),
              _ResultadosList(resultados: resultados, onSelect: _agregar),
            ],
            if (_mostrarResultados &&
                resultados.isEmpty &&
                consulta.isNotEmpty &&
                store.error == null &&
                !store.cargando) ...[
              const SizedBox(height: 8),
              Text(
                'No se encontraron productos para "$consulta"',
                style: const TextStyle(fontSize: 12.5, color: kTextSecondary),
              ),
            ],
          ],
        );
      },
    );
  }


  // ── Lista de ítems agregados ───────────────────────────────────────
  Widget _listaItems() {
    if (_items.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 32),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: kBorderColor),
        ),
        child: const Center(
          child: Text(
            'Busca un producto para agregarlo a la venta',
            style: TextStyle(fontSize: 13, color: kTextSecondary),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < _items.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _ItemVentaCard(
            item: _items[i],
            onChanged: () => setState(() {}),
            onRemove: () => _quitar(i),
          ),
        ],
      ],
    );
  }

  // ── Detalle (notas) ────────────────────────────────────────────────
  Widget _detalle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VentaLabel('Detalle'),
        const SizedBox(height: 6),
        VentaField(
          controller: _detalleCtrl,
          hint: 'Notas de la venta (opcional)',
          maxLines: 3,
        ),
      ],
    );
  }

  // ── Pie: total + pago + código + adelanto + botones ────────────────
  Widget _pie() {
    final Widget metodo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VentaLabel('Método de pago'),
        const SizedBox(height: 6),
        SizedBox(
          width: 170,
          child: VentaDropdown(
            value: _metodoPago,
            items: _metodosPago,
            onChanged: (v) =>
                setState(() => _metodoPago = v ?? 'Efectivo'),
          ),
        ),
      ],
    );

    final Widget adelanto = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VentaLabel('Adelanto'),
        const SizedBox(height: 6),
        SizedBox(
          width: 130,
          child: VentaField(
            controller: _adelantoCtrl,
            hint: '0,00',
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
        ),
      ],
    );

    final Widget codigo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VentaLabel('Código'),
        const SizedBox(height: 6),
        SizedBox(
          width: 110,
          child: VentaField(
            controller: _codigoCtrl,
            hint: '0000',
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
          ),
        ),
      ],
    );


    final Widget botones = Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.end,
      children: [
        VentaAccionBoton(
          label: 'Pendiente',
          icon: Icons.schedule_rounded,
          color: const Color(0xFFD6820C),
          filled: false,
          onPressed: _guardando ? () {} : () => _vender(estado: 'Pendiente'),
        ),
        VentaAccionBoton(
          label: 'Imprimir',
          icon: Icons.print_outlined,
          color: kPrimaryColor,
          onPressed: () => _snack(
            'La impresión del comprobante se activará al conectar la impresora',
          ),
        ),
        VentaAccionBoton(
          label: _guardando ? 'Guardando...' : 'Vender',
          icon: Icons.shopping_cart_checkout_rounded,
          color: const Color(0xFF10B011),
          onPressed: _guardando ? () {} : _vender,
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorderColor),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'TOTAL',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: kTextSecondary,
                  ),
                ),
              ),
              Text(
                _bs(_total),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: kTextPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            final Widget datos = Wrap(
              spacing: 14,
              runSpacing: 14,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [metodo, codigo, adelanto],
            );

            if (c.maxWidth < 700) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  datos,
                  const SizedBox(height: 16),
                  botones,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                datos,
                const SizedBox(height: 16),
                Align(alignment: Alignment.centerRight, child: botones),
              ],
            );
          },
        ),
      ],
    );
  }

}

/// Aviso cuando el catálogo no se pudo descargar de la base de datos.
class _AvisoCatalogo extends StatelessWidget {
  const _AvisoCatalogo({required this.mensaje, required this.onReintentar});

  final String mensaje;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    const Color rojo = Color(0xFFE5484D);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: rojo.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: rojo.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 18, color: rojo),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              mensaje,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: rojo,
              ),
            ),
          ),
          TextButton(
            onPressed: onReintentar,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}

/// Lista de resultados del buscador de productos.
class _ResultadosList extends StatelessWidget {
  const _ResultadosList({required this.resultados, required this.onSelect});

  final List<ProductoCatalogo> resultados;
  final ValueChanged<ProductoCatalogo> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < resultados.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: kBorderColor),
            InkWell(
              onTap: resultados[i].agotado
                  ? null
                  : () => onSelect(resultados[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resultados[i].nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: resultados[i].agotado
                                  ? kTextSecondary
                                  : kTextPrimary,
                            ),
                          ),
                          Text(
                            '${resultados[i].sku} · Stock: ${resultados[i].stock}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: kTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Bs ${resultados[i].precio.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (resultados[i].agotado)
                      const Text(
                        'Agotado',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE5484D),
                        ),
                      )
                    else
                      const Icon(
                        Icons.add_circle_outline_rounded,
                        size: 18,
                        color: kPrimaryColor,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}


/// Tarjeta de un ítem agregado a la venta.
class _ItemVentaCard extends StatelessWidget {
  const _ItemVentaCard({
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  final _ItemVenta item;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  static const List<String> _extrasDisponibles = ['Doble Cara', 'Pago QR'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nombre,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary,
                      ),
                    ),
                    Text(
                      '${item.producto.sku} · Stock: ${item.producto.stock}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: kTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onRemove,
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: kTextSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              SizedBox(
                width: 116,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const VentaLabel('Cantidad'),
                    const SizedBox(height: 6),
                    VentaQtyStepper(
                      value: item.cantidad,
                      onChanged: (v) {
                        item.cantidad = v;
                        onChanged();
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 110,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const VentaLabel('Precio'),
                    const SizedBox(height: 6),
                    VentaField(
                      controller: item.precioCtrl,
                      onChanged: (_) => onChanged(),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 140,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const VentaLabel('Tipo'),
                    const SizedBox(height: 6),
                    VentaDropdown(
                      value: item.tipo,
                      items: item.tipos,
                      onChanged: (v) {
                        if (v != null) {
                          item.tipo = v;
                          onChanged();
                        }
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 110,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const VentaLabel('SubTotal'),
                    const SizedBox(height: 6),
                    Text(
                      '${item.subtotal.toStringAsFixed(2).replaceAll('.', ',')} Bs.',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: kTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in _extrasDisponibles)
                VentaExtraChip(
                  label: e,
                  selected: item.extras.contains(e),
                  onTap: () {
                    if (item.extras.contains(e)) {
                      item.extras.remove(e);
                    } else {
                      item.extras.add(e);
                    }
                    onChanged();
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

