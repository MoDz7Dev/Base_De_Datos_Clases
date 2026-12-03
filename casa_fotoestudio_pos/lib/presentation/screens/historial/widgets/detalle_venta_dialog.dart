import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/ventas_store.dart';
// `formatoMonto` = formateador de dinero del sistema ("Bs 1.234,56").
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart'
    show formatoMonto;
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/venta_widgets.dart';
import 'package:flutter/material.dart';

/// Detalle de una venta del Historial.
///
/// Es el mismo formulario de "Nueva Venta" pero en modo consulta: vendedor,
/// cliente, productos con cantidad/precio/tipo/subtotal, notas, total y
/// método de pago. Los datos se leen de `ventas` + `detalle_venta`.
class DetalleVentaDialog extends StatefulWidget {
  const DetalleVentaDialog({
    super.key,
    required this.ventaId,
    this.resumen,
    this.detalle,
  });

  final int ventaId;

  /// Datos de la fila (se muestran al instante mientras llega el detalle).
  final VentaResumen? resumen;

  /// Detalle ya cargado (los tests lo usan para no hacer peticiones HTTP).
  final VentaDetalle? detalle;

  @override
  State<DetalleVentaDialog> createState() => _DetalleVentaDialogState();
}

class _DetalleVentaDialogState extends State<DetalleVentaDialog> {
  VentaDetalle? _detalle;
  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final VentaDetalle? inicial = widget.detalle;
    if (inicial != null) {
      _detalle = inicial;
    } else {
      _cargar();
    }
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final VentaDetalle detalle =
          await VentasStore.instance.detalle(widget.ventaId);
      if (!mounted) return;
      setState(() {
        _detalle = detalle;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = VentasStore.mensajeError(e);
        _cargando = false;
      });
    }
  }

  VentaResumen? get _venta => _detalle?.venta ?? widget.resumen;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860, maxHeight: 660),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kBorderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _cabecera(),
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              Expanded(child: _cuerpoPrincipal()),
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              _pie(),
            ],
          ),
        ),
      ),
    );
  }
}

extension _CuerpoDetalle on _DetalleVentaDialogState {
  // ── Cabecera con N° de venta + estado ───────────────────────────────
  Widget _cabecera() {
    final VentaResumen? venta = _venta;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detalle de venta',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Consulta de la venta registrada',
                  style: TextStyle(fontSize: 12.5, color: kTextSecondary),
                ),
              ],
            ),
          ),
          if (venta != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: kPrimaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'N° ${venta.numeroVenta}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: kPrimaryColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _BadgeEstado(estado: venta.estado),
          ],
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Cerrar',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, color: kTextSecondary),
          ),
        ],
      ),
    );
  }

  Widget _cuerpoPrincipal() {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: kPrimaryColor),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 40,
                color: Color(0xFFE5484D),
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _cargar,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final VentaDetalle? detalle = _detalle;
    if (detalle == null) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: _cuerpo(detalle),
    );
  }

  // ── Formulario en modo consulta ─────────────────────────────────────
  Widget _cuerpo(VentaDetalle detalle) {
    final VentaResumen venta = detalle.venta;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _vendedorCliente(detalle),
        const SizedBox(height: 16),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            _dato(
              'Fecha',
              '${venta.fechaCorta} · ${venta.hora}',
              icon: Icons.event_outlined,
            ),
            _dato(
              'Método de pago',
              venta.metodoPago ?? 'No especificado',
              icon: Icons.payments_outlined,
            ),
            _dato(
              'Ítems',
              '${venta.totalCantidad} unidades',
              icon: Icons.inventory_2_outlined,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const VentaLabel('Productos'),
        const SizedBox(height: 8),
        for (final item in detalle.items) ...[
          _itemCard(item),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 8),
        const VentaLabel('Detalle'),
        const SizedBox(height: 6),
        _observaciones(detalle.observaciones),
        const SizedBox(height: 18),
        _total(venta),
      ],
    );
  }

  Widget _vendedorCliente(VentaDetalle detalle) {
    final Widget vendedor = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VentaLabel('Vendedor'),
        const SizedBox(height: 6),
        VentaDatoConsulta(
          texto: detalle.venta.vendedor,
          detalle: detalle.vendedorRol == null
              ? null
              : '${detalle.vendedorRol} · Código ${detalle.vendedorCodigo ?? '—'}',
          icon: Icons.person_outline_rounded,
        ),
      ],
    );

    final Widget cliente = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VentaLabel('Cliente'),
        const SizedBox(height: 6),
        VentaDatoConsulta(
          texto: detalle.venta.clienteTexto,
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

  Widget _dato(String etiqueta, String valor, {IconData? icon}) {
    return SizedBox(
      width: 210,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VentaLabel(etiqueta),
          const SizedBox(height: 6),
          VentaDatoConsulta(texto: valor, icon: icon),
        ],
      ),
    );
  }

  Widget _mini(String etiqueta, String valor, double ancho) {
    return SizedBox(
      width: ancho,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VentaLabel(etiqueta),
          const SizedBox(height: 4),
          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _observaciones(String? texto) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: Text(
        texto ?? 'Sin observaciones',
        style: TextStyle(
          fontSize: 12.5,
          height: 1.4,
          color: texto == null ? kTextSecondary : kTextPrimary,
        ),
      ),
    );
  }

  Widget _total(VentaResumen venta) {
    return Container(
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
            formatoMonto(venta.total),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pie() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Registrado el ${_venta?.fechaCorta ?? '—'} a las ${_venta?.hora ?? '—'}',
              style: const TextStyle(fontSize: 12, color: kTextSecondary),
            ),
          ),
          VentaAccionBoton(
            label: 'Cerrar',
            icon: Icons.close_rounded,
            color: kTextSecondary,
            filled: false,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _itemCard(ItemVentaDetalle item) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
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
                      item.sku,
                      style: const TextStyle(
                        fontSize: 11,
                        color: kTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'x${item.cantidad}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: kTextSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              _mini('Cantidad', '${item.cantidad}', 90),
              _mini('Precio', formatoMonto(item.precioUnitario), 120),
              _mini('Tipo', item.tipo ?? '—', 140),
              _mini('SubTotal', formatoMonto(item.subtotal), 130),
            ],
          ),
          if (item.extras.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final extra in item.extras)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kBorderColor),
                    ),
                    child: Text(
                      extra,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: kTextSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Badge del estado de la venta.
class _BadgeEstado extends StatelessWidget {
  const _BadgeEstado({required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (estado) {
      'Pendiente' => const Color(0xFFD6820C),
      'Anulada' => const Color(0xFFE5484D),
      _ => const Color(0xFF10B011),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            estado,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}


