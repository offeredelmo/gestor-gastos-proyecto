import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/categorias_locales.controller.dart';
import '../controllers/gasto.controller.dart';
import '../enums/estados_de_carga.enum.dart';
import '../models/gasto.model.dart';

// ============================================
// CARD DE GASTO ACTUALIZADA
// ============================================

class CardGastoWidget extends StatelessWidget {
  final GastoModel gasto;
  final int proyectoId;
  final VoidCallback onGastoActualizado;

  const CardGastoWidget({
    required this.gasto,
    required this.proyectoId,
    required this.onGastoActualizado,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFormatter = DateFormat('d MMM, yyyy', 'es_ES');

    return InkWell(
      onTap: () {
        // Abrir modal de edición
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => FormularioEditarGastoWidget(
            gasto: gasto,
            proyectoId: proyectoId,
            onGastoActualizado: onGastoActualizado,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gasto.categoriaNombre ?? 'Sin categoría',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateFormatter.format(
                      DateTime.parse(gasto.fecha.toString()),
                    ),
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  if (gasto.notas != null && gasto.notas!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      gasto.notas!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Text(
              '-${formatter.format(gasto.monto)}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// FORMULARIO DE EDITAR GASTO
// ============================================

class FormularioEditarGastoWidget extends StatefulWidget {
  final GastoModel gasto;
  final int proyectoId;
  final VoidCallback onGastoActualizado;

  const FormularioEditarGastoWidget({
    super.key,
    required this.gasto,
    required this.proyectoId,
    required this.onGastoActualizado,
  });

  @override
  State<FormularioEditarGastoWidget> createState() =>
      _FormularioEditarGastoWidgetState();
}

class _FormularioEditarGastoWidgetState
    extends State<FormularioEditarGastoWidget> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _montoController;
  late TextEditingController _notasController;

  final ObtenerCategoriasParaMenuController categoriasController = Get.put(
    ObtenerCategoriasParaMenuController(),
  );
  final ActualizarGastoController actualizarGastoController = Get.put(
    ActualizarGastoController(),
  );
  final EliminarGastoController eliminarGastoController = Get.put(
    EliminarGastoController(),
  );

  CategoriaMenuItem? _categoriaSeleccionada;
  late DateTime _fechaSeleccionada;

  @override
  void initState() {
    super.initState();

    // Inicializar con los datos del gasto existente
    _montoController = TextEditingController(
      text: widget.gasto.monto.toString(),
    );
    _notasController = TextEditingController(text: widget.gasto.notas ?? '');
    _fechaSeleccionada = DateTime.parse(widget.gasto.fecha.toString());

    // Cargar categorías y preseleccionar la actual
    categoriasController.obtenerCategoriasParaMenu(widget.proyectoId).then((_) {
      // Buscar y preseleccionar la categoría actual
      final categorias = categoriasController.categorias;

      if (widget.gasto.categoriaGlobalId != null) {
        _categoriaSeleccionada = categorias.firstWhereOrNull(
          (cat) => cat.esGlobal && cat.id == widget.gasto.categoriaGlobalId,
        );
      } else if (widget.gasto.categoriaLocalId != null) {
        _categoriaSeleccionada = categorias.firstWhereOrNull(
          (cat) => cat.esLocal && cat.id == widget.gasto.categoriaLocalId,
        );
      }

      setState(() {});
    });
  }

  @override
  void dispose() {
    _montoController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle del modal
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Título
                const Text(
                  'Editar Gasto',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 20),

                // Campo: Monto
                const Text(
                  'Monto',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5563),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _montoController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    prefixIcon: const Icon(Icons.attach_money),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa un monto';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Ingresa un monto válido';
                    }
                    if (double.parse(value) <= 0) {
                      return 'El monto debe ser mayor a 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Campo: Categoría
                const Text(
                  'Categoría',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5563),
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final estado = categoriasController.estado.value;

                  if (estado == EstadosDeCarga.cargando) {
                    return Container(
                      height: 56,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  final categorias = categoriasController.categorias;

                  return DropdownButtonFormField<CategoriaMenuItem>(
                    value: _categoriaSeleccionada,
                    decoration: InputDecoration(
                      hintText: 'Selecciona una categoría',
                      prefixIcon: const Icon(Icons.category_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: categorias.map((categoria) {
                      return DropdownMenuItem(
                        value: categoria,
                        child: Row(
                          children: [
                            Text(categoria.nombre),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: categoria.esGlobal
                                    ? Colors.blue.shade50
                                    : Colors.green.shade50,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                categoria.esGlobal ? 'Global' : 'Local',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: categoria.esGlobal
                                      ? Colors.blue.shade700
                                      : Colors.green.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _categoriaSeleccionada = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Por favor selecciona una categoría';
                      }
                      return null;
                    },
                  );
                }),
                const SizedBox(height: 16),

                // Campo: Fecha
                const Text(
                  'Fecha',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5563),
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final fechaSeleccionada = await showDatePicker(
                      context: context,
                      initialDate: _fechaSeleccionada,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                      locale: const Locale('es', 'ES'),
                    );
                    if (fechaSeleccionada != null) {
                      setState(() {
                        _fechaSeleccionada = fechaSeleccionada;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat(
                            'd MMM, yyyy',
                            'es_ES',
                          ).format(_fechaSeleccionada),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Campo: Notas (Opcional)
                const Text(
                  'Notas (Opcional)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5563),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _notasController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Agrega una descripción...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Botones de acción
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _actualizarGasto,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Actualizar Gasto'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _confirmarEliminar,
                        icon: const Icon(Icons.delete_outline, size: 20),
                        label: const Text('Eliminar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red, width: 2),
                          minimumSize: const Size(0, 54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _actualizarGasto() async {
    if (!_formKey.currentState!.validate()) return;

    final gastoActualizado = GastoModel(
      id: widget.gasto.id,
      proyectoId: widget.proyectoId,
      monto: double.parse(_montoController.text),
      categoriaGlobalId: _categoriaSeleccionada!.esGlobal
          ? _categoriaSeleccionada!.id
          : null,
      categoriaLocalId: _categoriaSeleccionada!.esLocal
          ? _categoriaSeleccionada!.id
          : null,
      fecha: DateTime.parse(_fechaSeleccionada.toIso8601String()),
      notas: _notasController.text.isEmpty ? null : _notasController.text,
    );

    final exito = await actualizarGastoController.actualizarGasto(
      gastoActualizado,
    );

    if (exito) {
      Get.snackbar(
        'Éxito',
        actualizarGastoController.mensaje.value,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      Navigator.pop(context);
      widget.onGastoActualizado();
    } else {
      Get.snackbar(
        'Error',
        actualizarGastoController.mensaje.value,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _confirmarEliminar() {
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
            const Text(
              '¿Estás seguro de que quieres eliminar este gasto?',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Esta acción no se puede deshacer',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.red.shade900,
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
              Navigator.pop(context); // Cerrar diálogo de confirmación

              final exito = await eliminarGastoController.eliminarGasto(
                widget.gasto.id!,
              );

              if (exito) {
                Get.snackbar(
                  'Éxito',
                  eliminarGastoController.mensaje.value,
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
                Navigator.pop(context); // Cerrar modal de edición
                widget.onGastoActualizado();
              } else {
                Get.snackbar(
                  'Error',
                  eliminarGastoController.mensaje.value,
                  snackPosition: SnackPosition.TOP,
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
