import 'package:finalgroupf/models/ai_risk_model.dart';
import 'package:finalgroupf/models/job_search_model.dart';
import 'package:flutter_test/flutter_test.dart';

JobSearch _job(String title, {String location = 'Seattle, WA'}) {
  return JobSearch(
    jobTitle: title,
    company: 'Acme',
    location: location,
    salary: '\$100K',
  );
}

AiRiskRecord _record({
  String title = 'Software Engineer',
  String country = 'USA',
  String experience = 'Mid',
  int year = 2026,
  required double score,
}) {
  return AiRiskRecord(
    jobTitle: title,
    country: country,
    experienceLevel: experience,
    year: year,
    aiRiskScore: score,
  );
}

void main() {
  group('mapTitle', () {
    test('plain software titles map to Software Engineer', () {
      expect(AiRiskModel.mapTitle('Software Engineer II'), 'Software Engineer');
      expect(AiRiskModel.mapTitle('Full Stack Developer'), 'Software Engineer');
    });

    test('specific roles map to their dataset title', () {
      expect(AiRiskModel.mapTitle('Senior DevOps Engineer'), 'DevOps Engineer');
      expect(AiRiskModel.mapTitle('Site Reliability Engineer'),
          'DevOps Engineer');
      expect(AiRiskModel.mapTitle('Cloud Software Engineer'), 'Cloud Engineer');
      expect(AiRiskModel.mapTitle('Security Software Engineer'),
          'Cybersecurity Analyst');
      expect(AiRiskModel.mapTitle('Machine Learning Engineer'), 'ML Engineer');
      expect(AiRiskModel.mapTitle('AI Software Engineer'), 'ML Engineer');
    });

    test('Data Scientist is checked before the generic "data" rule', () {
      expect(AiRiskModel.mapTitle('Senior Data Scientist'), 'Data Scientist');
      expect(AiRiskModel.mapTitle('Data Engineer'), 'Data Analyst');
    });

    test('"ai" and "ml" only match whole words', () {
      // "Maintenance" contains "ai", "HTML" contains "ml".
      expect(AiRiskModel.mapTitle('Maintenance Engineer'), 'Software Engineer');
      expect(AiRiskModel.mapTitle('HTML Developer'), 'Software Engineer');
    });
  });

  group('inferExperience', () {
    test('senior keywords', () {
      expect(AiRiskModel.inferExperience('Sr. Software Engineer'), 'Senior');
      expect(AiRiskModel.inferExperience('Staff Engineer'), 'Senior');
      expect(AiRiskModel.inferExperience('Software Engineer III'), 'Senior');
    });

    test('entry keywords', () {
      expect(AiRiskModel.inferExperience('Junior Developer'), 'Entry');
      expect(AiRiskModel.inferExperience('Software Engineer I'), 'Entry');
      expect(AiRiskModel.inferExperience('Associate Software Engineer'),
          'Entry');
    });

    test('everything else is Mid', () {
      expect(AiRiskModel.inferExperience('Software Engineer'), 'Mid');
      expect(AiRiskModel.inferExperience('Software Engineer II'), 'Mid');
    });
  });

  group('mapCountry', () {
    test('US locations map to USA', () {
      expect(AiRiskModel.mapCountry('Seattle, WA'), 'USA');
      expect(AiRiskModel.mapCountry('Remote'), 'USA');
      expect(AiRiskModel.mapCountry('United States'), 'USA');
    });

    test('other dataset countries are recognised', () {
      expect(AiRiskModel.mapCountry('Toronto, Canada'), 'Canada');
      expect(AiRiskModel.mapCountry('London, UK'), 'UK');
    });
  });

  group('categoryFor', () {
    test('uses the dataset cut-offs', () {
      expect(AiRiskModel.categoryFor(0.29), 'Low Risk');
      expect(AiRiskModel.categoryFor(0.30), 'Medium Risk');
      expect(AiRiskModel.categoryFor(0.59), 'Medium Risk');
      expect(AiRiskModel.categoryFor(0.60), 'High Risk');
    });
  });

  group('scoreJob', () {
    test('averages exact matches when there are enough', () {
      final records = [
        for (final s in [0.2, 0.4, 0.6, 0.4, 0.4]) _record(score: s),
        // Different title, so it must be ignored.
        _record(title: 'Data Analyst', score: 0.99),
      ];

      final result = AiRiskModel.scoreJob(
        _job('Software Engineer'),
        records,
        year: 2026,
      );

      expect(result.sampleSize, 5);
      expect(result.score, closeTo(0.4, 1e-9));
      expect(result.category, 'Medium Risk');
      expect(result.matchedTitle, 'Software Engineer');
      expect(result.matchedExperience, 'Mid');
      expect(result.matchedCountry, 'USA');
      expect(result.year, 2026);
    });

    test('widens to year +/-2 when too few exact matches', () {
      final records = [
        _record(year: 2026, score: 0.5),
        _record(year: 2026, score: 0.5),
        _record(year: 2025, score: 0.2),
        _record(year: 2027, score: 0.2),
        _record(year: 2028, score: 0.2),
        _record(year: 2030, score: 0.9), // outside +/-2, ignored
      ];

      final result =
          AiRiskModel.scoreJob(_job('Software Engineer'), records, year: 2026);

      expect(result.sampleSize, 5);
      expect(result.score, closeTo(0.32, 1e-9));
    });

    test('drops country, then experience, when still too few', () {
      final records = [
        _record(country: 'UK', experience: 'Mid', score: 0.3),
        _record(country: 'India', experience: 'Mid', score: 0.3),
        _record(country: 'Canada', experience: 'Senior', score: 0.3),
        _record(country: 'Germany', experience: 'Entry', score: 0.3),
        _record(country: 'UK', experience: 'Senior', score: 0.3),
      ];

      final result =
          AiRiskModel.scoreJob(_job('Software Engineer'), records, year: 2026);

      expect(result.sampleSize, 5);
      expect(result.score, closeTo(0.3, 1e-9));
    });

    test('falls back to title only when nothing else gives enough rows', () {
      final records = [
        _record(year: 2015, score: 0.1),
        _record(year: 2035, score: 0.3),
      ];

      final result =
          AiRiskModel.scoreJob(_job('Software Engineer'), records, year: 2026);

      expect(result.sampleSize, 2);
      expect(result.score, closeTo(0.2, 1e-9));
      expect(result.category, 'Low Risk');
    });

    test('clamps years outside the dataset range', () {
      final records = [_record(year: 2035, score: 0.5)];

      expect(
        AiRiskModel.scoreJob(_job('Software Engineer'), records, year: 2050)
            .year,
        2035,
      );
      expect(
        AiRiskModel.scoreJob(_job('Software Engineer'), records, year: 2000)
            .year,
        2015,
      );
    });

    test('returns 0 / Low Risk when no records match the title', () {
      final result = AiRiskModel.scoreJob(_job('Software Engineer'), []);

      expect(result.sampleSize, 0);
      expect(result.score, 0.0);
      expect(result.category, 'Low Risk');
    });
  });

  group('real dataset', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('loads the CSV and scores a real job', () async {
      final records = await AiRiskModel.loadRecords();
      expect(records.length, 12343);
      expect(records.first.jobTitle, 'Data Scientist'); // trimmed, no padding

      final result = await AiRiskModel.getRiskFor(
        _job('Senior Software Engineer'),
        year: 2026,
      );
      expect(result.matchedTitle, 'Software Engineer');
      expect(result.sampleSize, greaterThanOrEqualTo(AiRiskModel.minSamples));
      expect(result.score, inInclusiveRange(0.0, 1.0));
    });
  });
}
