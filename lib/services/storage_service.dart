import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../core/constants/app_constants.dart';
import '../models/medicine.dart';
import '../models/medicine_intake.dart';
import '../models/app_image.dart';

class StorageService {
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final pathString = join(dbPath, AppConstants.databaseName);

    return await openDatabase(
      pathString,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async {
        // Enable foreign key constraints for cascade delete
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute('ALTER TABLE ${AppConstants.tableMedicines} ADD COLUMN imagePath TEXT');
      } catch (e) {
        // If the column already exists (e.g. from manual test runs), ignore the exception
      }
    }
    if (oldVersion < 3) {
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS medicine_images (
            id TEXT PRIMARY KEY,
            bytes BLOB NOT NULL
          )
        ''');
      } catch (e) {
        // If table already exists, ignore
      }
    }
    if (oldVersion < 4) {
      try {
        await db.execute(
          "ALTER TABLE ${AppConstants.tableMedicines} ADD COLUMN userId TEXT NOT NULL DEFAULT ''",
        );
      } catch (e) {
        // Column may already exist
      }
      try {
        await db.execute(
          "ALTER TABLE ${AppConstants.tableHistory} ADD COLUMN userId TEXT NOT NULL DEFAULT ''",
        );
      } catch (e) {
        // Column may already exist
      }
      try {
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_medicines_user ON ${AppConstants.tableMedicines} (userId)',
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_history_user ON ${AppConstants.tableHistory} (userId)',
        );
      } catch (e) {
        // Ignore index creation failure
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create Medicines table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableMedicines} (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL DEFAULT '',
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        type TEXT NOT NULL,
        frequency TEXT NOT NULL,
        reminderTimes TEXT NOT NULL, -- Stored as comma-separated strings "08:00,14:00"
        startDate TEXT NOT NULL,     -- Stored as ISO8601 string
        endDate TEXT NOT NULL,       -- Stored as ISO8601 string
        notes TEXT,
        instructions TEXT,
        quantity INTEGER,
        isActive INTEGER NOT NULL DEFAULT 1, -- 0 for inactive, 1 for active
        imagePath TEXT,                      -- Relative path to the app documents directory
        createdAt TEXT NOT NULL
      )
    ''');

    // Create Medicine Intake History table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableHistory} (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL DEFAULT '',
        medicineId TEXT NOT NULL,
        medicineName TEXT NOT NULL,
        dosage TEXT NOT NULL,
        scheduledTime TEXT NOT NULL, -- Stored as HH:mm
        actualTime TEXT,             -- Stored as ISO8601 string when taken/skipped
        status TEXT NOT NULL,        -- 'taken', 'skipped', 'missed', 'pending'
        date TEXT NOT NULL,          -- Stored as yyyy-MM-dd
        FOREIGN KEY (medicineId) REFERENCES ${AppConstants.tableMedicines} (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_medicines_user ON ${AppConstants.tableMedicines} (userId)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_history_user ON ${AppConstants.tableHistory} (userId)',
    );

