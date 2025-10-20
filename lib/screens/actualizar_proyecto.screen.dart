import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/proyectos.controller.dart';
import '../enums/estados_de_carga.enum.dart';
import '../models/proyecto.model.dart';
import '../widgets/respuestas_estados.widget.dart';

class EditarProyectoScreen extends StatefulWidget {
  final int proyectoId;

  const EditarProyectoScreen({
    super.key,
    required this.proyectoId,
  });

  @override
  State<EditarProyectoScreen> createState() => _EditarProyectoScreenState();
}

class _EditarProyectoScreenState extends State<EditarProyectoScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final ObtenerProyectoPorIdController obtenerController =
      Get.put(ObtenerProyectoPorIdController());
  final ActualizarProyectoController actualizarController =
      Get.put(ActualizarProyectoController());

  late TextEditingController _tituloController;
  late TextEditingController _descripcionController;
  final FocusNode _tituloFocusNode = FocusNode();
  final FocusNode _descripcionFocusNode = FocusNode();

  int _selectedColorIndex = 0;
  DateTime _selectedDate = DateTime.now();
  bool _datosInicializados = false;

  final List<Color> _projectColors = const [
    Color(0xFFF87171), // red-400
    Color(0xFFFB923C), // orange-400
    Color(0xFFFBBF24), // amber-400
    Color(0xFF34D399), // emerald-400
    Color(0xFF60A5FA), // blue-400
    Color(0xFF818CF8), // indigo-400
    Color(0xFFC084FC), // purple-400
  ];

  @override
  void initState() {
    super.initState();
    
    // Inicializar controladores vacíos
    _tituloController = TextEditingController();
    _descripcionController = TextEditingController();
    
    // Cargar datos del proyecto
    WidgetsBinding.instance.addPostFrameCallback((_) {
      obtenerController.obtenerProyectoPorId(widget.proyectoId);
    });
  }

  // Inicializar los datos del formulario con el proyecto cargado
  void _inicializarDatos(ProyectoModel proyecto) {
    if (!_datosInicializados) {
      _tituloController.text = proyecto.titulo;
      _descripcionController.text = proyecto.descripcion ?? '';
      _selectedDate = proyecto.fechaInicio;
      _selectedColorIndex = _getColorIndexFromHex(proyecto.color);
      _datosInicializados = true;
      
      // Programar el setState para después del build actual
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  // Convertir el color hex del proyecto a índice
  int _getColorIndexFromHex(String colorHex) {
    try {
      // Remover el prefijo '0x' si existe y convertir a Color
      final hexValue = colorHex.replaceAll('0x', '').replaceAll('#', '');
      final colorValue = int.parse(hexValue, radix: 16);
      final color = Color(colorValue);

      // Buscar el índice del color más cercano
      for (int i = 0; i < _projectColors.length; i++) {
        if (_projectColors[i].value == color.value) {
          return i;
        }
      }
    } catch (e) {
      print('Error al convertir color: $e');
    }
    return 0; // Por defecto, primer color
  }

  String _colorToHex(Color color) {
    return color.toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0');
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2015, 8),
      lastDate: DateTime.now(),
      locale: const Locale('es', 'ES'),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _guardarCambios() async {
    if (_formKey.currentState!.validate()) {
      final proyectoActual = obtenerController.proyecto.value;
      
      if (proyectoActual == null) {
        Get.snackbar(
          'Error',
          'No se pudo cargar el proyecto',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final proyectoActualizado = ProyectoModel(
        id: proyectoActual.id,
        titulo: _tituloController.text,
        descripcion: _descripcionController.text.isNotEmpty
            ? _descripcionController.text
            : null,
        color: _colorToHex(_projectColors[_selectedColorIndex]),
        fechaInicio: _selectedDate,
        fechaFin: proyectoActual.fechaFin,
      );

      final exito = await actualizarController.actualizarProyecto(
        proyectoActualizado,
      );

      if (exito) {
        Get.snackbar(
          'Éxito',
          actualizarController.mensaje.value,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Recargar proyectos y volver
        Get.find<CargarProyectosController>().cargarProyectos();
        Navigator.pop(context);
      } else {
        Get.snackbar(
          'Error',
          actualizarController.mensaje.value,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Editar Proyecto',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Obx(() {
        // Estado de carga del proyecto
        final estadoCarga = obtenerController.estado.value;
        
        if (estadoCarga == EstadosDeCarga.cargando) {
          return EstadosWidget.cargando(
            mensaje: 'Cargando proyecto...',
          );
        }

        if (estadoCarga == EstadosDeCarga.error) {
          return EstadosWidget.error(
            titulo: 'Error al cargar proyecto',
            mensaje: obtenerController.mensaje.value,
          );
        }

        if (estadoCarga == EstadosDeCarga.vacio) {
          return EstadosWidget.vacio(
            titulo: 'Proyecto no encontrado',
            mensaje: 'No se pudo encontrar el proyecto solicitado',
          );
        }

        // Proyecto cargado exitosamente
        final proyecto = obtenerController.proyecto.value;
        
        if (proyecto == null) {
          return EstadosWidget.error(
            titulo: 'Error',
            mensaje: 'No se pudo cargar el proyecto',
          );
        }

        // Inicializar datos del formulario
        _inicializarDatos(proyecto);

        // Estado de actualización
        final estadoActualizacion = actualizarController.estado.value;
        
        if (estadoActualizacion == EstadosDeCarga.cargando) {
          return EstadosWidget.cargando(
            mensaje: 'Guardando cambios...',
          );
        }

        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Información del proyecto
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.blue.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Editando proyecto',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.blue.shade900,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Los cambios se guardarán al presionar el botón',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.blue.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Campo: Título
                  const Text(
                    'Título',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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
                    decoration: InputDecoration(
                      hintText: 'Ej. Viaje a la montaña',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, ingresa un título';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Campo: Descripción
                  const Text(
                    'Descripción (Opcional)',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Pequeña descripción del proyecto',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Selector de Color
                  const Text(
                    'Color del Proyecto',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: _projectColors[index],
                              shape: BoxShape.circle,
                              border: _selectedColorIndex == index
                                  ? Border.all(color: accentColor, width: 3)
                                  : null,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: _selectedColorIndex == index
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 24,
                                  )
                                : null,
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Selector de Fecha
                  const Text(
                    'Fecha de Inicio',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('d MMM, yyyy', 'es_ES')
                                .format(_selectedDate),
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

                  // Información adicional (solo lectura)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Información del proyecto',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _InfoRow(
                          label: 'Creado',
                          value: proyecto.createdAt != null
                              ? DateFormat('d MMM yyyy, HH:mm', 'es_ES')
                                  .format(DateTime.parse(proyecto.createdAt!.toString()))
                              : 'No disponible',
                        ),
                        const SizedBox(height: 8),
                        _InfoRow(
                          label: 'Última actualización',
                          value: proyecto.updatedAt != null
                              ? DateFormat('d MMM yyyy, HH:mm', 'es_ES')
                                  .format(DateTime.parse(proyecto.updatedAt!.toString()))
                              : 'No disponible',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Botón de Guardar Cambios
                  ElevatedButton.icon(
                    onPressed: _guardarCambios,
                    icon: const Icon(Icons.save_outlined, size: 20),
                    label: const Text('Guardar Cambios'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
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
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

// Widget auxiliar para mostrar información de solo lectura
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }
}