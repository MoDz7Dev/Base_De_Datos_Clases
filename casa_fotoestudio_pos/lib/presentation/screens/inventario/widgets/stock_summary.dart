import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/widgets/stock_widgets.dart';
import 'package:flutter/material.dart';

/// Formatea un monto como "Bs 10.356,79".
String formatoMonto(double v) {
  final int entero = v.truncate();
  final String decimales = ((v - entero) * 100)
      .round()
      .toString()
      .padLeft(2, '0');
  final String s = entero.toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
    buffer.write(s[i]);
  }
  return 'Bs $buffer,$decimales';
}

/// Tarjeta resumen: valor total del inventario + conteo por estado.
class StockSummaryCard extends StatelessWidget {
  const StockSummaryCard({super.key, required this.productos});

  final List<StockProducto> productos;

  @override
  Widget build(BuildContext context) {
    final double valorTotal = productos.fold<double>(
      0,
      (s, p) => s + p.valor,
    );
    final int total = productos.length;
    final int disponibles = productos
        .where((p) => p.estado == StockEstado.disponible)
        .length;
    final int bajos = productos
        .where((p) => p.estado == StockEstado.bajo)
        .length;
    final int agotados = productos
        .where((p) => p.estado == StockEstado.agotado)
        .length;

    const Color verde = Color(0xFF10B011);
    const Color amarillo = Color(0xFFD6820C);
    const Color rojo = Color(0xFFE5484D);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: stockCardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Valor total ────────────────────────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Valor total del inventario',
                style: TextStyle(fontSize: 12.5, color: kTextSecondary),
              ),
              const SizedBox(height: 6),
              Text(
                formatoMonto(valorTotal),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: kTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          const VerticalDivider(
            width: 1,
            thickness: 1,
            color: kBorderColor,
          ),
          const SizedBox(width: 20),

          // ── Conteo + barra + leyenda ───────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$total',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: kTextPrimary,
                        ),
                      ),
                      const TextSpan(
                        text: '  Productos',
                        style: TextStyle(
                          fontSize: 13,
                          color: kTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 8,
                    child: Row(
                      children: [
                        if (disponibles > 0)
                          Expanded(
                            flex: disponibles,
                            child: Container(color: verde),
                          ),
                        if (bajos > 0)
                          Expanded(
                            flex: bajos,
                            child: Container(color: amarillo),
                          ),
                        if (agotados > 0)
                          Expanded(
                            flex: agotados,
                            child: Container(color: rojo),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _leyenda('Disponible', disponibles, verde),
                    _leyenda('Stock bajo', bajos, amarillo),
                    _leyenda('Agotado', agotados, rojo),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _leyenda(String texto, int valor, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$texto: ',
          style: const TextStyle(fontSize: 11.5, color: kTextSecondary),
        ),
        Text(
          '$valor',
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
      ],
    );
  }
}