    // Create Medicine Images table (for web support or database storage)
    await db.execute('''
      CREATE TABLE medicine_images (
        id TEXT PRIMARY KEY,
        bytes BLOB NOT NULL
      )
    ''');
  }

  // --- MEDICINE CRUD METHODS ---

  Future<void> insertMedicine(Medicine medicine) async {
    final db = await database;
    await db.insert(
      AppConstants.tableMedicines,
      medicine.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateMedicine(Medicine medicine) async {
    final db = await database;
    await db.update(
      AppConstants.tableMedicines,
      medicine.toMap(),
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
  }

  Future<void> deleteMedicine(String id) async {
    final db = await database;
    await db.delete(
      AppConstants.tableMedicines,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Medicine>> getMedicines({String? userId}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = userId == null
        ? await db.query(
            AppConstants.tableMedicines,
            orderBy: 'createdAt DESC',
          )
        : await db.query(
            AppConstants.tableMedicines,
            where: 'userId = ?',
            whereArgs: [userId],
            orderBy: 'createdAt DESC',
          );
    return List.generate(maps.length, (i) => Medicine.fromMap(maps[i]));
  }

  /// One-time migration helper: assigns legacy unowned rows (userId = '')
  /// to the currently signed-in account.
  Future<void> claimUnownedDataForUser(String userId) async {
    if (userId.isEmpty) return;
    final db = await database;
    await db.update(
      AppConstants.tableMedicines,
      {'userId': userId},
      where: 'userId = ?',
      whereArgs: [''],
    );
    await db.update(
      AppConstants.tableHistory,
      {'userId': userId},
      where: 'userId = ?',
      whereArgs: [''],
    );
  }

  // --- INTAKE HISTORY CRUD METHODS ---

  Future<void> insertIntake(MedicineIntake intake) async {
    final db = await database;
    await db.insert(
      AppConstants.tableHistory,
      intake.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateIntake(MedicineIntake intake) async {
    final db = await database;
    await db.update(
      AppConstants.tableHistory,
      intake.toMap(),
      where: 'id = ?',
      whereArgs: [intake.id],
    );
  }

  Future<List<MedicineIntake>> getIntakes(String date, {String? userId}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = userId == null
        ? await db.query(
            AppConstants.tableHistory,
            where: 'date = ?',
            whereArgs: [date],
            orderBy: 'scheduledTime ASC',
          )
        : await db.query(
            AppConstants.tableHistory,
            where: 'date = ? AND userId = ?',
            whereArgs: [date, userId],
            orderBy: 'scheduledTime ASC',
          );
    return List.generate(maps.length, (i) => MedicineIntake.fromMap(maps[i]));
  }

  Future<List<MedicineIntake>> getAllIntakes({String? userId}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = userId == null
        ? await db.query(
            AppConstants.tableHistory,
            orderBy: 'date DESC, scheduledTime ASC',
          )
        : await db.query(
            AppConstants.tableHistory,
            where: 'userId = ?',
            whereArgs: [userId],
            orderBy: 'date DESC, scheduledTime ASC',
          );
    return List.generate(maps.length, (i) => MedicineIntake.fromMap(maps[i]));
  }

  Future<void> clearHistory({String? userId}) async {
    final db = await database;
    if (userId == null) {
      await db.delete(AppConstants.tableHistory);
    } else {
      await db.delete(
        AppConstants.tableHistory,
        where: 'userId = ?',
        whereArgs: [userId],
      );
    }
  }

  Future<void> deleteIntakesForDate(String date) async {
    final db = await database;
    await db.delete(
      AppConstants.tableHistory,
      where: 'date = ?',
      whereArgs: [date],
    );
  }

  // --- DANGER ZONE METHODS ---

  Future<void> clearAllData({String? userId}) async {
    final db = await database;
    if (userId == null) {
      await db.delete(AppConstants.tableMedicines);
      await db.delete(AppConstants.tableHistory);
      try {
        await db.delete('medicine_images');
      } catch (e) {
        // Ignore if table does not exist yet
      }
    } else {
      await db.delete(
        AppConstants.tableHistory,
        where: 'userId = ?',
        whereArgs: [userId],
      );
      await db.delete(
        AppConstants.tableMedicines,
        where: 'userId = ?',
        whereArgs: [userId],
      );
    }
  }

  // --- CROSS-PLATFORM IMAGE HANDLING ---

  Future<AppImage?> loadImage(String relativePath) async {
    if (kIsWeb) {
      try {
        final db = await database;
        final List<Map<String, dynamic>> maps = await db.query(
          'medicine_images',
          where: 'id = ?',
          whereArgs: [relativePath],
        );
        if (maps.isNotEmpty) {
          final bytes = maps.first['bytes'] as Uint8List;
          return AppImage.memory(bytes);
        }
      } catch (e) {
        debugPrint('Error loading image from DB (Web): $e');
      }
      return null;
    } else {
      try {
        final directory = await getApplicationDocumentsDirectory();
        final path = join(directory.path, relativePath);
        final file = File(path);
        if (await file.exists()) {
          return AppImage.file(path);
        }
      } catch (e) {
        debugPrint('Error loading image from disk: $e');
      }
      return null;
    }
  }

  Future<String?> saveImage(String medicineId, XFile xFile) async {
    final sourceName = xFile.name.isNotEmpty ? xFile.name : xFile.path;
    final rawExt = sourceName.contains('.') ? sourceName.split('.').last.toLowerCase() : 'jpg';
    final extension = RegExp(r'^[a-z0-9]{1,5}$').hasMatch(rawExt) ? rawExt : 'jpg';
    final relativeName = 'med_photo_${medicineId}_${DateTime.now().millisecondsSinceEpoch}.$extension';

    if (kIsWeb) {
      try {
        final bytes = await xFile.readAsBytes();
        final db = await database;
        await db.insert(
          'medicine_images',
          {
            'id': relativeName,
            'bytes': bytes,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        return relativeName;
      } catch (e) {
        debugPrint('Error saving image to DB (Web): $e');
        return null;
      }
    } else {
      try {
        final bytes = await xFile.readAsBytes();
        final directory = await getApplicationDocumentsDirectory();
        final destinationPath = join(directory.path, relativeName);
        final file = File(destinationPath);
        await file.writeAsBytes(bytes);
        return relativeName;
      } catch (e) {
        debugPrint('Error saving image to disk: $e');
        return null;
      }
    }
  }

  Future<void> deleteImage(String? relativePath) async {
    if (relativePath == null || relativePath.isEmpty) return;

    if (kIsWeb) {
      try {
        final db = await database;
        await db.delete(
          'medicine_images',
          where: 'id = ?',
          whereArgs: [relativePath],
        );
      } catch (e) {
        debugPrint('Error deleting image from DB (Web): $e');
      }
    } else {
      try {
        final directory = await getApplicationDocumentsDirectory();
        final path = join(directory.path, relativePath);
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        debugPrint('Error deleting image file from disk: $e');
      }
    }
  }
}
