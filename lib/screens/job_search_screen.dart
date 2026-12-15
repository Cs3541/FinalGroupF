import 'package:flutter/material.dart';
import '../presenters/job_search_presenter.dart';
import '../models/ai_risk_model.dart';
import '../models/job_search_model.dart';
import '../models/job_skill_model.dart';
import '../widgets/skill_filter_widget.dart';


class JobSearchScreen extends StatefulWidget {
  const JobSearchScreen({super.key});

  @override
  State<JobSearchScreen> createState() => _JobSearchScreenState();
}

class _JobSearchScreenState extends State<JobSearchScreen> {
  final JobSearchPresenter _presenter = JobSearchPresenter();

  final TextEditingController searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    _presenter.onJobsUpdated = () {
      if (mounted) {
        setState(() {});
      }
    };

    _presenter.loadJobs();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

void _showSkillFilter() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SkillFilterWidget(presenter: _presenter),
    );
  }

  // Opens the AI risk popup for one job card.
  void _showAiRisk(JobSearch job) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      //Added control to fix an overflow error.
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AiRiskSheet(job: job, presenter: _presenter),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search for a job title...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    _presenter.clearSearch();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                _presenter.searchJobs(value);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.filter_list),
                label: Text(
                  _presenter.selectedSkills.isEmpty
                      ? 'Filter by skill'
                      : 'Filter by skill (${_presenter.selectedSkills.length})',
                ),
                onPressed: _presenter.isLoading ? null : _showSkillFilter,
              ),
            ),
          ),
          if (_presenter.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_presenter.errorMessage != null)
            Expanded(child: Center(child: Text(_presenter.errorMessage!)))
          else if (_presenter.searchResults.isEmpty)
            const Expanded(child: Center(child: Text('No jobs found.')))
          else
            Expanded(
              child: ListView.builder(
                itemCount: _presenter.searchResults.length,
                itemBuilder: (context, index) {
                  final job = _presenter.searchResults[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: ListTile(
                      title: Text(
                        job.jobTitle,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Company: ${job.company}'),
                            Text('Location: ${job.location}'),
                            Text('Salary: ${job.salary}'),
                            Text(JobSkill.of(job).label),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                icon: const Icon(Icons.smart_toy_outlined),
                                label: const Text('AI Risk'),
                                onPressed: () => _showAiRisk(job),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// Popup that shows the AI risk score for one job, with a year selector.
class _AiRiskSheet extends StatefulWidget {
  final JobSearch job;
  final JobSearchPresenter presenter;

  const _AiRiskSheet({required this.job, required this.presenter});

  @override
  State<_AiRiskSheet> createState() => _AiRiskSheetState();
}

class _AiRiskSheetState extends State<_AiRiskSheet> {
  int _year = DateTime.now().year.clamp(
    AiRiskModel.minYear,
    AiRiskModel.maxYear,
  );

  // Stored in a field so rebuilds don't start a new calculation.
  late Future<AiRiskResult> _future = _load();

  Future<AiRiskResult> _load() {
    return widget.presenter.getAiRisk(widget.job, year: _year);
  }

  Color _colorFor(String category) {
    switch (category) {
      case 'Low Risk':
        return Colors.green;
      case 'Medium Risk':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Adds a scoll to fix an overflow on the default popup.
    return SingleChildScrollView(
      child: Padding(
        //Extra padding for the bottom to account for system nav bar
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          48 + MediaQuery.of(context).viewPadding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(widget.job.jobTitle, style: textTheme.titleLarge),
            Text('${widget.job.company} · ${widget.job.location}'),
            const SizedBox(height: 12),

            // Year selector
            Row(
              children: [
                const Text('Year: '),
                DropdownButton<int>(
                  value: _year,
                  items: [
                    for (var y = AiRiskModel.minYear;
                        y <= AiRiskModel.maxYear;
                        y++)
                      DropdownMenuItem(value: y, child: Text('$y')),
                  ],
                  onChanged: (y) {
                    if (y == null) return;
                    setState(() {
                      _year = y;
                      _future = _load();
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Result
            FutureBuilder<AiRiskResult>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Could not calculate AI risk: ${snapshot.error}');
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final r = snapshot.data!;
                final color = _colorFor(r.category);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${r.percent}% · ${r.category}',
                      style: textTheme.headlineSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: r.score,
                      color: color,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 16),
                    Text('Compared as: ${r.matchedTitle}'),
                    Text('Experience (from title): ${r.matchedExperience}'),
                    Text('Country: ${r.matchedCountry}'),
                    const SizedBox(height: 8),
                    Text(
                      'Average of ${r.sampleSize} records from the '
                      'Future of Jobs AI dataset.',
                      style: textTheme.bodySmall,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
