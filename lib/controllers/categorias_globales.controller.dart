import 'package:get/get.dart';
import '../models/categoria_global.model.dart';
import '../db.dart';
import '../enums/estados_de_carga.enum.dart';

final DatabaseHelper _dbHelper = DatabaseHelper();

// ============================================
// CONTROLADORES DE CATEGORÍAS GLOBALES
// ============================================

class CargarCategoriasGlobalesController extends GetxController {
  RxList<CategoriaGlobalModel> categorias = <CategoriaGlobalModel>[].obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Cargar todas las categorías globales no eliminadas
  Future<void> cargarCategorias() async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'categorias_globales',
        where: 'eliminado = ?',
        whereArgs: [0],
        orderBy: 'nombre ASC',
      );

      categorias.value =
          maps.map((map) => CategoriaGlobalModel.fromMap(map)).toList();

      estado.value = categorias.isEmpty
          ? EstadosDeCarga.vacio
          : EstadosDeCarga.exito;
    } catch (e) {
      print('Error al cargar categorías globales: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al cargar las categorías: ${e.toString()}';
    }
  }
}

class AgregarCategoriaGlobalController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Agregar nueva categoría global
  Future<bool> agregarCategoria(String nombre) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      // Verificar si ya existe una categoría con ese nombre
      final existente = await db.query(
        'categorias_globales',
        where: 'nombre = ?',
        whereArgs: [nombre.trim()],
      );

      if (existente.isNotEmpty) {
        // Si existe pero está eliminada, la reactivamos
        if (existente.first['eliminado'] == 1) {
          await db.update(
            'categorias_globales',
            {'eliminado': 0},
            where: 'id = ?',
            whereArgs: [existente.first['id']],
          );
          mensaje.value = 'Categoría reactivada correctamente';
          estado.value = EstadosDeCarga.exito;
        } else {
          mensaje.value = 'Ya existe una categoría con ese nombre';
          estado.value = EstadosDeCarga.error;
          return false;
        }
      } else {
        // Crear nueva categoría
        await db.insert(
          'categorias_globales',
          {'nombre': nombre.trim()},
        );
        mensaje.value = 'Categoría creada correctamente';
        estado.value = EstadosDeCarga.exito;
      }

      return true;
    } catch (e) {
      print('Error al agregar categoría global: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al agregar la categoría: ${e.toString()}';
      return false;
    }
  }
}

class EliminarCategoriaGlobalController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Eliminar categoría global (soft delete)
  Future<bool> eliminarCategoria(int id) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      await db.update(
        'categorias_globales',
        {'eliminado': 1},
        where: 'id = ?',
        whereArgs: [id],
      );

      mensaje.value = 'Categoría eliminada correctamente';
      estado.value = EstadosDeCarga.exito;

      return true;
    } catch (e) {
      print('Error al eliminar categoría global: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al eliminar la categoría: ${e.toString()}';
      return false;
    }
  }
}

class ActualizarCategoriaGlobalController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Actualizar nombre de categoría global
  Future<bool> actualizarCategoria(int id, String nuevoNombre) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      // Verificar que no exista otra categoría con el mismo nombre
      final existente = await db.query(
        'categorias_globales',
        where: 'nombre = ? AND id != ?',
        whereArgs: [nuevoNombre.trim(), id],
      );

      if (existente.isNotEmpty) {
        mensaje.value = 'Ya existe otra categoría con ese nombre';
        estado.value = EstadosDeCarga.error;
        return false;
      }

      await db.update(
        'categorias_globales',
        {'nombre': nuevoNombre.trim()},
        where: 'id = ?',
        whereArgs: [id],
      );

      mensaje.value = 'Categoría actualizada correctamente';
      estado.value = EstadosDeCarga.exito;

      return true;
    } catch (e) {
      print('Error al actualizar categoría global: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al actualizar la categoría: ${e.toString()}';
      return false;
    }
  }
}

class ObtenerCategoriaGlobalPorIdController extends GetxController {
  Rx<CategoriaGlobalModel?> categoria = Rx<CategoriaGlobalModel?>(null);
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Obtener categoría por ID
  Future<void> obtenerCategoriaPorId(int id) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'categorias_globales',
        where: 'id = ? AND eliminado = ?',
        whereArgs: [id, 0],
      );

      if (maps.isNotEmpty) {
        categoria.value = CategoriaGlobalModel.fromMap(maps.first);
        estado.value = EstadosDeCarga.exito;
      } else {
        categoria.value = null;
        estado.value = EstadosDeCarga.vacio;
        mensaje.value = 'Categoría no encontrada';
      }
    } catch (e) {
      print('Error al obtener categoría global: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al obtener la categoría: ${e.toString()}';
    }
  }
}

class ContarUsosCategoriasGlobalController extends GetxController {
  RxInt totalUsos = 0.obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Contar cuántos gastos usan una categoría global específica
  Future<void> contarUsos(int categoriaId) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      final resultado = await db.rawQuery(
        'SELECT COUNT(*) as total FROM gastos WHERE categoria_global_id = ?',
        [categoriaId],
      );

      totalUsos.value = resultado.first['total'] as int? ?? 0;
      estado.value = EstadosDeCarga.exito;
    } catch (e) {
      print('Error al contar usos de categoría: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al contar los usos: ${e.toString()}';
    }
  }
}