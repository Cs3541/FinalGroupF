import '../models/ai_risk_model.dart';
import '../models/job_search_model.dart';

class JobSearchPresenter {
  List<JobSearch> jobs = [];
  List<JobSearch> searchResults = [];

  bool isLoading = false;
  String? errorMessage;

  void Function()? onJobsUpdated;

  Future<void> loadJobs() async {
    isLoading = true;
    errorMessage = null;
    onJobsUpdated?.call();
    
    jobs = await JobSearch.fetchJobs();
searchResults = List.from(jobs);

    isLoading = false;
    onJobsUpdated?.call();
  }

  void searchJobs(String query) {
    searchResults = jobs
        .where((job) => job.matches(query))
        .toList();

    onJobsUpdated?.call();
  }

  void clearSearch() {
    searchResults = List.from(jobs);

    onJobsUpdated?.call();
  }
    Future<AiRiskResult> getAiRisk(JobSearch job, {int? year}) {
    return AiRiskModel.getRiskFor(job, year: year);
  }
}