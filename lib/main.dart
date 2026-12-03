import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/editar_perfil_screen.dart';
import 'screens/inicio_screen.dart';
import 'screens/login_screen.dart';
import 'screens/materia_detalle_screen.dart';
import 'screens/materia_form_screen.dart';
import 'screens/recuperar_screen.dart';
import 'screens/registro_screen.dart';
import 'screens/tarea_detalle_screen.dart';
import 'screens/tarea_form_screen.dart';
import 'services/notificaciones.dart';
import 'services/sesion.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  await Sesion.cargar();
  await Notificaciones.iniciar();
  runApp(const TareApp());
}

class TareApp extends StatelessWidget {
  const TareApp({super.key});

  static const Color colorPrincipal = Color(0xFF3F51B5);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaApp,
      builder: (context, modo, _) {
        return MaterialApp(
          title: 'TareApp',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorSchemeSeed: colorPrincipal, brightness: Brightness.light, useMaterial3: true),
          darkTheme: ThemeData(colorSchemeSeed: colorPrincipal, brightness: Brightness.dark, useMaterial3: true),
          themeMode: modo,
          locale: const Locale('es', 'MX'),
          supportedLocales: const [Locale('es', 'MX'), Locale('es'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: Sesion.usuarioId == null ? '/login' : '/inicio',
          routes: {
            '/login': (context) => const LoginScreen(),
            '/registro': (context) => const RegistroScreen(),
            '/recuperar': (context) => const RecuperarScreen(),
            '/inicio': (context) => const InicioScreen(),
            '/tarea': (context) => const TareaDetalleScreen(),
            '/tarea_form': (context) => const TareaFormScreen(),
            '/materia': (context) => const MateriaDetalleScreen(),
            '/materia_form': (context) => const MateriaFormScreen(),
            '/editar_perfil': (context) => const EditarPerfilScreen(),
          },
        );
      },
    );
  }
}
