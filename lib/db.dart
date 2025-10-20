import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'gastos_proyectos.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: _onConfigure,
    );
  }

  // Habilitar foreign keys
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabla: Proyectos
    await db.execute('''
      CREATE TABLE proyectos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        descripcion TEXT,
        color TEXT NOT NULL,
        fecha_inicio TEXT NOT NULL,
        fecha_fin TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabla: Categorías Globales
    await db.execute('''
      CREATE TABLE categorias_globales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL UNIQUE,
        eliminado INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabla: Categorías Locales
    await db.execute('''
      CREATE TABLE categorias_locales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        proyecto_id INTEGER NOT NULL,
        nombre TEXT NOT NULL,
        eliminado INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (proyecto_id) REFERENCES proyectos(id) ON DELETE CASCADE,
        UNIQUE(proyecto_id, nombre)
      )
    ''');

    // Tabla: Gastos
    await db.execute('''
      CREATE TABLE gastos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        proyecto_id INTEGER NOT NULL,
        monto REAL NOT NULL,
        categoria_global_id INTEGER,
        categoria_local_id INTEGER,
        fecha TEXT NOT NULL,
        notas TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (proyecto_id) REFERENCES proyectos(id) ON DELETE CASCADE,
        FOREIGN KEY (categoria_global_id) REFERENCES categorias_globales(id) ON DELETE SET NULL,
        FOREIGN KEY (categoria_local_id) REFERENCES categorias_locales(id) ON DELETE SET NULL,
        CHECK (
          (categoria_global_id IS NOT NULL AND categoria_local_id IS NULL) OR
          (categoria_global_id IS NULL AND categoria_local_id IS NOT NULL)
        )
      )
    ''');

    // Índices
    await db.execute('CREATE INDEX idx_gastos_proyecto ON gastos(proyecto_id)');
    await db.execute('CREATE INDEX idx_gastos_fecha ON gastos(fecha)');
    await db.execute('CREATE INDEX idx_categorias_locales_proyecto ON categorias_locales(proyecto_id)');
    await db.execute('CREATE INDEX idx_categorias_globales_eliminado ON categorias_globales(eliminado)');
    await db.execute('CREATE INDEX idx_categorias_locales_eliminado ON categorias_locales(eliminado)');

    // Triggers para updated_at
    await db.execute('''
      CREATE TRIGGER trigger_proyectos_updated_at
      AFTER UPDATE ON proyectos
      FOR EACH ROW
      BEGIN
        UPDATE proyectos SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
      END
    ''');

    await db.execute('''
      CREATE TRIGGER trigger_categorias_globales_updated_at
      AFTER UPDATE ON categorias_globales
      FOR EACH ROW
      BEGIN
        UPDATE categorias_globales SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
      END
    ''');

    await db.execute('''
      CREATE TRIGGER trigger_categorias_locales_updated_at
      AFTER UPDATE ON categorias_locales
      FOR EACH ROW
      BEGIN
        UPDATE categorias_locales SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
      END
    ''');

    await db.execute('''
      CREATE TRIGGER trigger_gastos_updated_at
      AFTER UPDATE ON gastos
      FOR EACH ROW
      BEGIN
        UPDATE gastos SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
      END
    ''');

    // Datos iniciales - Categorías globales por defecto
    await db.insert('categorias_globales', {'nombre': 'Transporte'});
    await db.insert('categorias_globales', {'nombre': 'Comida'});
    await db.insert('categorias_globales', {'nombre': 'Alojamiento'});
    await db.insert('categorias_globales', {'nombre': 'Entretenimiento'});
    await db.insert('categorias_globales', {'nombre': 'Compras'});
    await db.insert('categorias_globales', {'nombre': 'Salud'});
    await db.insert('categorias_globales', {'nombre': 'Otros'});
  }

  // Método para cerrar la base de datos
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  // Método para eliminar la base de datos (útil para desarrollo)
  Future<void> deleteDatabase() async {
    String path = join(await getDatabasesPath(), 'gastos_proyectos.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}