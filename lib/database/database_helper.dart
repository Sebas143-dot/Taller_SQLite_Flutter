import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/vehiculo.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'taller_vehiculos.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE vehiculos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        placa TEXT NOT NULL,
        marca TEXT NOT NULL,
        modelo TEXT,
        anio INTEGER,
        color TEXT,
        propietario TEXT,
        kilometraje INTEGER,
        tipo_servicio TEXT,
        estado TEXT DEFAULT 'en_taller',
        fecha_ingreso TEXT,
        observaciones TEXT
      )
    ''');
  }

  // CREATE
  Future<int> insertarVehiculo(Vehiculo vehiculo) async {
    final db = await database;
    return await db.insert(
      'vehiculos',
      vehiculo.toMap()..remove('id'), // el id lo genera SQLite
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ (todos)
  Future<List<Vehiculo>> obtenerVehiculos() async {
    final db = await database;
    final resultado = await db.query('vehiculos', orderBy: 'id DESC');
    return resultado.map((fila) => Vehiculo.fromMap(fila)).toList();
  }

  // READ (uno por id)
  Future<Vehiculo?> obtenerVehiculoPorId(int id) async {
    final db = await database;
    final resultado = await db.query(
      'vehiculos',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (resultado.isEmpty) return null;
    return Vehiculo.fromMap(resultado.first);
  }

  // UPDATE
  Future<int> actualizarVehiculo(Vehiculo vehiculo) async {
    final db = await database;
    return await db.update(
      'vehiculos',
      vehiculo.toMap(),
      where: 'id = ?',
      whereArgs: [vehiculo.id],
    );
  }

  // DELETE
  Future<int> eliminarVehiculo(int id) async {
    final db = await database;
    return await db.delete(
      'vehiculos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
