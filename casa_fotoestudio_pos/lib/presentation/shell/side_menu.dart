import 'package:casa_fotoestudio_pos/config/router/app_routes.dart';
import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Barra lateral con la navegación principal.
///
/// Es la MISMA para web y móvil: en web/tablet se muestra fija (dentro de
/// [MainShell]) y en móvil dentro de un [Drawer].
class SideMenu extends StatefulWidget {
  const SideMenu({super.key});

  @override
  State<SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends State<SideMenu> {
  bool _inventarioOpen = false;

  void _go(BuildContext context, String route) {
    context.go(route);
    // En móvil, cierra el drawer después de navegar.
    Scaffold.maybeOf(context)?.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;

    return Container(
      width: 290,
      color: Colors.white,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SideMenuHeader(),
              const SizedBox(height: 5),
              const _SectionTitle('Main Menú'),
              _MenuTile(
                icon: Icons.grid_view_outlined,
                label: 'Dashboard',
                selected: location == AppRoutes.dashboard,
                onTap: () => _go(context, AppRoutes.dashboard),
              ),
              _MenuTile(
                icon: Icons.history,
                label: 'Historial',
                selected: location == AppRoutes.historial,
                onTap: () => _go(context, AppRoutes.historial),
              ),
              _MenuTile(
                icon: Icons.inventory_2_outlined,
                label: 'Inventario',
                selected: location.startsWith('/inventario'),
                trailing: Icon(
                  _inventarioOpen ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: const Color(0xFF6B7280),
                ),
                onTap: () => setState(() => _inventarioOpen = !_inventarioOpen),
              ),
              if (_inventarioOpen)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(left: 26, top: 2, bottom: 2),
                  decoration: const BoxDecoration(
                    // Línea vertical guía (estilo árbol).
                    border: Border(
                      left: BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SubMenuTile(
                        label: 'Stock',
                        selected: location == AppRoutes.inventarioStock,
                        onTap: () => _go(context, AppRoutes.inventarioStock),
                      ),
                      _SubMenuTile(
                        label: 'Productos',
                        selected: location == AppRoutes.inventarioProductos,
                        onTap: () =>
                            _go(context, AppRoutes.inventarioProductos),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              const _SectionTitle('Tienda'),
              _MenuTile(
                icon: Icons.attach_money,
                label: 'Ventas',
                selected: location == AppRoutes.ventas,
                onTap: () => _go(context, AppRoutes.ventas),
              ),
              _MenuTile(
                icon: Icons.person_outline,
                label: 'Asistencias',
                selected: location == AppRoutes.asistencias,
                onTap: () => _go(context, AppRoutes.asistencias),
              ),
              _MenuTile(
                icon: Icons.assignment_outlined,
                label: 'Adelantos',
                selected: location == AppRoutes.adelantos,
                onTap: () => _go(context, AppRoutes.adelantos),
              ),
              _MenuTile(
                icon: Icons.point_of_sale_outlined,
                label: 'Cuadrar caja',
                selected: location == AppRoutes.cuadrarCaja,
                onTap: () => _go(context, AppRoutes.cuadrarCaja),
              ),
              _MenuTile(
                icon: Icons.receipt_long_outlined,
                label: 'Gastos de caja',
                selected: location == AppRoutes.gastosCaja,
                onTap: () => _go(context, AppRoutes.gastosCaja),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Encabezado de la barra lateral (logo + nombre del local).
class _SideMenuHeader extends StatelessWidget {
  const _SideMenuHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo_fotoestudio_1024x1024.png',
            height: 70,
            fit: BoxFit.contain,
          ),
          const Expanded(
            child: Text(
              'CASA DEL FOTO\nESTUDIO',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                height: 1.1,
                color: Color(0xFF111827),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

/// Título de sección ("Main Menú", "Tienda").
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF111827),
        ),
      ),
    );
  }
}

/// Item principal del menú (con icono y estado seleccionado).
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Color foreground =
        selected ? const Color(0xFFFFF8F8) : const Color(0xFF4B5563);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? kPrimaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? kBorderColor : Colors.transparent,
              width: 1
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: foreground,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Sub-item del menú (Stock, Productos).
class _SubMenuTile extends StatelessWidget {
  const _SubMenuTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, right: 12, top: 1, bottom: 1),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            // Resaltado suave (como en la referencia) en vez de una "píldora".
            color: selected ? const Color(0xFFF3F4F6) : Colors.transparent,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? const Color(0xFF111827)
                  : const Color(0xFF6B7280),
            ),
          ),
        ),
      ),
    );
  }
}
