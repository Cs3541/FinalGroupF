import '../models/city_comparison_model.dart';
import '../models/job_search_model.dart';

class CityComparisonPresenter {
  List<JobSearch> _jobs = [];
  List<CityStats> cities = [];

  bool isLoading = false;
  String? errorMessage;

  String query = '';
  CitySort sort = CitySort.highestPay;
  int minJobs = 2;

  void Function()? onUpdated;

  /// Highest average pay among the current results, whatever the sort.
  CityStats? get highestPaying {
    CityStats? best;
    for (final c in cities) {
      if (best == null || c.averageSalary > best.averageSalary) best = c;
    }
    return best;
  }

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    onUpdated?.call();

    try {
      _jobs = await CityComparisonModel.loadCleanJobs();
    } catch (_) {
      errorMessage = "Couldn't load job data.";
    }

    isLoading = false;
    _recompute();
  }

  void setQuery(String value) {
    query = value;
    _recompute();
  }

  void setSort(CitySort value) {
    sort = value;
    _recompute();
  }

  void setMinJobs(int value) {
    minJobs = value;
    _recompute();
  }

  void _recompute() {
    cities = CityComparisonModel.compare(
      _jobs,
      query: query,
      minJobs: minJobs,
      sort: sort,
    );
    onUpdated?.call();
  }
}
