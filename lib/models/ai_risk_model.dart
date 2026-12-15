import 'package:csv/csv.dart';
import 'package:flutter/services.dart';
import 'job_search_model.dart';

//Define the class that represents a single row of the AI risk dataset.
class AiRiskRecord {
  final String jobTitle;
  final String country;
  final String experienceLevel;
  final int year;
  final double aiRiskScore;

  const AiRiskRecord({
    required this.jobTitle,
    required this.country,
    required this.experienceLevel,
    required this.year,
    required this.aiRiskScore,
  });
}

//Define a class for the result of scoring a job.
class AiRiskResult {
  final double score; //0.0 - 1.0
  final String category; //Low Risk / Medium Risk / High Risk
  final String matchedTitle;
  final String matchedCountry;
  final String matchedExperience;
  final int year;
  final int sampleSize; //How many dataset rows were averaged to calculate the score.

  const AiRiskResult({
    required this.score,
    required this.category,
    required this.matchedTitle,
    required this.matchedCountry,
    required this.matchedExperience,
    required this.year,
    required this.sampleSize,
  });

  int get percent => (score * 100).round();
}

class AiRiskModel {
  static const String assetPath = 'assets/data/Future of Jobs AI Dataset.csv';
  static const int minYear = 2015;
  static const int maxYear = 2035;

  //Minimum number of dataset rows required to calculate a score.
  static const int minSamples = 5;

  //Loads in the CSV once and saves it in memory for the future.
  static List<AiRiskRecord>? _cache;

  static Future<List<AiRiskRecord>> loadRecords() async {
    if (_cache != null) return _cache!;

    final aiCsv = await rootBundle.loadString(assetPath);
    final rows = csv.decode(aiCsv);

    // Values in this file are padded with spaces, so trim everything.
    final headers = rows.first
        .map((value) => value.toString().trim().toLowerCase())
        .toList();

    final titleIndex = headers.indexOf('job_title');
    final countryIndex = headers.indexOf('country');
    final experienceIndex = headers.indexOf('experience_level');
    final yearIndex = headers.indexOf('year');
    final scoreIndex = headers.indexOf('ai_risk_score');

    final records = <AiRiskRecord>[];
    for (final row in rows.skip(1)) {
      if (row.length <= scoreIndex) continue;

      final year = int.tryParse(row[yearIndex].toString().trim());
      final score = double.tryParse(row[scoreIndex].toString().trim());
      if (year == null || score == null) continue;

      records.add(AiRiskRecord(
        jobTitle: row[titleIndex].toString().trim(),
        country: row[countryIndex].toString().trim(),
        experienceLevel: row[experienceIndex].toString().trim(),
        year: year,
        aiRiskScore: score,
      ));
    }

    _cache = records;
    return records;
  }


  //Translate the Salary CSV into a format that works with the AI dataset.
  //Splits text into lowercase whole words.
  static Set<String> _words(String text) {
    return text
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((word) => word.isNotEmpty)
        .toSet();
  }
  //Function for mapping titles - using keywords/search tokens for a more accurate match.
  static String mapTitle(String title) {
    final text = title.toLowerCase();
    final words = _words(title);

    if (text.contains('machine learning') ||
        words.contains('ml') ||
        words.contains('ai')) {
      return 'ML Engineer';
    }
    if (text.contains('data scientist') || text.contains('data science')) {
      return 'Data Scientist';
    }
    if (words.contains('devops') ||
        words.contains('sre') ||
        text.contains('site reliability')) {
      return 'DevOps Engineer';
    }
    if (words.contains('cloud') ||
        words.contains('aws') ||
        words.contains('azure')) {
      return 'Cloud Engineer';
    }
    if (words.contains('security') ||
        words.contains('cybersecurity') ||
        words.contains('cyber')) {
      return 'Cybersecurity Analyst';
    }
    if (words.contains('data')) {
      return 'Data Analyst';
    }
    return 'Software Engineer';
  }

  //The salary CSV has no experience column, so infer it from the title.
  static String inferExperience(String title) {
    final words = _words(title);

    const seniorWords = {
      'senior', 'sr', 'staff', 'lead', 'principal', 'iii', 'iv', 'architect',
    };
    const entryWords = {
      'junior', 'jr', 'entry', 'associate', 'intern', 'i', 'graduate',
    };

    if (words.any(seniorWords.contains)) return 'Senior';
    if (words.any(entryWords.contains)) return 'Entry';
    return 'Mid';
  }

  //Every listing in the salary CSV is in the US ("Seattle, WA", "Remote"),
  //but other dataset countries are checked in case new data is added.
  static String mapCountry(String location) {
    final text = location.toLowerCase();
    if (text.contains('canada')) return 'Canada';
    if (text.contains('india')) return 'India';
    if (text.contains('germany')) return 'Germany';
    if (text.contains('australia')) return 'Australia';
    if (text.contains('united kingdom') || _words(location).contains('uk')) {
      return 'UK';
    }
    return 'USA';
  }

  //Same cut-offs the dataset uses in its ai_risk_category column.
  static String categoryFor(double score) {
    if (score < 0.30) return 'Low Risk';
    if (score < 0.60) return 'Medium Risk';
    return 'High Risk';
  }

  
  //Scoring the job
  static AiRiskResult scoreJob(
    JobSearch job,
    List<AiRiskRecord> records, {
    int? year,
  }) {
    final title = mapTitle(job.jobTitle);
    final country = mapCountry(job.location);
    final experience = inferExperience(job.jobTitle);
    final targetYear = (year ?? DateTime.now().year).clamp(minYear, maxYear);

    final sameTitle = records.where((r) => r.jobTitle == title).toList();

    //Filters to try in order, from strictest to loosest. The first one that
    //matches at least 5 (or fewer if decreased) rows wins.
    final filters = <bool Function(AiRiskRecord)>[
      (r) =>
          r.country == country &&
          r.experienceLevel == experience &&
          r.year == targetYear,
      (r) =>
          r.country == country &&
          r.experienceLevel == experience &&
          (r.year - targetYear).abs() <= 2,
      (r) =>
          r.experienceLevel == experience && (r.year - targetYear).abs() <= 2,
      (r) => (r.year - targetYear).abs() <= 2,
      (r) => true, // title only
    ];

    var matches = <AiRiskRecord>[];
    for (final filter in filters) {
      matches = sameTitle.where(filter).toList();
      if (matches.length >= minSamples) break;
    }

    final score = matches.isEmpty
        ? 0.0
        : matches.map((r) => r.aiRiskScore).reduce((a, b) => a + b) /
            matches.length;

    return AiRiskResult(
      score: score,
      category: categoryFor(score),
      matchedTitle: title,
      matchedCountry: country,
      matchedExperience: experience,
      year: targetYear,
      sampleSize: matches.length,
    );
  }

  //What the presenter calls - loads the dataset and scores the job.
  static Future<AiRiskResult> getRiskFor(JobSearch job, {int? year}) async {
    return scoreJob(job, await loadRecords(), year: year);
  }
}
