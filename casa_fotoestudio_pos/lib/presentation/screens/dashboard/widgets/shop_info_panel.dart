import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Tarjeta con pestañas: Información | Reportes | Usuario.
///
/// El título es la FECHA DEL DÍA (antes decía "Gestor Administrativo").
class ShopInfoPanel extends StatefulWidget {
  const ShopInfoPanel({super.key});

  @override
  State<ShopInfoPanel> createState() => _ShopInfoPanelState();
}

class _ShopInfoPanelState extends State<ShopInfoPanel> {
  static const List<String> _tabs = ['Información', 'Reportes', 'Usuario'];

  static const List<String> _dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  static const List<String> _meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  int _index = 0;

  String get _fechaHoy {
    final DateTime hoy = DateTime.now();
    return '${_dias[hoy.weekday - 1]}, ${hoy.day} de '
        '${_meses[hoy.month - 1]} de ${hoy.year}';
  }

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Título: fecha del día ────────────────────────────────
          Text(
            _fechaHoy,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 18),

          // ── Pestañas ─────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (int i = 0; i < _tabs.length; i++)
                _TabButton(
                  label: _tabs[i],
                  selected: _index == i,
                  onTap: () => setState(() => _index = i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: kBorderColor),
          const SizedBox(height: 18),

          // ── Contenido de la pestaña activa ───────────────────────
          if (_index == 0)
            const _InfoTab()
          else if (_index == 1)
            const _ReportsTab()
          else
            const _UserTab(),
        ],
      ),
    );
  }
}

/// Botón de pestaña con subrayado cuando está activa.
class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? kPrimaryColor : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? kPrimaryColor : kTextSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Pestaña "Información": datos del local + mapa de ubicación.
class _InfoTab extends StatelessWidget {
  const _InfoTab();

  static const List<_InfoData> _items = [
    _InfoData(Icons.storefront_outlined, 'Sucursal', 'Casa del Fotoestudio'),
    _InfoData(Icons.receipt_long_outlined, 'NIT', '1028627025'),
    _InfoData(
      Icons.location_city_outlined,
      'Departamento',
      'Santa Cruz de la Sierra',
    ),
    _InfoData(Icons.calendar_today_outlined, 'Días de Atención', 'Lunes a Domingo'),
    _InfoData(Icons.location_on_outlined, 'Dirección', 'Avenida Banzer, 4to. Anillo'),
    _InfoData(Icons.access_time_outlined, 'Horario', '7:00 a 23:00'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final bool twoCols = c.maxWidth >= 480;
            const double gap = 18;
            final double w = twoCols ? (c.maxWidth - gap) / 2 : c.maxWidth;
            return Wrap(
              spacing: gap,
              runSpacing: 16,
              children: [
                for (final item in _items)
                  SizedBox(width: w, child: _InfoRow(data: item)),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        const Text(
          'Ubicación Sucursal : Casa del Fotoestudio',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 220,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: const LatLng(-17.779932121242883, -63.191574216104584),
                initialZoom: 16,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.casa_fotoestudio_pos',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: const LatLng(-17.779932121242883, -63.191574216104584),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        color: Color(0xFFE5484D),
                        size: 38,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoData {
  const _InfoData(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

/// Fila de información: icono + "Etiqueta: valor".
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.data});

  final _InfoData data;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(data.icon, size: 20, color: kTextPrimary),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${data.label}: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                TextSpan(
                  text: data.value,
                  style: const TextStyle(color: kTextSecondary),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 13.5),
          ),
        ),
      ],
    );
  }
}

/// Pestaña "Reportes": reportes hechos (con su respuesta) + generar uno.
class _ReportsTab extends StatelessWidget {
  const _ReportsTab();

  static const List<(String, String, String)> _reports = [
    ('Reporte de ventas diarias', '18/10/2026', 'Aprobado'),
    ('Reporte de inventario', '15/10/2026', 'En revisión'),
    ('Reporte de gastos', '10/10/2026', 'Aprobado'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in _reports) ...[
          _ReportTile(title: r.$1, date: r.$2, status: r.$3),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_chart_outlined, size: 18),
            label: const Text('Generar reporte'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({
    required this.title,
    required this.date,
    required this.status,
  });

  final String title;
  final String date;
  final String status;

  @override
  Widget build(BuildContext context) {
    final bool ok = status == 'Aprobado';
    final Color statusColor = ok
        ? const Color(0xFF10B011)
        : const Color(0xFFD6820C);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: Row(
        children: [
          Icon(
            Icons.description_outlined,
            size: 18,
            color: kTextSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: kTextPrimary,
              ),
            ),
          ),
          Text(
            date,
            style: const TextStyle(fontSize: 12, color: kTextSecondary),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pestaña "Usuario": datos de quien tiene la tienda abierta.
class _UserTab extends StatelessWidget {
  const _UserTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 26,
              backgroundColor: Color(0xFFF1F3F5),
              child: Icon(Icons.person_outline_rounded, color: kTextPrimary),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Javier Arancibia',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Administrador',
                  style: TextStyle(fontSize: 13, color: kTextSecondary),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        const _InfoRow(
          data: _InfoData(
            Icons.badge_outlined,
            'Usuario',
            'javier.arancibia',
          ),
        ),
        const SizedBox(height: 14),
        const _InfoRow(
          data: _InfoData(
            Icons.email_outlined,
            'Correo',
            'javier@fotoestudio.com',
          ),
        ),
        const SizedBox(height: 14),
        const _InfoRow(
          data: _InfoData(Icons.login_outlined, 'Ingresó', '07:43'),
        ),
      ],
    );
  }
}
