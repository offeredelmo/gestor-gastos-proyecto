import 'package:get/get.dart';
import '../models/gasto.model.dart';
import '../db.dart';
import '../enums/estados_de_carga.enum.dart';

final DatabaseHelper _dbHelper = DatabaseHelper();

// ============================================
// CONTROLADORES DE GASTOS
// ============================================

class CargarGastosPorProyectoController extends GetxController {
  RxList<GastoModel> gastos = <GastoModel>[].obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Cargar gastos de un proyecto con nombre de categoría
  Future<void> cargarGastos(int proyectoId) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      // Query con JOIN para obtener el nombre de la categoría
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT 
          g.id,
          g.proyecto_id,
          g.monto,
          g.categoria_global_id,
          g.categoria_local_id,
          g.fecha,
          g.notas,
          g.created_at,
          g.updated_at,
          COALESCE(cg.nombre, cl.nombre) as categoria_nombre,
          CASE 
            WHEN g.categoria_global_id IS NOT NULL THEN 'global'
            ELSE 'local'
          END as categoria_tipo
        FROM gastos g
        LEFT JOIN categorias_globales cg ON g.categoria_global_id = cg.id
        LEFT JOIN categorias_locales cl ON g.categoria_local_id = cl.id
        WHERE g.proyecto_id = ?
        ORDER BY g.fecha DESC
      ''', [proyectoId]);

      gastos.value = maps.map((map) => GastoModel.fromMap(map)).toList();

      estado.value = gastos.isEmpty 
          ? EstadosDeCarga.vacio 
          : EstadosDeCarga.exito;
    } catch (e) {
      print('Error al cargar gastos: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al cargar los gastos: ${e.toString()}';
    }
  }
}

class AgregarGastoController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Agregar nuevo gasto
  Future<bool> agregarGasto(GastoModel gasto) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      await db.insert('gastos', gasto.toMap());

      mensaje.value = 'Gasto registrado correctamente';
      estado.value = EstadosDeCarga.exito;

      return true;
    } catch (e) {
      print('Error al agregar gasto: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al registrar el gasto: ${e.toString()}';
      return false;
    }
  }
}

class ActualizarGastoController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Actualizar gasto existente
  Future<bool> actualizarGasto(GastoModel gasto) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      await db.update(
        'gastos',
        gasto.toMap(),
        where: 'id = ?',
        whereArgs: [gasto.id],
      );

      mensaje.value = 'Gasto actualizado correctamente';
      estado.value = EstadosDeCarga.exito;

      return true;
    } catch (e) {
      print('Error al actualizar gasto: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al actualizar el gasto: ${e.toString()}';
      return false;
    }
  }
}

class EliminarGastoController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Eliminar gasto
  Future<bool> eliminarGasto(int id) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      await db.delete(
        'gastos',
        where: 'id = ?',
        whereArgs: [id],
      );

      mensaje.value = 'Gasto eliminado correctamente';
      estado.value = EstadosDeCarga.exito;

      return true;
    } catch (e) {
      print('Error al eliminar gasto: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al eliminar el gasto: ${e.toString()}';
      return false;
    }
  }
}

class ObtenerGastosPorCategoriaController extends GetxController {
  RxList<GastoModel> gastos = <GastoModel>[].obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Obtener gastos filtrados por categoría
  Future<void> obtenerGastosPorCategoria(
    int proyectoId,
    int? categoriaGlobalId,
    int? categoriaLocalId,
  ) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      String whereClause = 'proyecto_id = ?';
      List<dynamic> whereArgs = [proyectoId];

      if (categoriaGlobalId != null) {
        whereClause += ' AND categoria_global_id = ?';
        whereArgs.add(categoriaGlobalId);
      } else if (categoriaLocalId != null) {
        whereClause += ' AND categoria_local_id = ?';
        whereArgs.add(categoriaLocalId);
      }

      final List<Map<String, dynamic>> maps = await db.query(
        'gastos',
        where: whereClause,
        whereArgs: whereArgs,
        orderBy: 'fecha DESC',
      );

      gastos.value = maps.map((map) => GastoModel.fromMap(map)).toList();

      estado.value = gastos.isEmpty 
          ? EstadosDeCarga.vacio 
          : EstadosDeCarga.exito;
    } catch (e) {
      print('Error al obtener gastos por categoría: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al filtrar los gastos: ${e.toString()}';
    }
  }
}

class ObtenerGastosPorRangoFechasController extends GetxController {
  RxList<GastoModel> gastos = <GastoModel>[].obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Obtener gastos por rango de fechas
  Future<void> obtenerGastosPorRango(
    int proyectoId,
    DateTime fechaInicio,
    DateTime fechaFin,
  ) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      final List<Map<String, dynamic>> maps = await db.query(
        'gastos',
        where: 'proyecto_id = ? AND fecha BETWEEN ? AND ?',
        whereArgs: [
          proyectoId,
          fechaInicio.toIso8601String(),
          fechaFin.toIso8601String(),
        ],
        orderBy: 'fecha DESC',
      );

      gastos.value = maps.map((map) => GastoModel.fromMap(map)).toList();

      estado.value = gastos.isEmpty 
          ? EstadosDeCarga.vacio 
          : EstadosDeCarga.exito;
    } catch (e) {
      print('Error al obtener gastos por rango: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al filtrar los gastos: ${e.toString()}';
    }
  }
}