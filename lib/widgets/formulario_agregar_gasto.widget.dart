import 'package:administrador_gastos/enums/estados_de_carga.enum.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';

import '../controllers/categorias_locales.controller.dart';
import '../controllers/gasto.controller.dart';
import '../models/gasto.model.dart';

// Widget del formulario para agregar gasto
class FormularioAgregarGastoWidget extends StatefulWidget {
  final int proyectoId;
  final VoidCallback onGastoAgregado;

  const FormularioAgregarGastoWidget({
    super.key,
    required this.proyectoId,
    required this.onGastoAgregado,
  });

  @override
  State<FormularioAgregarGastoWidget> createState() =>
      _FormularioAgregarGastoWidgetState();
}

class _FormularioAgregarGastoWidgetState
    extends State<FormularioAgregarGastoWidget> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _montoController = TextEditingController();
  final TextEditingController _notasController = TextEditingController();

  final ObtenerCategoriasParaMenuController categoriasController = Get.put(
    ObtenerCategoriasParaMenuController(),
  );
  final AgregarGastoController agregarGastoController = Get.put(
    AgregarGastoController(),
  );

  CategoriaMenuItem? _categoriaSeleccionada;
  DateTime _fechaSeleccionada = DateTime.now();

  @override
  void initState() {
    super.initState();
    categoriasController.obtenerCategoriasParaMenu(widget.proyectoId);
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
                  'Nuevo Gasto',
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

                // Botón de guardar
                ElevatedButton(
                  onPressed: _guardarGasto,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Guardar Gasto'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _guardarGasto() async {
    if (!_formKey.currentState!.validate()) return;

    final gasto = GastoModel(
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

    final exito = await agregarGastoController.agregarGasto(gasto);

    if (exito) {
      Get.snackbar(
        'Éxito',
        agregarGastoController.mensaje.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      Navigator.pop(context);
      widget.onGastoAgregado();
    } else {
      Get.snackbar(
        'Error',
        agregarGastoController.mensaje.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}