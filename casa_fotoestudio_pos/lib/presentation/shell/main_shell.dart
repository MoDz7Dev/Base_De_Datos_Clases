import 'package:casa_fotoestudio_pos/config/app_breakpoints.dart';
import 'package:casa_fotoestudio_pos/config/router/app_routes.dart';
import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/presentation/shell/app_top_bar.dart';
import 'package:casa_fotoestudio_pos/presentation/shell/side_menu.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Cascarón de la app.
///
/// Mantiene la barra lateral constante mientras cambia el contenido ([child])
/// según la ruta activa de go_router. Es el mismo código para web y móvil:
/// solo cambia la forma de presentar la barra.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    final String title = AppRoutes.titleFor(location);

    // WEB / TABLET: barra lateral fija a la izquierda.
    if (AppBreakpoints.isDesktop(context)) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Row(
          // 'stretch' hace que la barra lateral llene TODA la altura
          // (si no, el Row la centra verticalmente por defecto).
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SideMenu(),
            const VerticalDivider(width: 1, thickness: 1, color: kBorderColor),
            Expanded(
              child: Column(
                children: [
                  // Barra superior común a TODAS las secciones.
                  AppTopBar(title: title),
                  const Divider(height: 1, thickness: 1, color: kBorderColor),
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // MÓVIL: la MISMA barra dentro de un Drawer + barra superior compacta.
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: kTextPrimary),
        title: Text(
          title,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
        actions: const [
          CircleIconButton(
            icon: Icons.notifications_none_rounded,
            badge: '21',
          ),
          SizedBox(width: 6),
          CircleIconButton(icon: Icons.person_outline_rounded),
          SizedBox(width: 12),
        ],
      ),
      drawer: const Drawer(child: SideMenu()),
      body: child,
    );
  }
}
