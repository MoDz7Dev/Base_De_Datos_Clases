import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/productos_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/producto_card.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart'
    show formatoMonto;
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/venta_widgets.dart';
import 'package:flutter/material.dart';

/// Ficha del producto (botón **Detalles** de la tarjeta).
///
/// Muestra la información que está en la tabla `productos` y permite pasar
/// directo al registro de stock con el botón **Agregar stock**.
class ProductoDetalleDialog extends StatelessWidget {
  const ProductoDetalleDialog({
    super.key,
    required this.producto,
    this.onAgregar,
  });

  final ProductoCatalogo producto;

  /// Se llama al pulsar "Agregar stock" (la pantalla abre el otro diálogo).
  final VoidCallback? onAgregar;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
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
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _cabecera(context),
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              Padding(padding: const EdgeInsets.all(20), child: _cuerpo()),
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              _pie(context),
            ],
          ),
        ),
      ),
    );
  }

  // ── Cabecera ────────────────────────────────────────────────────────
  Widget _cabecera(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detalles del producto',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Información registrada en la base de datos',
                  style: TextStyle(fontSize: 12.5, color: kTextSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Cerrar',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, color: kTextSecondary),
          ),
        ],
      ),
    );
  }

  // ── Cuerpo ──────────────────────────────────────────────────────────
  Widget _cuerpo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 104,
              child: ProductoImagen(
                producto: producto,
                height: 104,
                iconSize: 36,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${producto.sku} · ${producto.categoria}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: kTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ProductoEstadoBadge(estado: producto.estadoTexto),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Divider(height: 1, thickness: 1, color: kBorderColor),
        const SizedBox(height: 8),
        _fila('Precio', formatoMonto(producto.precio)),
        _fila('Stock actual', '${producto.stock} unidades'),
        _fila('Stock mínimo', '${producto.stockMinimo} unidades'),
        _fila(
          'Categoría',
          producto.categoria.isEmpty ? 'Sin categoría' : producto.categoria,
        ),
        _fila('ID del producto', '#${producto.id}'),
      ],
    );
  }

  Widget _fila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              etiqueta,
              style: const TextStyle(fontSize: 12.5, color: kTextSecondary),
            ),
          ),
          Text(
            valor,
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

  // ── Pie ─────────────────────────────────────────────────────────────
  Widget _pie(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          VentaAccionBoton(
            label: 'Cerrar',
            icon: Icons.close_rounded,
            color: kTextSecondary,
            filled: false,
            onPressed: () => Navigator.pop(context),
          ),
          if (onAgregar != null)
            VentaAccionBoton(
              label: 'Agregar stock',
              icon: Icons.add_circle_outline_rounded,
              color: const Color(0xFF10B011),
              onPressed: onAgregar!,
            ),
        ],
      ),
    );
  }

}
