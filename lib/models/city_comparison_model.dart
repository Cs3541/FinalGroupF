import 'package:csv/csv.dart';
import 'package:flutter/services.dart';

import 'job_search_model.dart';

/// City Comparison (Ethan): groups Software Engineer jobs by city and
/// compares salaries so users can see which location pays the most.
/// Optional job-type filter uses the same matching as Job Search.

enum CitySort {
  highestPay('Highest avg pay'),
  mostJobs('Most jobs'),
  name('City A–Z');

  const CitySort(this.label);

  final String label;
}

class CityJob {
  const CityJob(this.job, this.annualSalary);

  final JobSearch job;

  /// Midpoint of the posted range, in yearly USD.
  final double annualSalary;
}

class CityStats {
  const CityStats._(
    this.city,
    this.jobs,
    this.averageSalary,
    this.minSalary,
    this.maxSalary,
  );

  factory CityStats.from(String city, List<CityJob> jobs) {
    final sorted = [...jobs]
      ..sort((a, b) => b.annualSalary.compareTo(a.annualSalary));
    final total = sorted.fold<double>(0, (sum, j) => sum + j.annualSalary);
    return CityStats._(
      city,
      List.unmodifiable(sorted),
      total / sorted.length,
      sorted.last.annualSalary,
      sorted.first.annualSalary,
    );
  }

  final String city;

  /// Highest-paying first.
  final List<CityJob> jobs;
  final double averageSalary;
  final double minSalary;
  final double maxSalary;

  int get jobCount => jobs.length;
}

class CityComparisonModel {
  static const cleanCsvPath =
      'assets/data/Software_Engineer_Salaries_clean.csv';

  /// Reads the cleaned dataset straight from assets (no shared database),
  /// so City Comparison always uses cleaned data without touching the
  /// Job Search code. Loaded once, then cached.
  static List<JobSearch>? _cache;

  static Future<List<JobSearch>> loadCleanJobs() async {
    final cached = _cache;
    if (cached != null) return cached;

    final rows = csv.decode(await rootBundle.loadString(cleanCsvPath));
    final headers = rows.first
        .map((value) => value.toString().trim().toLowerCase())
        .toList();
    final title = headers.indexOf('job title');
    final company = headers.indexOf('company');
    final location = headers.indexOf('location');
    final salary = headers.indexOf('salary');

    final jobs = [
      for (final row in rows.skip(1))
        if (row.length > salary)
          JobSearch(
            jobTitle: row[title].toString().trim(),
            company: row[company].toString().trim(),
            location: row[location].toString().trim(),
            salary: row[salary].toString().trim(),
          ),
    ];
    return _cache = jobs;
  }

  static const hoursPerYear = 2080;
  static const minPlausibleSalary = 20000;

  // Matches "$68K - $94K", "$80K", "$50.00 Per Hour", "$40.00 - $55.00 Per Hour".
  static final _salaryPattern = RegExp(
    r'\$([\d.]+)(K?)(?:\s*-\s*\$([\d.]+)(K?))?\s*(Per Hour)?',
  );

  /// Turns the dataset's salary text into a yearly number (range midpoint).
  /// Returns null for blank, unparseable, or implausible (< $20K) salaries.
  static double? annualSalary(String text) {
    // The CSV has non-breaking spaces before "(Glassdoor est.)".
    final match = _salaryPattern.firstMatch(text.replaceAll(' ', ' '));
    if (match == null) return null;

    final hourly = match.group(5) != null;
    double? amount(String? number, String? k) {
      final value = double.tryParse(number ?? '');
      if (value == null) return null;
      final dollars = k == 'K' ? value * 1000 : value;
      return hourly ? dollars * hoursPerYear : dollars;
    }

    final low = amount(match.group(1), match.group(2));
    if (low == null) return null;
    final high = amount(match.group(3), match.group(4)) ?? low;
    final average = (low + high) / 2;
    return average < minPlausibleSalary ? null : average;
  }

  /// Only real cities ("Boston, MA") are compared. "Remote",
  /// "United States" and state-only locations return null.
  static String? cityOf(String location) {
    final city = location.replaceAll(RegExp(r'\s+'), ' ').trim();
    return city.contains(',') ? city : null;
  }

  static List<CityStats> compare(
    List<JobSearch> jobs, {
    String query = '',
    int minJobs = 1,
    CitySort sort = CitySort.highestPay,
  }) {
    final byCity = <String, List<CityJob>>{};
    for (final job in jobs) {
      if (!job.matches(query)) continue;
      final city = cityOf(job.location);
      final salary = annualSalary(job.salary);
      if (city == null || salary == null) continue;
      byCity.putIfAbsent(city, () => []).add(CityJob(job, salary));
    }

    final cities = [
      for (final entry in byCity.entries)
        if (entry.value.length >= minJobs)
          CityStats.from(entry.key, entry.value),
    ];

    final int Function(CityStats, CityStats) order = switch (sort) {
      CitySort.highestPay => (a, b) =>
          b.averageSalary.compareTo(a.averageSalary),
      CitySort.mostJobs => (a, b) {
          final byCount = b.jobCount.compareTo(a.jobCount);
          return byCount != 0
              ? byCount
              : b.averageSalary.compareTo(a.averageSalary);
        },
      CitySort.name => (a, b) => a.city.compareTo(b.city),
    };
    cities.sort(order);
    return cities;
  }
}
