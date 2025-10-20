import 'package:administrador_gastos/controllers/proyectos.controller.dart';
import 'package:administrador_gastos/widgets/respuestas_estados.widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';

import '../enums/estados_de_carga.enum.dart';
import '../models/proyecto.model.dart';

class FormularioCrearProyectoWidget extends StatefulWidget {
  const FormularioCrearProyectoWidget({super.key});

  @override
  State<FormularioCrearProyectoWidget> createState() =>
      _FormularioCrearProyectoWidgetState();
}

class _FormularioCrearProyectoWidgetState
    extends State<FormularioCrearProyectoWidget> {
  final _formKey = GlobalKey<FormState>();

  final AgregarProyectoController agregarProyectoController = Get.put(
    AgregarProyectoController(),
  );

  String colorToHex(Color color) {
    return color.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0');
  }

  void guardarNuevoProyecto() {
    if (_formKey.currentState!.validate()) {
      print('Guardando nuevo proyecto...');
      agregarProyectoController.agregarProyecto(
        ProyectoModel(
          titulo: _tituloController.text,
          color: colorToHex(_projectColors[_selectedColorIndex]),
          fechaInicio: _selectedDate,
          descripcion: _descripcionController.text.isNotEmpty
              ? _descripcionController.text
              : null,
        ),
      );
    }
  }

  int _selectedColorIndex = 0;
  DateTime _selectedDate = DateTime.now();

  final List<Color> _projectColors = const [
    Color(0xFFF87171), // red-400
    Color(0xFFFB923C), // orange-400
    Color(0xFFFBBF24), // amber-400
    Color(0xFF34D399), // emerald-400
    Color(0xFF60A5FA), // blue-400
    Color(0xFF818CF8), // indigo-400
    Color(0xFFC084FC), // purple-400
  ];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2015, 8),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();
  final FocusNode _tituloFocusNode = FocusNode();
  final FocusNode _descripcionFocusNode = FocusNode();

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _tituloFocusNode.dispose();
    _descripcionFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF3B82F6);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Obx(() {
            print('Estado actual: ${agregarProyectoController.estado.value}');
            final estado = agregarProyectoController.estado.value;
            if (estado == EstadosDeCarga.cargando) {
              return EstadosWidget.cargando();
            }
            if (estado == EstadosDeCarga.error) {
              return EstadosWidget.error(
                titulo: 'Error al crear proyecto',
                mensaje: agregarProyectoController.mensaje.value,
              );
            }
            if (estado == EstadosDeCarga.exito) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  Navigator.pop(context);
                  // Resetea el estado después de cerrar el modal
                  agregarProyectoController.estado.value =
                      EstadosDeCarga.iniciando;
                }
              });
              return Center(
                child: Text(
                  'Proyecto creado exitosamente',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              );
            }
            if (estado == EstadosDeCarga.iniciando) {
              return Form(
                key: _formKey,
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 24,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Center(
                      child: Text(
                        'Nuevo Proyecto',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Campo de Título ---
                    const Text(
                      'Título',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _tituloController,
                      focusNode: _tituloFocusNode,
                      onTapOutside: (event) {
                        _tituloFocusNode.unfocus();
                      },
                      decoration: const InputDecoration(
                        hintText: 'Ej. Viaje a la montaña',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor, ingresa un título';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // --- Campo de Descripción ---
                    const Text(
                      'Descripción (Opcional)',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descripcionController,
                      focusNode: _descripcionFocusNode,
                      onTapOutside: (event) {
                        _descripcionFocusNode.unfocus();
                      },
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Pequeña descripción del proyecto',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // --- Selector de Color ---
                    const Text(
                      'Color del Proyecto',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(_projectColors.length, (index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedColorIndex = index;
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 12),
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: _projectColors[index],
                                shape: BoxShape.circle,
                                border: _selectedColorIndex == index
                                    ? Border.all(color: accentColor, width: 3)
                                    : null,
                              ),
                              child: _selectedColorIndex == index
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 20,
                                    )
                                  : null,
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Selector de Fecha ---
                    const Text(
                      'Fecha de Inicio',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => _selectDate(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat.yMMMd('es_ES').format(_selectedDate),
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Icon(
                              Icons.calendar_today_outlined,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Botón de Guardar ---
                    ElevatedButton(
                      onPressed: () {
                        guardarNuevoProyecto();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Guardar Proyecto',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return EstadosWidget.estadoNoReconocido();
          }),
        );
      },
    );
  }
}
