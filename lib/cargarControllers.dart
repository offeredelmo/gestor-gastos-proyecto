import 'package:get/get.dart';
import 'controllers/proyectos.controller.dart';
import 'controllers/gasto.controller.dart';
import 'controllers/categorias_globales.controller.dart';
import 'controllers/categorias_locales.controller.dart';

/// Inicializa todos los controladores de GetX
/// Llama esta función en main.dart antes de runApp()
void initializeControllers() {
  // ========== CONTROLADORES DE PROYECTOS ==========
  Get.put<CargarProyectosController>(CargarProyectosController());
  Get.put<ActualizarProyectoController>(ActualizarProyectoController());
  Get.put<ObtenerProyectoPorIdController>(ObtenerProyectoPorIdController());
  Get.put<FinalizarProyectoController>(FinalizarProyectoController());
  Get.put<ObtenerGastoTotalProyectoController>(ObtenerGastoTotalProyectoController());

  // ========== CONTROLADORES DE GASTOS ==========
  Get.put<CargarGastosPorProyectoController>(CargarGastosPorProyectoController());
  Get.put<AgregarGastoController>(AgregarGastoController());
  Get.put<ActualizarGastoController>(ActualizarGastoController());
  Get.put<EliminarGastoController>(EliminarGastoController());
  Get.put<ObtenerGastosPorCategoriaController>(ObtenerGastosPorCategoriaController());
  Get.put<ObtenerGastosPorRangoFechasController>(ObtenerGastosPorRangoFechasController());

  // ========== CONTROLADORES DE CATEGORÍAS GLOBALES ==========
  Get.put<ActualizarCategoriaGlobalController>(ActualizarCategoriaGlobalController());
  Get.put<ObtenerCategoriaGlobalPorIdController>(ObtenerCategoriaGlobalPorIdController());

  // ========== CONTROLADORES DE CATEGORÍAS LOCALES ==========
  Get.put<CargarCategoriasLocalesController>(CargarCategoriasLocalesController());
  Get.put<AgregarCategoriaLocalController>(AgregarCategoriaLocalController());
  Get.put<EliminarCategoriaLocalController>(EliminarCategoriaLocalController());
  Get.put<ObtenerCategoriasDisponiblesController>(ObtenerCategoriasDisponiblesController());
  Get.put<ObtenerCategoriasParaMenuController>(ObtenerCategoriasParaMenuController());
}
