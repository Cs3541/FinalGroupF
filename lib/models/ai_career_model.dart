import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AiCareer {
  final String jobTitle;
  final String experienceLevel;
  final String educationLevel;
  final String country;
  final String year;
  final double salary;

  const AiCareer({
    required this.jobTitle,
    required this.experienceLevel,
    required this.educationLevel,
    required this.country,
    required this.year,
    required this.salary,
  });

  static Future<List<AiCareer>> fetchCareers() async {
    final data = await rootBundle.loadString(
      'assets/data/Future of Jobs AI Dataset.csv',
    );

    return compute(_parseCareers, data);
  }

  static List<AiCareer> _parseCareers(String data) {
    final parser = Csv(
      autoDetect: false,
      decoderTransform: (value, index, header) {
        return value.toString().trim();
      },
    );

    final rows = parser.decodeWithHeaders(data);

    return rows.map((row) {
      return AiCareer(
        jobTitle: row['job_title'].toString(),
        experienceLevel: row['experience_level'].toString(),
        educationLevel: row['education_level'].toString(),
        country: row['country'].toString(),
        year: row['year'].toString(),
        salary: double.parse(row['salary'].toString()),
      );
    }).toList();
  }

  bool matches(String query) {
    return jobTitle.toLowerCase().contains(
      query.trim().toLowerCase(),
    );
  }
}