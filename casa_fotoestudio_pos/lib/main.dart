import 'package:casa_fotoestudio_pos/config/app_shell.dart';
import 'package:casa_fotoestudio_pos/config/theme/app_theme.dart';
import 'package:casa_fotoestudio_pos/config/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Hace que la app dibuje detrás de las barras superior e inferior
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // Configura los colores de las barras del sistema
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      // Barra de estado superior (batería, hora, wifi)
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Íconos oscuros (negro)

      // Barra de navegación inferior (botones o barra de gestos)
      systemNavigationBarColor: Colors.white, // transparente
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark, 
      systemNavigationBarContrastEnforced: false,
    ),
    
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSystemBars(
      child: MaterialApp.router(
        theme: AppTheme().theme(),
        debugShowCheckedModeBanner: false,
        routerConfig: appRouter,
      ),
    );
  }
}