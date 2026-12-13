import 'package:flutter/material.dart';
import '../presenters/job_search_presenter.dart';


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

          if (_presenter.isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )

          else if (_presenter.errorMessage != null)
            Expanded(
              child: Center(
                child: Text(_presenter.errorMessage!),
              ),
            )

          else if (_presenter.searchResults.isEmpty)
            const Expanded(
              child: Center(
                child: Text('No jobs found.'),
              ),
            )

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
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Company: ${job.company}'),
                            Text('Location: ${job.location}'),
                            Text('Salary: ${job.salary}'),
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