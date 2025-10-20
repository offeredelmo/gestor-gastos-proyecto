// models/proyecto.model.dart
class ProyectoModel {
  final int? id;
  final String titulo;
  final String? descripcion;
  final String color;
  final DateTime fechaInicio;
  final DateTime? fechaFin;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double gastoTotal; // Este campo no pertenece a la entidad base pero se usa para mostrar el gasto total en la preview

  ProyectoModel({
    this.id,
    required this.titulo,
    this.descripcion,
    required this.color,
    required this.fechaInicio,
    this.fechaFin,
    this.createdAt,
    this.updatedAt,
    this.gastoTotal = 0.0, // ← Valor por defecto
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'color': color,
      'fecha_inicio': fechaInicio.toIso8601String(),
      'fecha_fin': fechaFin?.toIso8601String(),
    };
  }

  factory ProyectoModel.fromMap(Map<String, dynamic> map) {
    return ProyectoModel(
      id: map['id'],
      titulo: map['titulo'],
      descripcion: map['descripcion'],
      color: map['color'],
      fechaInicio: DateTime.parse(map['fecha_inicio']),
      fechaFin: map['fecha_fin'] != null ? DateTime.parse(map['fecha_fin']) : null,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
      gastoTotal: map['gasto_total'] != null 
          ? (map['gasto_total'] as num).toDouble() 
          : 0.0, // ← Nuevo campo
    );
  }

  ProyectoModel copyWith({
    int? id,
    String? titulo,
    String? descripcion,
    String? color,
    DateTime? fechaInicio,
    DateTime? fechaFin,
    double? gastoTotal,
  }) {
    return ProyectoModel(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      color: color ?? this.color,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
      gastoTotal: gastoTotal ?? this.gastoTotal,
    );
  }
}