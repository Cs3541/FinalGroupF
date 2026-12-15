import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

//Uses SQLite to store career goals on a user's local device.

//One career goal with a target date and done/not-done state.
class CareerGoal {
  CareerGoal({
    this.id,
    required this.title,
    required this.targetDate,
    this.isCompleted = false,
  });

  int? id;
  String title;
  DateTime targetDate;
  bool isCompleted;

  //SQLite has no bool or DateTime types, so completed is stored as 0/1
  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'target_date': targetDate.toIso8601String(),
        'is_completed': isCompleted ? 1 : 0,
      };

  factory CareerGoal.fromMap(Map<String, Object?> map) => CareerGoal(
        id: map['id'] as int,
        title: map['title'] as String,
        targetDate: DateTime.parse(map['target_date'] as String),
        isCompleted: map['is_completed'] == 1,
      );
}

//Saves career goals on the device in career_goals.db, so they survive
//app restarts. Not using Firestore.
class CareerGoalDatabase {
  static Database? _database;

  static Future<Database> get _db async {
    return _database ??= await openDatabase(
      join(await getDatabasesPath(), 'career_goals.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE goals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            target_date TEXT NOT NULL,
            is_completed INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  static Future<List<CareerGoal>> fetchGoals() async {
    final db = await _db;
    final rows = await db.query('goals');
    return rows.map(CareerGoal.fromMap).toList();
  }

  //Inserts the goal and sets its [CareerGoal.id] to the new row's id.
  static Future<void> insertGoal(CareerGoal goal) async {
    final db = await _db;
    final map = goal.toMap()..remove('id');
    goal.id = await db.insert('goals', map);
  }

  static Future<void> updateGoal(CareerGoal goal) async {
    final db = await _db;
    await db.update(
      'goals',
      goal.toMap(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  static Future<void> deleteGoal(CareerGoal goal) async {
    final db = await _db;
    await db.delete('goals', where: 'id = ?', whereArgs: [goal.id]);
  }
}
