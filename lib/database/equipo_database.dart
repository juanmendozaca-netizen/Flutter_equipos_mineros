import 'package:crud_eq_mineros/models/equipo_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class EquipoDatabase {
  static final EquipoDatabase instance = EquipoDatabase._internal();
  static Database? _database;

  EquipoDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();  // carpeta interna del celular
    final path = join(dbPath, 'equipos_mineros.db');  // nombre del archivo .db, se guarad en la memoria intenra.
    return await openDatabase(path, version: 1, onCreate: _createDatabase);
  }

  Future<void> _createDatabase(Database db, _) async {
    await db.execute('''
      CREATE TABLE ${EquipoFields.tableName} (
        ${EquipoFields.id}           ${EquipoFields.idType},
        ${EquipoFields.codigo}       ${EquipoFields.textType},
        ${EquipoFields.nombre}       ${EquipoFields.textType},
        ${EquipoFields.tipo}         ${EquipoFields.textType},
        ${EquipoFields.marca}        ${EquipoFields.textType},
        ${EquipoFields.modelo}       ${EquipoFields.textType},
        ${EquipoFields.anio}         ${EquipoFields.intType},
        ${EquipoFields.estado}       ${EquipoFields.textType},
        ${EquipoFields.ubicacion}    ${EquipoFields.textType},
        ${EquipoFields.horometro}    ${EquipoFields.intType},
        ${EquipoFields.fechaIngreso} ${EquipoFields.textType}
      )
    ''');
  }

  // ─── GENERADOR DE CÓDIGO AUTOMÁTICO ───────────────────────────────────────
  Future<String> generarCodigo(TipoEquipo tipo) async {
    final db = await instance.database;

    // Prefijo según tipo
    final Map<TipoEquipo, String> prefijos = {
      TipoEquipo.excavadora: 'EX',
      TipoEquipo.camion: 'CA',
      TipoEquipo.perforadora: 'PE',
      TipoEquipo.cargador: 'CG',
      TipoEquipo.otro: 'OT',
    };

    final prefijo = prefijos[tipo]!;

    // Cuenta cuántos equipos de ese tipo ya existen
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM ${EquipoFields.tableName} '
      'WHERE ${EquipoFields.codigo} LIKE ?',
      ['$prefijo%'],
    );

    final total = Sqflite.firstIntValue(result) ?? 0;
    final numero = (total + 1).toString().padLeft(3, '0');

    return '$prefijo$numero';
  }
  // ──────────────────────────────────────────────────────────────────────────

  Future<EquipoModel> create(EquipoModel equipo) async {
    final db = await instance.database;
    final id = await db.insert(EquipoFields.tableName, equipo.toJson());
    return equipo.copy(id: id);
  }

  Future<EquipoModel> read(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      EquipoFields.tableName,
      columns: EquipoFields.values,
      where: '${EquipoFields.id} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return EquipoModel.fromJson(maps.first);
    throw Exception('Equipo con ID $id no encontrado');
  }

  Future<List<EquipoModel>> readAll() async {
    final db = await instance.database;
    final result = await db.query(
      EquipoFields.tableName,
      orderBy: '${EquipoFields.nombre} ASC',
    );
    return result.map((json) => EquipoModel.fromJson(json)).toList();
  }

  Future<List<EquipoModel>> readByEstado(EstadoEquipo estado) async {
    final db = await instance.database;
    final result = await db.query(
      EquipoFields.tableName,
      where: '${EquipoFields.estado} = ?',
      whereArgs: [estado.name],
      orderBy: '${EquipoFields.nombre} ASC',
    );
    return result.map((json) => EquipoModel.fromJson(json)).toList();
  }

  Future<List<EquipoModel>> search(String query) async {
    final db = await instance.database;
    final result = await db.query(
      EquipoFields.tableName,
      where: '${EquipoFields.nombre} LIKE ? OR ${EquipoFields.codigo} LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: '${EquipoFields.nombre} ASC',
    );
    return result.map((json) => EquipoModel.fromJson(json)).toList();
  }

  Future<int> update(EquipoModel equipo) async {
    final db = await instance.database;
    return db.update(
      EquipoFields.tableName,
      equipo.toJson(),
      where: '${EquipoFields.id} = ?',
      whereArgs: [equipo.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return db.delete(
      EquipoFields.tableName,
      where: '${EquipoFields.id} = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
