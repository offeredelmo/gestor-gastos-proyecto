import 'package:administrador_gastos/models/proyecto.model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../controllers/proyectos.controller.dart';
import '../screens/proyecto.screen.dart';

class CardPreviewProyectoWidget extends StatelessWidget {
  final ProyectoModel project;

  const CardPreviewProyectoWidget({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey),
      ),
      child: InkWell(
        onTap: () {
          Get.to(
            () => ProyectoDetalleScreen(
              proyectoId: project.id!,
              nombreProyecto: project.titulo,
              colorProyecto: project.color,
            ),
          );
        },
        onLongPress: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return DeleteConfirmationDialog(
                nombreDelProyect0: project.titulo,
                idProyecto: project.id,
              );
            },
          );
        },
        splashColor: Colors.red,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 50,
                decoration: BoxDecoration(
                  color: (project.color.isNotEmpty)
                      ? Color(int.parse('0xff${project.color}'))
                      : Colors.blue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      project.gastoTotal.toStringAsFixed(2),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      project.fechaInicio.toString(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class DeleteConfirmationDialog extends StatelessWidget {
  final nombreDelProyect0;
  final idProyecto;
  const DeleteConfirmationDialog({
    super.key,
    required this.nombreDelProyect0,
    required this.idProyecto,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirmar Eliminación'),
      content: Text(
        '¿Estás seguro de que quieres eliminar el proyecto ${nombreDelProyect0}?',
        style: TextStyle(fontSize: 16),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancelar'),
          onPressed: () {
            Navigator.of(context).pop(); // Cierra el diálogo
          },
        ),
        TextButton(
          child: const Text(
            'Eliminar',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          onPressed: () {
            Get.put(EliminarProyectoController()).eliminarProyecto(idProyecto);
            Navigator.of(context).pop(); // Cierra el diálogo
          },
        ),
      ],
    );
  }
}
