import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Estado del stock de un producto.
enum StockEstado { disponible, bajo, agotado }

/// Producto del inventario.
///
/// (Datos de prueba: cuando esté el backend, vendrán de `GET /productos`.)
class StockProducto {
  const StockProducto({
    required this.nombre,
    required this.imagen,
    required this.categoria,
    required this.sku,
    required this.incoming,
    required this.stock,
    required this.stockMinimo,
    required this.precio,
  });

  final String nombre;
  final String imagen;
  final String categoria;
  final String sku;
  final int incoming;
  final int stock;
  final int stockMinimo;
  final double precio;

  StockEstado get estado {
    if (stock == 0) return StockEstado.agotado;
    if (stock <= stockMinimo) return StockEstado.bajo;
    return StockEstado.disponible;
  }

  /// Valor del stock (stock × precio).
  double get valor => stock * precio;
}

/// Lista de productos (datos de prueba).
const List<StockProducto> kProductos = [
  StockProducto(
    nombre: 'Anillados',
    imagen: 'assets/images/anillados.png',
    categoria: 'Papelería',
    sku: 'AFZ-M847',
    incoming: 478,
    stock: 595,
    stockMinimo: 100,
    precio: 43.47,
  ),
  StockProducto(
    nombre: 'Colores Faber-Castell',
    imagen: 'assets/images/colores.png',
    categoria: 'Útiles',
    sku: 'AFZ-M622',
    incoming: 418,
    stock: 761,
    stockMinimo: 100,
    precio: 53.47,
  ),
  StockProducto(
    nombre: 'Impresión Carta',
    imagen: 'assets/images/impresiones.png',
    categoria: 'Impresiones',
    sku: 'AFZ-M655',
    incoming: 471,
    stock: 765,
    stockMinimo: 100,
    precio: 23.47,
  ),
  StockProducto(
    nombre: 'Impresión Oficio',
    imagen: 'assets/images/impresiones.png',
    categoria: 'Impresiones',
    sku: 'AFZ-M653',
    incoming: 178,
    stock: 0,
    stockMinimo: 100,
    precio: 93.47,
  ),
  StockProducto(
    nombre: 'Empastado',
    imagen: 'assets/images/anillados.png',
    categoria: 'Papelería',
    sku: 'AFZ-M699',
    incoming: 473,
    stock: 65,
    stockMinimo: 100,
    precio: 43.47,
  ),
  StockProducto(
    nombre: 'Fotocopias',
    imagen: 'assets/images/impresiones.png',
    categoria: 'Fotocopias',
    sku: 'AFZ-M633',
    incoming: 168,
    stock: 575,
    stockMinimo: 100,
    precio: 33.47,
  ),
  StockProducto(
    nombre: 'Colores Caja 24',
    imagen: 'assets/images/colores.png',
    categoria: 'Útiles',
    sku: 'AFZ-M901',
    incoming: 95,
    stock: 120,
    stockMinimo: 150,
    precio: 63.47,
  ),
  StockProducto(
    nombre: 'Anillado Oficio',
    imagen: 'assets/images/anillados.png',
    categoria: 'Papelería',
    sku: 'AFZ-M812',
    incoming: 220,
    stock: 340,
    stockMinimo: 100,
    precio: 38.47,
  ),
];

/// Decoración estándar de las tarjetas de la sección.
BoxDecoration stockCardDecoration() => BoxDecoration(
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

/// Texto y color según el estado del stock.
({String texto, Color color}) stockEstadoInfo(StockEstado estado) {
  switch (estado) {
    case StockEstado.disponible:
      return (texto: 'Disponible', color: const Color(0xFF10B011));
    case StockEstado.bajo:
      return (texto: 'Stock bajo', color: const Color(0xFFD6820C));
    case StockEstado.agotado:
      return (texto: 'Agotado', color: const Color(0xFFE5484D));
  }
}

/// Badge de estado (con el puntito de color).
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.estado});

  final StockEstado estado;

  @override
  Widget build(BuildContext context) {
    final info = stockEstadoInfo(estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: info.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: info.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              info.texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: info.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botón de acción de la barra superior (Importar / Exportar / Nuevo).
class StockActionButton extends StatelessWidget {
  const StockActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: filled ? kPrimaryColor : Colors.white,
          foregroundColor: filled ? Colors.white : kTextPrimary,
          elevation: 0,
          side: filled
              ? BorderSide.none
              : const BorderSide(color: kBorderColor),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
