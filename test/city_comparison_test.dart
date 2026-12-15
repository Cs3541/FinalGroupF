import 'package:finalgroupf/models/city_comparison_model.dart';
import 'package:finalgroupf/models/job_search_model.dart';
import 'package:flutter_test/flutter_test.dart';

JobSearch _job(String title, String location, String salary) => JobSearch(
      jobTitle: title,
      company: 'Co',
      location: location,
      salary: salary,
    );

void main() {
  test('parses salary formats from the dataset', () {
    expect(CityComparisonModel.annualSalary('\$68K - \$94K (Glassdoor est.)'),
        81000);
    expect(CityComparisonModel.annualSalary('\$80K (Employer est.)'), 80000);
    expect(CityComparisonModel.annualSalary('\$50.00 Per Hour (Employer est.)'),
        104000);
    expect(CityComparisonModel.annualSalary('\$6K - \$7K (Employer est.)'),
        isNull); // implausible
    expect(CityComparisonModel.annualSalary(''), isNull);
  });

  test('groups by city, skips non-cities, ranks by average pay', () {
    final jobs = [
      _job('Backend Engineer', 'Boston, MA', '\$100K - \$120K'),
      _job('Software Engineer', 'Boston, MA', '\$80K - \$100K'),
      _job('Software Engineer', 'Austin, TX', '\$150K'),
      _job('Software Engineer', 'Remote', '\$300K'),
    ];

    final cities = CityComparisonModel.compare(jobs);
    expect(cities.map((c) => c.city), ['Austin, TX', 'Boston, MA']);
    expect(cities[1].averageSalary, 100000);
    expect(cities[1].jobCount, 2);

    final backend = CityComparisonModel.compare(jobs, query: 'backend');
    expect(backend.single.city, 'Boston, MA');

    final atLeastTwo = CityComparisonModel.compare(jobs, minJobs: 2);
    expect(atLeastTwo.single.city, 'Boston, MA');
  });
}
