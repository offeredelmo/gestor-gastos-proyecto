import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/categorias_locales.controller.dart';
import '../enums/estados_de_carga.enum.dart';
import '../widgets/card_categoria_widget.dart';
import '../widgets/respuestas_estados.widget.dart';

class CategoriasLocalesScreen extends StatefulWidget {
  final int proyectoId;
  final String nombreProyecto;

  const CategoriasLocalesScreen({
    super.key,
    required this.proyectoId,
    required this.nombreProyecto,
  });

  @override
  State<CategoriasLocalesScreen> createState() =>
      _CategoriasLocalesScreenState();
}

class _CategoriasLocalesScreenState extends State<CategoriasLocalesScreen> {
  final CargarCategoriasLocalesController cargarController =
      Get.put(CargarCategoriasLocalesController());
  final AgregarCategoriaLocalController agregarController =
      Get.put(AgregarCategoriaLocalController());
  final EliminarCategoriaLocalController eliminarController =
      Get.put(EliminarCategoriaLocalController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      cargarController.cargarCategoriasPorProyecto(widget.proyectoId);
    });
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF3B82F6);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Categorías Locales',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.nombreProyecto,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.normal,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Botón para agregar categoría
            ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Nueva Categoría Local'),
              onPressed: () => _mostrarDialogoAgregar(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Información adicional
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Las categorías locales son exclusivas de este proyecto',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Encabezado de la lista
            const Text(
              'CATEGORÍAS DEL PROYECTO',
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
            const Text(
              '* Toca para eliminar una categoría',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),

            // Lista de categorías locales
            Expanded(
              child: Obx(() {
                final estado = cargarController.estado.value;

                if (estado == EstadosDeCarga.cargando) {
                  return EstadosWidget.cargando(
                    mensaje: 'Cargando categorías...',
                  );
                }

                if (estado == EstadosDeCarga.error) {
                  return EstadosWidget.error(
                    titulo: 'Error al cargar categorías',
                    mensaje: cargarController.mensaje.value,
                  );
                }

                if (estado == EstadosDeCarga.exito ||
                    estado == EstadosDeCarga.vacio) {
                  final categorias = cargarController.categorias;

                  if (categorias.isEmpty) {
                    return EstadosWidget.vacio(
                      titulo: 'No hay categorías locales',
                      mensaje:
                          'Crea categorías específicas para este proyecto.',
                      icono: Icons.folder_outlined,
                    );
                  }

                  return ListView.builder(
                    itemCount: categorias.length,
                    itemBuilder: (context, index) {
                      final categoria = categorias[index];
                      return CardCategoriaWidget(
                        categoria: categoria,
                        onLongPress: () =>
                            _confirmarEliminacion(context, categoria),
                      );
                    },
                  );
                }

                return EstadosWidget.estadoNoReconocido();
              }),
            ),
          ],
        ),
      ),
    );
  }

  // Diálogo para agregar nueva categoría local
  void _mostrarDialogoAgregar(BuildContext context) {
    final TextEditingController nombreController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Nueva Categoría Local',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Para: ${widget.nombreProyecto}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Nombre de la categoría',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nombreController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Ej. Souvenirs',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final nombre = nombreController.text.trim();
              if (nombre.isEmpty) {
                Get.snackbar(
                  'Campo requerido',
                  'Por favor ingresa un nombre para la categoría',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
                return;
              }

              Navigator.pop(context);

              final exito = await agregarController.agregarCategoria(
                widget.proyectoId,
                nombre,
              );

              if (exito) {
                Get.snackbar(
                  'Éxito',
                  agregarController.mensaje.value,
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
                cargarController.cargarCategoriasPorProyecto(widget.proyectoId);
              } else {
                Get.snackbar(
                  'Error',
                  agregarController.mensaje.value,
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Crear',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // Confirmar eliminación de categoría local
  void _confirmarEliminacion(BuildContext context, categoria) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Confirmar Eliminación',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Estás seguro de que quieres eliminar la categoría "${categoria.nombre}"?',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Esta acción no se puede deshacer',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                color: Color(0xFF3B82F6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              final exito = await eliminarController.eliminarCategoria(
                categoria.id,
              );

              if (exito) {
                Get.snackbar(
                  'Éxito',
                  eliminarController.mensaje.value,
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
                cargarController.cargarCategoriasPorProyecto(widget.proyectoId);
              } else {
                Get.snackbar(
                  'Error',
                  eliminarController.mensaje.value,
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Eliminar',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}