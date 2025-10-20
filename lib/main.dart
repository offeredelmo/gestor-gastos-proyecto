import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // 👈 Importa esto
import 'package:get/get_navigation/get_navigation.dart';
import 'package:get/route_manager.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'cargarControllers.dart';
import 'db.dart';
import 'screens/categorias_globales.screen.dart';
import 'screens/inicio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeDatabase();

  // ✅ Inicializar todos los controladores de GetX
  initializeControllers();

  await initializeDateFormatting('es_ES', null);
  Intl.defaultLocale = 'es_ES';

  runApp(const MyApp());
}

Future<void> _initializeDatabase() async {
  try {
    final dbHelper = DatabaseHelper();
    final db = await dbHelper.database;
    print('✅ Base de datos inicializada correctamente');
    print('📍 Ruta: ${db.path}');
  } catch (e) {
    print('❌ Error al inicializar la base de datos: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,

      // 👇 Configuración de localización
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'), // Español
        Locale('en', 'US'), // Inglés (opcional)
      ],
      locale: const Locale('es', 'ES'), // 👈 Locale por defecto

      getPages: [
        GetPage(name: '/', page: () => DashboardScreen()),
        GetPage(
          name: '/categorias-globales',
          page: () => CategoriasGlobalesScreen(),
        ),
      ],
    );
  }
}
