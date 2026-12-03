import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/dashboard/widgets/notifications_panel.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/dashboard/widgets/shop_info_panel.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/dashboard/widgets/top_selling_panel.dart';
import 'package:flutter/material.dart';

/// Altura de cada barra de "Resumen Inventario".
const double _kSummaryBarHeight = 58;

/// Altura de las tarjetas de "Actividades de Venta".
/// = 2 barras de "Resumen Inventario" + su separación (58 * 2 + 12).
const double _kStatCardHeight = _kSummaryBarHeight * 2 + 12;

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const String horaApertura = '07:43';
  static const String horaActual = '10:21';
  static const String fechaActual = '18/06/2026';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 900;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 10, 25, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Cabecera: apertura / fecha ───────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Abierto a las:', style: TextStyle(fontSize: 15)),
                      Text(
                        horaApertura,
                        style: TextStyle(
                          fontSize: 35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(fechaActual, style: TextStyle(fontSize: 15)),
                      Text(
                        horaActual,
                        style: TextStyle(
                          fontSize: 35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // ── Actividades de Venta | Resumen Inventario ────────────
              if (isNarrow) ...[
                const _SalesActivity(),
                const SizedBox(height: 28),
                const _InventorySummary(),
              ] else
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _SalesActivity()),
                    SizedBox(width: 28),
                    Expanded(child: _InventorySummary()),
                  ],
                ),

              const SizedBox(height: 28),

              // ── Fecha del día | Top de Ventas + Notificaciones ───────
              if (isNarrow) ...[
                const ShopInfoPanel(),
                const SizedBox(height: 28),
                const TopSellingPanel(),
                const SizedBox(height: 28),
                const NotificationsPanel(),
              ] else
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: ShopInfoPanel()),
                    SizedBox(width: 28),
                    Expanded(
                      child: Column(
                        children: [
                          TopSellingPanel(),
                          SizedBox(height: 28),
                          NotificationsPanel(),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Sección "Actividades de Venta" con las 4 tarjetas de métricas.
class _SalesActivity extends StatelessWidget {
  const _SalesActivity();

  @override
  Widget build(BuildContext context) {
    const List<Widget> cards = [
      _StatCard(
        value: '1.250,00',
        unit: 'Bs.',
        label: 'Total Ingresos',
        color: Color(0xFF2D77EE),
        icon: Icons.trending_up_rounded,
      ),
      _StatCard(
        value: '860,00',
        unit: 'Bs.',
        label: 'Efectivo',
        color: Color(0xFF10B011),
        icon: Icons.payments_outlined,
      ),
      _StatCard(
        value: '320,00',
        unit: 'Bs.',
        label: 'Gastos',
        color: Color(0xFFE5484D),
        icon: Icons.trending_down_rounded,
      ),
      _StatCard(
        value: '70,00',
        unit: 'Bs.',
        label: 'Gastos Caja',
        color: Color(0xFFD6820C),
        icon: Icons.account_balance_wallet_outlined,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actividades de Venta',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, c) {
            final int cols = c.maxWidth >= 760
                ? 4
                : (c.maxWidth >= 380 ? 2 : 1);
            const double gap = 12;
            final double w = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final card in cards)
                  SizedBox(width: w, height: _kStatCardHeight, child: card),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Sección "Resumen Inventario" con sus barras.
class _InventorySummary extends StatelessWidget {
  const _InventorySummary();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resumen Inventario',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
        SizedBox(height: 14),
        _SummaryBar(label: 'Hojas Carta', value: '1.250'),
        SizedBox(height: 12),
        _SummaryBar(label: 'Hojas Oficio', value: '860'),
      ],
    );
  }
}

/// Tarjeta de métrica (estilo de la referencia).
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.unit,
    required this.label,
    required this.color,
    required this.icon,
  });

  final String value;
  final String unit;
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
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
        crossAxisAlignment: CrossAxisAlignment.center,
        // spaceBetween: cuando la tarjeta crece (para igualar la altura de
        // "Resumen Inventario"), el valor queda arriba y la etiqueta abajo.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(height: 0),
          // FittedBox: si la tarjeta es angosta, el número se achica solo
          // (evita el "overflow" en pantallas medianas).
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: color,
                    height: 1.1,
                  ),
                ),
                Text(
                  unit,
                  style: const TextStyle(fontSize: 13, color: kTextSecondary),
                ),
              ],
            ),
          ),
          Column(
            children: [
              const Divider(height: 1, thickness: 1, color: kBorderColor),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(icon, size: 15, color: kTextSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label.toUpperCase(),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: kTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Barra del "Resumen Inventario": etiqueta a la izquierda, valor a la derecha.
class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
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
      height: _kSummaryBarHeight,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  label.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: kTextSecondary,
                  ),
                ),
              ),
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1, color: kBorderColor),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
