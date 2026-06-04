import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user.dart';
import '../models/sensor.dart';
import '../models/reading.dart';
import '../models/alert.dart';
import '../utils/constants.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);
    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        fullName TEXT NOT NULL,
        role TEXT DEFAULT 'user',
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sensors(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        model TEXT NOT NULL,
        connectionType TEXT DEFAULT 'wifi',
        macAddress TEXT,
        ipAddress TEXT,
        latitude REAL,
        longitude REAL,
        location TEXT,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE readings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sensorId INTEGER NOT NULL,
        temperature REAL NOT NULL,
        ambientHumidity REAL NOT NULL,
        soilHumidity REAL NOT NULL,
        atmosphericPressure REAL NOT NULL,
        riskLevel INTEGER NOT NULL,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (sensorId) REFERENCES sensors(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE alerts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sensorId INTEGER NOT NULL,
        sensorName TEXT,
        riskLevel INTEGER NOT NULL,
        temperature REAL NOT NULL,
        humidity REAL NOT NULL,
        message TEXT NOT NULL,
        acknowledged INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (sensorId) REFERENCES sensors(id) ON DELETE CASCADE
      )
    ''');

    await _insertDefaultData(db);
  }

  Future<void> _insertDefaultData(Database db) async {
    final adminPassword = _hashPassword('admin123');
    final userPassword = _hashPassword('user123');

    await db.insert('users', User(
      username: 'admin',
      email: 'admin@frostalert.com',
      password: adminPassword,
      fullName: 'Administrador',
      role: 'admin',
    ).toMap());

    await db.insert('users', User(
      username: 'agricultor',
      email: 'agricultor@frostalert.com',
      password: userPassword,
      fullName: 'Agricultor Demo',
      role: 'user',
    ).toMap());

    final sensors = [
      Sensor(
        code: 'SNR-001',
        name: 'Sensor Principal',
        type: 'Temperatura/Humedad',
        model: 'DHT22 + DS18B20',
        connectionType: 'wifi',
        ipAddress: '192.168.1.101',
        latitude: -13.5170,
        longitude: -71.9786,
        location: 'Cusco - Perú',
      ),
      Sensor(
        code: 'SNR-002',
        name: 'Sensor Parcela Norte',
        type: 'Multisensor',
        model: 'DHT22 + BMP280 + Capacitivo',
        connectionType: 'wifi',
        ipAddress: '192.168.1.102',
        latitude: -13.5200,
        longitude: -71.9800,
        location: 'Cusco - Perú',
      ),
      Sensor(
        code: 'SNR-003',
        name: 'Sensor Parcela Sur',
        type: 'Temperatura',
        model: 'DS18B20',
        connectionType: 'bluetooth',
        macAddress: '00:11:22:33:44:55',
        latitude: -13.5150,
        longitude: -71.9750,
        location: 'Cusco - Perú',
      ),
    ];

    for (final s in sensors) {
      await db.insert('sensors', s.toMap());
    }

    final now = DateTime.now();
    final sampleReadings = [
      Reading(
          sensorId: 1,
          temperature: 1.8,
          ambientHumidity: 75.0,
          soilHumidity: 45.0,
          atmosphericPressure: 1013.2,
          riskLevel: 3,
          timestamp: now.subtract(const Duration(hours: 2))),
      Reading(
          sensorId: 1,
          temperature: 2.5,
          ambientHumidity: 72.0,
          soilHumidity: 46.0,
          atmosphericPressure: 1013.0,
          riskLevel: 2,
          timestamp: now.subtract(const Duration(hours: 1))),
      Reading(
          sensorId: 1,
          temperature: 3.2,
          ambientHumidity: 68.0,
          soilHumidity: 44.0,
          atmosphericPressure: 1012.8,
          riskLevel: 2,
          timestamp: now.subtract(const Duration(minutes: 30))),
      Reading(
          sensorId: 2,
          temperature: 4.1,
          ambientHumidity: 65.0,
          soilHumidity: 50.0,
          atmosphericPressure: 1014.0,
          riskLevel: 2,
          timestamp: now.subtract(const Duration(hours: 3))),
      Reading(
          sensorId: 2,
          temperature: 5.2,
          ambientHumidity: 60.0,
          soilHumidity: 48.0,
          atmosphericPressure: 1014.2,
          riskLevel: 1,
          timestamp: now.subtract(const Duration(hours: 1))),
      Reading(
          sensorId: 3,
          temperature: 6.5,
          ambientHumidity: 55.0,
          soilHumidity: 40.0,
          atmosphericPressure: 1015.0,
          riskLevel: 1,
          timestamp: now.subtract(const Duration(minutes: 15))),
    ];

    for (final r in sampleReadings) {
      await db.insert('readings', r.toMap());
    }

    final sampleAlerts = [
      FrostAlert(
        sensorId: 1,
        sensorName: 'Sensor Principal',
        riskLevel: 3,
        temperature: 1.8,
        humidity: 75.0,
        message: '¡ALERTA! Riesgo ALTO de helada detectado',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      FrostAlert(
        sensorId: 1,
        sensorName: 'Sensor Principal',
        riskLevel: 2,
        temperature: 3.2,
        humidity: 68.0,
        message: 'Precaución: Riesgo MODERADO de helada',
        createdAt: now.subtract(const Duration(minutes: 30)),
      ),
    ];

    for (final a in sampleAlerts) {
      await db.insert('alerts', a.toMap());
    }
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  // ========== USERS ==========
  Future<int> insertUser(User user) async {
    final db = await database;
    final hashedUser = user.copyWith(password: _hashPassword(user.password));
    return await db.insert('users', hashedUser.toMap());
  }

  Future<User?> getUser(String username, String password) async {
    final db = await database;
    final hashedPassword = _hashPassword(password);
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, hashedPassword],
    );
    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<bool> userExists(String username) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    return result.isNotEmpty;
  }

  // ========== SENSORS ==========
  Future<int> insertSensor(Sensor sensor) async {
    final db = await database;
    return await db.insert('sensors', sensor.toMap());
  }

  Future<int> updateSensor(Sensor sensor) async {
    final db = await database;
    return await db.update(
      'sensors',
      sensor.toMap(),
      where: 'id = ?',
      whereArgs: [sensor.id],
    );
  }

  Future<int> deleteSensor(int id) async {
    final db = await database;
    return await db.delete('sensors', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Sensor>> getAllSensors() async {
    final db = await database;
    final result = await db.query('sensors', orderBy: 'createdAt DESC');
    return result.map((m) => Sensor.fromMap(m)).toList();
  }

  Future<Sensor?> getSensorById(int id) async {
    final db = await database;
    final result =
        await db.query('sensors', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      return Sensor.fromMap(result.first);
    }
    return null;
  }

  // ========== READINGS ==========
  Future<int> insertReading(Reading reading) async {
    final db = await database;
    return await db.insert('readings', reading.toMap());
  }

  Future<List<Reading>> getAllReadings({int? sensorId, int? limit}) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;
    if (sensorId != null) {
      where = 'sensorId = ?';
      whereArgs = [sensorId];
    }
    final result = await db.query(
      'readings',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return result.map((m) => Reading.fromMap(m)).toList();
  }

  Future<Reading?> getLatestReading(int sensorId) async {
    final db = await database;
    final result = await db.query(
      'readings',
      where: 'sensorId = ?',
      whereArgs: [sensorId],
      orderBy: 'timestamp DESC',
      limit: 1,
    );
    if (result.isNotEmpty) {
      return Reading.fromMap(result.first);
    }
    return null;
  }

  Future<int> deleteReadingsBefore(DateTime date) async {
    final db = await database;
    return await db.delete(
      'readings',
      where: 'timestamp < ?',
      whereArgs: [date.toIso8601String()],
    );
  }

  // ========== ALERTS ==========
  Future<int> insertAlert(FrostAlert alert) async {
    final db = await database;
    return await db.insert('alerts', alert.toMap());
  }

  Future<List<FrostAlert>> getAllAlerts({int? limit}) async {
    final db = await database;
    final result = await db.query(
      'alerts',
      orderBy: 'createdAt DESC',
      limit: limit,
    );
    return result.map((m) => FrostAlert.fromMap(m)).toList();
  }

  Future<int> acknowledgeAlert(int id) async {
    final db = await database;
    return await db.update(
      'alerts',
      {'acknowledged': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAlert(int id) async {
    final db = await database;
    return await db.delete('alerts', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getUnacknowledgedAlertsCount() async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM alerts WHERE acknowledged = 0');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
