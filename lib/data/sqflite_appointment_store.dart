import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../contract/services.dart';
import '../models/appointment.dart';
import '../variant.dart';

const String _table='appointments';

class SqfliteAppointmentStore implements AppointmentStore {
  SqfliteAppointmentStore({DatabaseFactory? factory, String? path})
      : _factory = factory,
        _path = path;
  final DatabaseFactory? _factory;
  final String? _path; 
  Future<Database>? _db;

  
  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    final dbFactory = _factory ?? databaseFactory;
    final dbPath =
        _path ?? p.join(await dbFactory.getDatabasesPath(), 'medibook.db');
    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_table (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              doctorId INTEGER NOT NULL,
              doctorName TEXT NOT NULL,
              patientName TEXT NOT NULL,
              phone TEXT NOT NULL,
              date TEXT NOT NULL,
              time TEXT NOT NULL,
              userEmail TEXT NOT NULL
            )
          ''');
        },
      ),
    );
  }
  @override
  Future<int> insert(Appointment appointment) async {
    final db = await _database;
    final values = appointment.toMap()..remove('id'); 
    return db.insert(_table, values);
  }
  @override
  Future<List<Appointment>> getAll() async {
    final db = await _database;
    final order = sortNewestFirst ? 'DESC' : 'ASC';
    final rows = await db.query(_table, orderBy: 'date $order, time $order');
    return rows.map(Appointment.fromMap).toList();
  }
  @override
   Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
    }

  @override
  Future<void> close() async {
    final opening = _db;
    _db = null;
    if (opening != null) await (await opening).close();
  }
}