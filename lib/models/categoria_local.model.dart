class CategoriaLocalModel {
  final int? id;
  final int proyectoId;
  final String nombre;
  final bool eliminado;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CategoriaLocalModel({
    this.id,
    required this.proyectoId,
    required this.nombre,
    this.eliminado = false,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'proyecto_id': proyectoId,
      'nombre': nombre,
      'eliminado': eliminado ? 1 : 0,
    };
  }

  factory CategoriaLocalModel.fromMap(Map<String, dynamic> map) {
    return CategoriaLocalModel(
      id: map['id'],
      proyectoId: map['proyecto_id'],
      nombre: map['nombre'],
      eliminado: map['eliminado'] == 1,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
    );
  }
}