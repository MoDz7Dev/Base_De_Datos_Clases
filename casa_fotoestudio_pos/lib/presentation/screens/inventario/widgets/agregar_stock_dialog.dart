import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/productos_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/widgets/venta_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Resultado de registrar stock (lo devuelve el diálogo al cerrarse).
class ResultadoStock {
  const ResultadoStock({required this.cantidad, required this.nuevoStock});

  final int cantidad;
  final int nuevoStock;
}

/// Diálogo del botón **Agregar** de una tarjeta del catálogo.
///
/// Pide cuántas unidades ingresaron y lo guarda en `productos.stock` de MySQL
/// (`PATCH /api/products/:id/stock`).  
class AgregarStockDialog extends StatefulWidget {
  const AgregarStockDialog({super.key, required this.producto});

  final ProductoCatalogo producto;

  @override
  State<AgregarStockDialog> createState() => _AgregarStockDialogState();
}

class _AgregarStockDialogState extends State<AgregarStockDialog> {
  static const List<String> _motivos = [
    'Compra a proveedor',
    'Devolución de cliente',
    'Ajuste de inventario',
    'Otro',
  ];

  final TextEditingController _cantidadCtrl = TextEditingController();
  String _motivo = _motivos.first;
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    super.dispose();
  }

  int get _cantidad => int.tryParse(_cantidadCtrl.text.trim()) ?? 0;

  int get _nuevoStock => widget.producto.stock + _cantidad;

  Future<void> _registrar() async {
    if (_guardando) return;

    FocusScope.of(context).unfocus();

    if (_cantidad <= 0) {
      setState(() => _error = 'Ingresa una cantidad mayor a cero');
      return;
    }

    final int cantidad = _cantidad;
    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      final int nuevoStock = await ProductosStore.instance.agregarStock(
        widget.producto.id,
        cantidad,
        motivo: _motivo,
      );
      if (!mounted) return;
      Navigator.pop(
        context,
        ResultadoStock(cantidad: cantidad, nuevoStock: nuevoStock),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ProductosStore.mensajeDeError(e);
        _guardando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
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
              _cabecera(),
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _resumenStock(),
                    const SizedBox(height: 16),
                    const VentaLabel('Cantidad a agregar'),
                    const SizedBox(height: 6),
                    VentaField(
                      controller: _cantidadCtrl,
                      hint: 'Ej. 100',
                      icon: Icons.add_box_outlined,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      onChanged: (_) => setState(() => _error = null),
                      onSubmitted: (_) => _registrar(),
                    ),
                    const SizedBox(height: 14),
                    const VentaLabel('Motivo'),
                    const SizedBox(height: 6),
                    VentaDropdown(
                      value: _motivo,
                      items: _motivos,
                      onChanged: (v) =>
                          setState(() => _motivo = v ?? _motivos.first),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      _ErrorStock(texto: _error!),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              _pie(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Pie con los botones ─────────────────────────────────────────────
  Widget _pie() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Se sumará al stock actual de ${widget.producto.nombre}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, color: kTextSecondary),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.end,
            children: [
              VentaAccionBoton(
                label: 'Cancelar',
                icon: Icons.close_rounded,
                color: kTextSecondary,
                filled: false,
                onPressed: _guardando ? () {} : () => Navigator.pop(context),
              ),
              VentaAccionBoton(
                label: _guardando ? 'Guardando...' : 'Registrar',
                icon: Icons.check_rounded,
                color: const Color(0xFF10B011),
                onPressed: _guardando ? () {} : _registrar,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Encabezado ──────────────────────────────────────────────────────
  Widget _cabecera() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Agregar stock',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.producto.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Cerrar',
            onPressed: _guardando ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, color: kTextSecondary),
          ),
        ],
      ),
    );
  }

  // ── Stock actual → nuevo stock ──────────────────────────────────────
  Widget _resumenStock() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: _dato('Stock actual', '${widget.producto.stock}'),
          ),
          const Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: kTextSecondary,
          ),
          Expanded(
            child: _dato(
              'Quedará en',
              '$_nuevoStock',
              color: const Color(0xFF10B011),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dato(String etiqueta, String valor, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VentaLabel(etiqueta),
        const SizedBox(height: 4),
        Text(
          valor,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color ?? kTextPrimary,
          ),
        ),
      ],
    );
  }

}

/// Mensaje de error del diálogo.
class _ErrorStock extends StatelessWidget {
  const _ErrorStock({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    const Color rojo = Color(0xFFE5484D);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: rojo.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 18, color: rojo),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: rojo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

