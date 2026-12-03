import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// "Top de Ventas": los productos más vendidos.
class TopSellingPanel extends StatelessWidget {
  const TopSellingPanel({super.key});

  static const List<_TopItem> _items = [
    _TopItem('assets/images/anillados.png', 'Anillados', '171', 'pcs'),
    _TopItem('assets/images/colores.png', 'Colores Faber', '45', 'sets'),
    _TopItem('assets/images/impresiones.png', 'Impresión Carta', '38', 'cajas'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Top de Ventas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
              ),
              Text(
                'Este año ▾',
                style: TextStyle(fontSize: 12.5, color: kTextSecondary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < _items.length; i++) ...[
                  if (i > 0)
                    const VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: kBorderColor,
                    ),
                  Expanded(child: _TopItemTile(item: _items[i])),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopItem {
  const _TopItem(this.image, this.name, this.qty, this.unit);

  final String image;
  final String name;
  final String qty;
  final String unit;
}

class _TopItemTile extends StatelessWidget {
  const _TopItemTile({required this.item});

  final _TopItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Image.asset(item.image, fit: BoxFit.contain),
          ),
          const SizedBox(height: 10),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, color: kTextSecondary),
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: item.qty,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                  ),
                ),
                TextSpan(
                  text: ' ${item.unit}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
