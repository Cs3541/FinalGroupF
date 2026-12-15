import 'package:flutter/material.dart';

import '../presenters/ai_career_presenter.dart';

class AiCareerSearchScreen extends StatefulWidget {
  const AiCareerSearchScreen({super.key});

  @override
  State<AiCareerSearchScreen> createState() =>
      _AiCareerSearchScreenState();
}

class _AiCareerSearchScreenState
    extends State<AiCareerSearchScreen> {
  final AiCareerPresenter _presenter = AiCareerPresenter();

  final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    _presenter.onCareersUpdated = () {
      if (mounted) {
        setState(() {});
      }
    };

    _presenter.loadCareers();
  }

  @override
  void dispose() {
    _presenter.onCareersUpdated = null;
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search for a career...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _presenter.clearSearch();
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: _presenter.searchCareers,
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_presenter.errorMessage!),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _presenter.loadCareers,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (_searchController.text.trim().isEmpty)
          const Expanded(
            child: Center(
              child: Text('Enter a job title to find careers.'),
            ),
          )
        else if (_presenter.searchResults.isEmpty)
          const Expanded(
            child: Center(
              child: Text('No careers found.'),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: _presenter.searchResults.length,
              itemBuilder: (context, index) {
                final career = _presenter.searchResults[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          career.jobTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${career.country} • ${career.year}',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildDetail(
                          Icons.work_outline,
                          'Experience',
                          career.experienceLevel,
                        ),
                        const SizedBox(height: 10),
                        _buildDetail(
                          Icons.school_outlined,
                          'Education',
                          career.educationLevel,
                        ),
                        const SizedBox(height: 10),
                        _buildDetail(
                          Icons.payments_outlined,
                          'Salary',
                          career.salary.toStringAsFixed(2),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildDetail(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(value),
        ),
      ],
    );
  }
}