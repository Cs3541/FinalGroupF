import '../models/ai_risk_model.dart';
import '../models/job_search_model.dart';
import '../models/job_skill_model.dart';

class JobSearchPresenter {
  List<JobSearch> jobs = [];
  List<JobSearch> searchResults = [];

  List<SkillCount> skillCounts = [];
  final Set<String> selectedSkills = {};

  bool isLoading = false;
  String? errorMessage;
  String _query = '';

  void Function()? onJobsUpdated;

  Future<void> loadJobs() async {
    isLoading = true;
    errorMessage = null;
    onJobsUpdated?.call();
    
    jobs = await JobSearch.fetchJobs();
    skillCounts = JobSkill.countSkills(jobs);
    _applyFilters();

    isLoading = false;
    onJobsUpdated?.call();
  }

  void searchJobs(String query) {
    _query = query;
    _applyFilters();
    onJobsUpdated?.call();
  }

  void clearSearch() => searchJobs('');

  void toggleSkill(String skill) {
    if (!selectedSkills.remove(skill)) selectedSkills.add(skill);
    _applyFilters();
    onJobsUpdated?.call();
  }

  void clearSkills() {
    selectedSkills.clear();
    _applyFilters();
    onJobsUpdated?.call();
  }

  void _applyFilters() {
    searchResults = jobs
        .where((job) => job.matches(_query) && _matchesSkills(job))
        .toList();
  }

  bool _matchesSkills(JobSearch job) =>
      selectedSkills.isEmpty ||
      JobSkill.of(job).skills.any(selectedSkills.contains);


    Future<AiRiskResult> getAiRisk(JobSearch job, {int? year}) {
    return AiRiskModel.getRiskFor(job, year: year);
  }
}