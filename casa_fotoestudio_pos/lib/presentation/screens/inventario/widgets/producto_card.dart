import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/data/productos_store.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_summary.dart'
    show formatoMonto;
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_widgets.dart'
    show stockCardDecoration;
import 'package:flutter/material.dart';

/// Colores según el estado del stock (los mismos del sistema).
({Color color}) _estadoInfo(String estado) {
  switch (estado) {
    case 'Agotado':
      return (color: const Color(0xFFE5484D));
    case 'Stock bajo':
      return (color: const Color(0xFFD6820C));
    default:
      return (color: const Color(0xFF10B011));
  }
}

/// Badge de estado del producto (Disponible / Stock bajo / Agotado).
class ProductoEstadoBadge extends StatelessWidget {
  const ProductoEstadoBadge({super.key, required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final Color color = _estadoInfo(estado).color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
          Flexible(
            child: Text(
              estado,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Imagen del producto (columna `imagen` de MySQL) con respaldo si falta.
class ProductoImagen extends StatelessWidget {
  const ProductoImagen({
    super.key,
    required this.producto,
    this.height = 112,
    this.iconSize = 40,
  });

  final ProductoCatalogo producto;
  final double height;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final String? ruta = producto.rutaImagen;

    return Container(
      height: height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: ruta == null
          ? _sinImagen()
          : Image.asset(
              ruta,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _sinImagen(),
            ),
    );
  }

  Widget _sinImagen() {
    return Center(
      child: Icon(
        Icons.inventory_2_outlined,
        size: iconSize,
        color: kTextSecondary.withValues(alpha: 0.45),
      ),
    );
  }
}

/// Tarjeta de un producto en el catálogo.
///
/// - **Agregar** (verde): registra el ingreso de unidades al stock en MySQL.
/// - **Detalles** (naranja): abre la ficha del producto.
class ProductoCard extends StatelessWidget {
  const ProductoCard({
    super.key,
    required this.producto,
    required this.onAgregar,
    required this.onDetalles,
  });

  final ProductoCatalogo producto;
  final VoidCallback onAgregar;
  final VoidCallback onDetalles;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: stockCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProductoImagen(producto: producto),
          const SizedBox(height: 10),
          Text(
            producto.nombre,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${producto.sku} · ${producto.categoria}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: kTextSecondary),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatoMonto(producto.precio),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              ProductoEstadoBadge(estado: producto.estadoTexto),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'Stock: ${producto.stock}  ·  Mín. ${producto.stockMinimo}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: kTextSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _BotonAccion(
                  label: 'Agregar',
                  icon: Icons.add_circle_outline_rounded,
                  color: const Color(0xFF10B011),
                  onPressed: onAgregar,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BotonAccion(
                  label: 'Detalles',
                  icon: Icons.info_outline_rounded,
                  color: const Color(0xFFD6820C),
                  onPressed: onDetalles,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Botón de la tarjeta (Agregar / Detalles).
class _BotonAccion extends StatelessWidget {
  const _BotonAccion({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 15),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

