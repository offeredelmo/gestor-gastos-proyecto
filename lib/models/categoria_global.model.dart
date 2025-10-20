class CategoriaGlobalModel {
  final int? id;
  final String nombre;
  final bool eliminado;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CategoriaGlobalModel({
    this.id,
    required this.nombre,
    this.eliminado = false,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'eliminado': eliminado ? 1 : 0,
    };
  }

  factory CategoriaGlobalModel.fromMap(Map<String, dynamic> map) {
    return CategoriaGlobalModel(
      id: map['id'],
      nombre: map['nombre'],
      eliminado: map['eliminado'] == 1,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
    );
  }
}