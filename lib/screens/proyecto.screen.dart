import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:number_to_words_english/number_to_words_english.dart';
import '../controllers/gasto.controller.dart';
import '../controllers/proyectos.controller.dart';
import '../controllers/categorias_locales.controller.dart';
import '../enums/estados_de_carga.enum.dart';
import '../widgets/card_gasto_widget.dart';
import '../widgets/formulario_agregar_gasto.widget.dart';
import '../widgets/respuestas_estados.widget.dart';
import '../models/gasto.model.dart';
import 'actualizar_proyecto.screen.dart';
import 'categorias_locales.screen.dart';

class ProyectoDetalleScreen extends StatefulWidget {
  final int proyectoId;
  final String nombreProyecto;
  final String colorProyecto;

  const ProyectoDetalleScreen({
    super.key,
    required this.proyectoId,
    required this.nombreProyecto,
    required this.colorProyecto,
  });

  @override
  State<ProyectoDetalleScreen> createState() => _ProyectoDetalleScreenState();
}

class _ProyectoDetalleScreenState extends State<ProyectoDetalleScreen> {
  final CargarGastosPorProyectoController cargarGastosController = Get.put(
    CargarGastosPorProyectoController(),
  );
  final ObtenerGastoTotalProyectoController gastoTotalController = Get.put(
    ObtenerGastoTotalProyectoController(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatos();
    });
  }

  void _cargarDatos() {
    cargarGastosController.cargarGastos(widget.proyectoId);
    gastoTotalController.obtenerGastoTotal(widget.proyectoId);
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF3B82F6);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.nombreProyecto,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Get.to(() => EditarProyectoScreen(proyectoId: widget.proyectoId));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Card de Resumen del Gasto Total
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GASTO TOTAL DEL PROYECTO',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final estado = gastoTotalController.estado.value;
                  if (estado == EstadosDeCarga.cargando) {
                    return const Text(
                      'Calculando...',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    );
                  }
                  final total = gastoTotalController.gastoTotal.value;

                  return Column(
                    children: [
                      Text(
                        '$total',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        total.toSpanish(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),

          // Botones de Acción
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Agregar Gasto'),
                    onPressed: () => _mostrarModalAgregarGasto(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.label_outline, size: 20),
                    label: const Text('Categorías'),
                    onPressed: () {
                      Get.to(
                        () => CategoriasLocalesScreen(
                          proyectoId: widget.proyectoId,
                          nombreProyecto: widget.nombreProyecto,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accentColor,
                      side: const BorderSide(color: accentColor, width: 2),
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Encabezado de la Lista
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'HISTORIAL DE GASTOS',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Lista de Gastos
          Expanded(
            child: Obx(() {
              final estado = cargarGastosController.estado.value;

              if (estado == EstadosDeCarga.cargando) {
                return EstadosWidget.cargando(mensaje: 'Cargando gastos...');
              }

              if (estado == EstadosDeCarga.error) {
                return EstadosWidget.error(
                  titulo: 'Error al cargar gastos',
                  mensaje: cargarGastosController.mensaje.value,
                );
              }

              if (estado == EstadosDeCarga.vacio) {
                return EstadosWidget.vacio(
                  titulo: 'Sin gastos registrados',
                  mensaje:
                      'Agrega tu primer gasto para comenzar a hacer seguimiento.',
                  icono: Icons.receipt_long_outlined,
                );
              }

              if (estado == EstadosDeCarga.exito) {
                final gastos = cargarGastosController.gastos;

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: gastos.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    thickness: 1,
                    color: Colors.grey.shade200,
                  ),
                  itemBuilder: (context, index) {
                    final gasto = gastos[index];
                    return CardGastoWidget(
                      gasto: gasto,
                      proyectoId: widget.proyectoId,
                      onGastoActualizado: () => _cargarDatos(),
                    );
                  },
                );
              }

              return EstadosWidget.estadoNoReconocido();
            }),
          ),
        ],
      ),
    );
  }

  // Modal para agregar un nuevo gasto
  void _mostrarModalAgregarGasto(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FormularioAgregarGastoWidget(
        proyectoId: widget.proyectoId,
        onGastoAgregado: () => _cargarDatos(),
      ),
    );
  }
}
