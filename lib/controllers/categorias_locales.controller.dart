import 'package:get/get.dart';
import '../models/categoria_local.model.dart';
import '../db.dart';
import '../enums/estados_de_carga.enum.dart';

final DatabaseHelper _dbHelper = DatabaseHelper();

// ============================================
// CONTROLADORES DE CATEGORÍAS LOCALES
// ============================================

class CargarCategoriasLocalesController extends GetxController {
  RxList<CategoriaLocalModel> categorias = <CategoriaLocalModel>[].obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Cargar categorías locales de un proyecto específico
  Future<void> cargarCategoriasPorProyecto(int proyectoId) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'categorias_locales',
        where: 'proyecto_id = ? AND eliminado = ?',
        whereArgs: [proyectoId, 0],
        orderBy: 'nombre ASC',
      );

      categorias.value =
          maps.map((map) => CategoriaLocalModel.fromMap(map)).toList();

      estado.value = categorias.isEmpty
          ? EstadosDeCarga.vacio
          : EstadosDeCarga.exito;
    } catch (e) {
      print('Error al cargar categorías locales: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al cargar las categorías: ${e.toString()}';
    }
  }
}

class AgregarCategoriaLocalController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Agregar nueva categoría local
  Future<bool> agregarCategoria(int proyectoId, String nombre) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      // Verificar si ya existe una categoría con ese nombre en este proyecto
      final existente = await db.query(
        'categorias_locales',
        where: 'proyecto_id = ? AND nombre = ?',
        whereArgs: [proyectoId, nombre.trim()],
      );

      if (existente.isNotEmpty) {
        // Si existe pero está eliminada, la reactivamos
        if (existente.first['eliminado'] == 1) {
          await db.update(
            'categorias_locales',
            {'eliminado': 0},
            where: 'id = ?',
            whereArgs: [existente.first['id']],
          );
          mensaje.value = 'Categoría reactivada correctamente';
          estado.value = EstadosDeCarga.exito;
        } else {
          mensaje.value = 'Ya existe una categoría con ese nombre en este proyecto';
          estado.value = EstadosDeCarga.error;
          return false;
        }
      } else {
        // Crear nueva categoría local
        await db.insert(
          'categorias_locales',
          {
            'proyecto_id': proyectoId,
            'nombre': nombre.trim(),
          },
        );
        mensaje.value = 'Categoría creada correctamente';
        estado.value = EstadosDeCarga.exito;
      }

      return true;
    } catch (e) {
      print('Error al agregar categoría local: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al agregar la categoría: ${e.toString()}';
      return false;
    }
  }
}

class EliminarCategoriaLocalController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Eliminar categoría local (soft delete)
  Future<bool> eliminarCategoria(int id) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      await db.update(
        'categorias_locales',
        {'eliminado': 1},
        where: 'id = ?',
        whereArgs: [id],
      );

      mensaje.value = 'Categoría eliminada correctamente';
      estado.value = EstadosDeCarga.exito;

      return true;
    } catch (e) {
      print('Error al eliminar categoría local: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al eliminar la categoría: ${e.toString()}';
      return false;
    }
  }
}

class ObtenerCategoriasDisponiblesController extends GetxController {
  RxList<Map<String, dynamic>> categoriasGlobales = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> categoriasLocales = <Map<String, dynamic>>[].obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Obtener todas las categorías disponibles para un proyecto (globales + locales)
  Future<void> obtenerCategoriasDisponibles(int proyectoId) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      // Categorías globales
      final globales = await db.query(
        'categorias_globales',
        where: 'eliminado = ?',
        whereArgs: [0],
        orderBy: 'nombre ASC',
      );

      // Categorías locales del proyecto
      final locales = await db.query(
        'categorias_locales',
        where: 'proyecto_id = ? AND eliminado = ?',
        whereArgs: [proyectoId, 0],
        orderBy: 'nombre ASC',
      );

      categoriasGlobales.value = globales;
      categoriasLocales.value = locales;

      estado.value = EstadosDeCarga.exito;
    } catch (e) {
      print('Error al obtener categorías disponibles: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al obtener las categorías: ${e.toString()}';
    }
  }
}
class ObtenerCategoriasParaMenuController extends GetxController {
  // Lista combinada de categorías para mostrar en un DropdownButton o MenuItem
  RxList<CategoriaMenuItem> categorias = <CategoriaMenuItem>[].obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Obtener categorías globales y locales en una sola lista unificada
  Future<void> obtenerCategoriasParaMenu(int proyectoId) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      // Query combinada con UNION envuelta en subconsulta para poder ordenar
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT * FROM (
          SELECT 
            id,
            nombre,
            'local' as tipo
          FROM categorias_locales
          WHERE proyecto_id = ? AND eliminado = 0
          
          UNION ALL
          
          SELECT 
            id,
            nombre,
            'global' as tipo
          FROM categorias_globales
          WHERE eliminado = 0
        )
        ORDER BY 
          CASE 
            WHEN tipo = 'local' THEN 1 
            WHEN tipo = 'global' THEN 2 
          END,
          nombre ASC
      ''', [proyectoId]);

      categorias.value = maps.map((map) => CategoriaMenuItem.fromMap(map)).toList();

      estado.value = categorias.isEmpty 
          ? EstadosDeCarga.vacio 
          : EstadosDeCarga.exito;
    } catch (e) {
      print('Error al obtener categorías para menú: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al cargar las categorías: ${e.toString()}';
    }
  }
}

// Modelo auxiliar para las categorías en el menú
class CategoriaMenuItem {
  final int id;
  final String nombre;
  final String tipo; // 'global' o 'local'

  CategoriaMenuItem({
    required this.id,
    required this.nombre,
    required this.tipo,
  });

  factory CategoriaMenuItem.fromMap(Map<String, dynamic> map) {
    return CategoriaMenuItem(
      id: map['id'],
      nombre: map['nombre'],
      tipo: map['tipo'],
    );
  }

  // Helpers para identificar el tipo
  bool get esGlobal => tipo == 'global';
  bool get esLocal => tipo == 'local';
}