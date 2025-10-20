import 'package:get/get.dart';
import '../models/proyecto.model.dart';
import '../db.dart';
import '../enums/estados_de_carga.enum.dart';

final DatabaseHelper _dbHelper = DatabaseHelper();

// ============================================
// CONTROLADORES DE PROYECTOS
// ============================================

class CargarProyectosController extends GetxController {
  RxList<ProyectoModel> proyectos = <ProyectoModel>[].obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Cargar todos los proyectos
  Future<void> cargarProyectos() async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;

      // Query con SUM para obtener el gasto total por proyecto
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        p.id,
        p.titulo,
        p.descripcion,
        p.color,
        p.fecha_inicio,
        p.fecha_fin,
        p.created_at,
        p.updated_at,
        COALESCE(SUM(g.monto), 0.0) as gasto_total
      FROM proyectos p
      LEFT JOIN gastos g ON p.id = g.proyecto_id
      GROUP BY p.id
      ORDER BY p.created_at DESC
    ''');

      proyectos.value = maps.map((map) => ProyectoModel.fromMap(map)).toList();

      estado.value = EstadosDeCarga.exito;
    } catch (e) {
      print('Error al cargar proyectos: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al cargar los proyectos: ${e.toString()}';
    }
  }
}

class AgregarProyectoController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Agregar nuevo proyecto
  Future<bool> agregarProyecto(ProyectoModel proyecto) async {
    //ya que como es una unica isntacia cada vez que se termian el metodo se debe inicializar de neuvo ya sea exitoso o error
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      await db.insert('proyectos', proyecto.toMap());
      print('Proyecto agregado a la base de datos');
      mensaje.value = 'Proyecto creado correctamente';
      estado.value = EstadosDeCarga.exito;
      Get.find<CargarProyectosController>().cargarProyectos();

      return true;
    } catch (e) {
      print('Error al agregar proyecto: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al crear el proyecto: ${e.toString()}';

      return false;
    }
  }
}

class ActualizarProyectoController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Actualizar proyecto existente
  Future<bool> actualizarProyecto(ProyectoModel proyecto) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      await db.update(
        'proyectos',
        proyecto.toMap(),
        where: 'id = ?',
        whereArgs: [proyecto.id],
      );

      mensaje.value = 'Proyecto actualizado correctamente';
      estado.value = EstadosDeCarga.exito;

      return true;
    } catch (e) {
      print('Error al actualizar proyecto: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al actualizar el proyecto: ${e.toString()}';
      return false;
    }
  }
}

class EliminarProyectoController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Eliminar proyecto (eliminación en cascada automática)
  Future<bool> eliminarProyecto(int id) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      await db.delete('proyectos', where: 'id = ?', whereArgs: [id]);

      mensaje.value = 'Proyecto eliminado correctamente';
      estado.value = EstadosDeCarga.exito;
      Get.find<CargarProyectosController>().cargarProyectos();
      return true;
    } catch (e) {
      print('Error al eliminar proyecto: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al eliminar el proyecto: ${e.toString()}';
      return false;
    }
  }
}

class ObtenerProyectoPorIdController extends GetxController {
  Rx<ProyectoModel?> proyecto = Rx<ProyectoModel?>(null);
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Obtener proyecto por ID
  Future<void> obtenerProyectoPorId(int id) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'proyectos',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        proyecto.value = ProyectoModel.fromMap(maps.first);
        estado.value = EstadosDeCarga.exito;
      } else {
        proyecto.value = null;
        estado.value = EstadosDeCarga.vacio;
        mensaje.value = 'Proyecto no encontrado';
      }
    } catch (e) {
      print('Error al obtener proyecto: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al obtener el proyecto: ${e.toString()}';
    }
  }
}

class FinalizarProyectoController extends GetxController {
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Marcar proyecto como finalizado
  Future<bool> finalizarProyecto(int id) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      await db.update(
        'proyectos',
        {'fecha_fin': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [id],
      );

      mensaje.value = 'Proyecto finalizado correctamente';
      estado.value = EstadosDeCarga.exito;

      return true;
    } catch (e) {
      print('Error al finalizar proyecto: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al finalizar el proyecto: ${e.toString()}';
      return false;
    }
  }
}

class ObtenerGastoTotalProyectoController extends GetxController {
  RxDouble gastoTotal = 0.0.obs;
  Rx<EstadosDeCarga> estado = EstadosDeCarga.iniciando.obs;
  RxString mensaje = ''.obs;

  // Obtener gasto total de un proyecto
  Future<void> obtenerGastoTotal(int proyectoId) async {
    try {
      estado.value = EstadosDeCarga.cargando;
      mensaje.value = '';

      final db = await _dbHelper.database;
      final resultado = await db.rawQuery(
        'SELECT SUM(monto) as total FROM gastos WHERE proyecto_id = ?',
        [proyectoId],
      );

      gastoTotal.value = resultado.first['total'] as double? ?? 0.0;
      estado.value = EstadosDeCarga.exito;
    } catch (e) {
      print('Error al obtener gasto total: $e');
      estado.value = EstadosDeCarga.error;
      mensaje.value = 'Error al calcular el gasto total: ${e.toString()}';
    }
  }
}
