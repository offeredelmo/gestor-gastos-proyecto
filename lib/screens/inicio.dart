import 'package:administrador_gastos/models/proyecto.model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';

import '../controllers/proyectos.controller.dart';
import '../enums/estados_de_carga.enum.dart';
import '../widgets/card_preview_proyecto.widget.dart';
import '../widgets/formulario_crear_proyecto_widget.dart';
import '../widgets/respuestas_estados.widget.dart';

// --- Modelo de Datos para un Proyecto ---
class Project {
  final String title;
  final String amount;
  final String status;
  final Color color;

  Project({
    required this.title,
    required this.amount,
    required this.status,
    required this.color,
  });
}

// --- Pantalla Principal (Dashboard) ---
class DashboardScreen extends StatefulWidget {
  DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final CargarProyectosController cargarProyectosController =
      Get.find<CargarProyectosController>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      cargarProyectosController.cargarProyectos();
    });
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF3B82F6);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Proyectos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Botón Primario: Dispara el Modal ---
            ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Crear Proyecto'),
              // --- AQUÍ SE LLAMA AL MODAL ---
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  // Permite que el modal crezca según el contenido (ej. teclado)
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (BuildContext context) {
                    // Retornamos el widget del formulario separado.
                    return const FormularioCrearProyectoWidget();
                  },
                );
              },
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
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.label_outline, size: 20),
              label: const Text('Categorías Globales'),
              onPressed: () {
                Get.toNamed('/categorias-globales');
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: accentColor,
                side: const BorderSide(color: accentColor, width: 2),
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
            const SizedBox(height: 12),
            const Text(
              'TUS PROYECTOS',
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
             const Text(
              '* Manten precionado para eliminar un proyecto',
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              final estado = cargarProyectosController.estado.value;
              if (estado == EstadosDeCarga.cargando) {
                return EstadosWidget.cargando(mensaje: 'Cargando proyectos...');
              }
              if (estado == EstadosDeCarga.error) {
                return EstadosWidget.error(
                  titulo: 'Error al cargar proyectos',
                  mensaje: cargarProyectosController.mensaje.value,
                );
              }
              if (estado == EstadosDeCarga.exito) {
                final projects = cargarProyectosController.proyectos;
                if (projects.isEmpty) {
                  return EstadosWidget.vacio(
                    titulo: 'Aun no tienes proyectos',
                    mensaje:'Crea tu primer proyecto para empezar a gestionar tus gastos.',
                  );
                }
                return Expanded(
                  child: ListView.builder(
                    itemCount: projects.length,
                    itemBuilder: (context, index) {
                      final project = projects[index];
                      return CardPreviewProyectoWidget(project: project);
                    },
                  ),
                );
              }
              return EstadosWidget.estadoNoReconocido();
            }),
          ],
        ),
      ),
    );
  }
}
