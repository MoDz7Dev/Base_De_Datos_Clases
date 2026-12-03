import 'package:casa_fotoestudio_pos/config/router/app_routes.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/adelantos/adelantos_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/asistencias/asistencias_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/cuadrar_caja/cuadrar_caja_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/gastos_caja/gastos_caja_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/historial/historial_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/productos_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/inventario/stock_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/login/login_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/screens/ventas/ventas_screen.dart';
import 'package:casa_fotoestudio_pos/presentation/shell/main_shell.dart';
import 'package:go_router/go_router.dart';

/// Configuración de navegación.
///
/// [ShellRoute] envuelve TODAS las pantallas con [MainShell], de modo que la
/// barra lateral se mantiene constante y solo cambia el contenido (child)
/// según la ruta activa.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  routes: [
    // El login va FUERA del ShellRoute: se muestra sin barra lateral.
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: AppRoutes.historial,
          builder: (context, state) => const HistorialScreen(),
        ),
        GoRoute(
          path: AppRoutes.inventarioStock,
          builder: (context, state) => const StockScreen(),
        ),
        GoRoute(
          path: AppRoutes.inventarioProductos,
          builder: (context, state) => const ProductosScreen(),
        ),
        GoRoute(
          path: AppRoutes.ventas,
          builder: (context, state) => const VentasScreen(),
        ),
        GoRoute(
          path: AppRoutes.asistencias,
          builder: (context, state) => const AsistenciasScreen(),
        ),
        GoRoute(
          path: AppRoutes.adelantos,
          builder: (context, state) => const AdelantosScreen(),
        ),
        GoRoute(
          path: AppRoutes.cuadrarCaja,
          builder: (context, state) => const CuadrarCajaScreen(),
        ),
        GoRoute(
          path: AppRoutes.gastosCaja,
          builder: (context, state) => const GastosCajaScreen(),
        ),
      ],
    ),
  ],
);
