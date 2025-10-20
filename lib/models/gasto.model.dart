class GastoModel {
  final int? id;
  final int proyectoId;
  final double monto;
  final int? categoriaGlobalId;
  final int? categoriaLocalId;
  final DateTime fecha;
  final String? notas;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Campos adicionales para mostrar en UI
  String? categoriaNombre;
  String? categoriaTipo; // 'global' o 'local'

  GastoModel({
    this.id,
    required this.proyectoId,
    required this.monto,
    this.categoriaGlobalId,
    this.categoriaLocalId,
    required this.fecha,
    this.notas,
    this.createdAt,
    this.updatedAt,
    this.categoriaNombre,
    this.categoriaTipo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'proyecto_id': proyectoId,
      'monto': monto,
      'categoria_global_id': categoriaGlobalId,
      'categoria_local_id': categoriaLocalId,
      'fecha': fecha.toIso8601String(),
      'notas': notas,
    };
  }

  factory GastoModel.fromMap(Map<String, dynamic> map) {
    return GastoModel(
      id: map['id'],
      proyectoId: map['proyecto_id'],
      monto: map['monto'].toDouble(),
      categoriaGlobalId: map['categoria_global_id'],
      categoriaLocalId: map['categoria_local_id'],
      fecha: DateTime.parse(map['fecha']),
      notas: map['notas'],
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
      categoriaNombre: map['categoria_nombre'],
      categoriaTipo: map['categoria_tipo'],
    );
  }
  }