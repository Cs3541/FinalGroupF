import 'package:sqflite/sqflite.dart';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';


Database? _jobDatabase;

Future<Database> get database async {
  if (_jobDatabase != null) return _jobDatabase!;

  final databasePath = '${await getDatabasesPath()}/jobs.db';
  _jobDatabase = await openDatabase(
    databasePath,
    version:1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE jobs (
          id INTEGER PRIMARY KEY,
          jobTitle TEXT,
          company TEXT,
          location TEXT,
          salary TEXT
        )
      ''');
    },
    onUpgrade: (db, oldVersion, newVersion) async {
  await db.delete('jobs');
},
  );
  return _jobDatabase!;
}

class JobSearch {
  final String jobTitle;
  final String company; 
  final String location;
  final String salary;

  JobSearch({
    required this.jobTitle,
    required this.company,
    required this.location,
    required this.salary,
  });

  factory JobSearch.fromMap(Map<String, dynamic> row) {
    return JobSearch(
      jobTitle: row['jobTitle']?.toString() ?? '',
      company: row['company']?.toString() ?? '',
      location: row['location']?.toString() ?? '',
      salary: row['salary']?.toString() ?? '',
    );
  }

  String get nameLower => jobTitle.toLowerCase();

static Future<void> _loadJobs() async {
  final db = await database;

  final result = await db.rawQuery('SELECT COUNT(*) FROM jobs');
  final count = Sqflite.firstIntValue(result) ?? 0;

  if (count > 0) return;

  final softwareCsv = await rootBundle.loadString(
    'assets/data/Software Engineer Salaries.csv',
  );

  final softwareRows = csv.decode(softwareCsv);

  final softwareHeaders = softwareRows.first
      .map((value) => value.toString().trim().toLowerCase())
      .toList();

  final jobTitleIndex = softwareHeaders.indexOf('job title');
  final companyIndex = softwareHeaders.indexOf('company');
  final locationIndex = softwareHeaders.indexOf('location');
  final salaryIndex = softwareHeaders.indexOf('salary');

  await db.transaction((transaction) async {
    for (final row in softwareRows.skip(1)) {
      if (row.length <= salaryIndex) continue;
      await transaction.insert('jobs', {
        'jobTitle': row[jobTitleIndex].toString().trim(),
        'company': row[companyIndex].toString().trim(),
        'location': row[locationIndex].toString().trim(),
        'salary': row[salaryIndex].toString().trim(),
      });
    }
  });
}

  static Future<List<JobSearch>> fetchJobs() async {
    await _loadJobs();
    final db = await database;
    final rows = await db.query('jobs');
    final jobs = rows.map((row) => JobSearch.fromMap(row)).toList();
    jobs.sort((a, b) => a.nameLower.compareTo(b.nameLower));
    return jobs;

}

static List<String> _words(String text) {
  return text
      .toLowerCase()
      .split(RegExp(r'[^a-z0-9]+'))
      .where((word) => word.isNotEmpty)
      .toList();
}

bool matches(String query) {
  final typedWords = _words(query);
  if (typedWords.isEmpty) return true;

  final jobTitleWords = _words(jobTitle);
  return typedWords.every((typed) =>
      jobTitleWords.any((word) => word.startsWith(typed)));
}
}