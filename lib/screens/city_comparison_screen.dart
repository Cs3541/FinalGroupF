import 'package:flutter/material.dart';

import '../models/city_comparison_model.dart';
import '../presenters/city_comparison_presenter.dart';

class CityComparisonScreen extends StatefulWidget {
  const CityComparisonScreen({super.key});

  @override
  State<CityComparisonScreen> createState() => _CityComparisonScreenState();
}

class _CityComparisonScreenState extends State<CityComparisonScreen> {
  final CityComparisonPresenter _presenter = CityComparisonPresenter();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _presenter.onUpdated = () {
      if (mounted) setState(() {});
    };
    _presenter.load();
  }

  @override
  void dispose() {
    _presenter.onUpdated = null;
    _searchController.dispose();
    super.dispose();
  }

  static String _money(double value) => '\$${(value / 1000).round()}k';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Job type filter
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Filter by job type (e.g. backend, senior, java)',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _presenter.setQuery('');
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: _presenter.setQuery,
          ),
        ),

        // Sort + minimum jobs
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Text('Sort: '),
              DropdownButton<CitySort>(
                value: _presenter.sort,
                items: [
                  for (final s in CitySort.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (s) {
                  if (s != null) _presenter.setSort(s);
                },
              ),
              const Spacer(),
              const Text('Min jobs: '),
              DropdownButton<int>(
                value: _presenter.minJobs,
                items: [
                  for (final n in const [1, 2, 3, 5])
                    DropdownMenuItem(value: n, child: Text('$n')),
                ],
                onChanged: (n) {
                  if (n != null) _presenter.setMinJobs(n);
                },
              ),
            ],
          ),
        ),

        Expanded(child: _buildResults(context)),
      ],
    );
  }

  Widget _buildResults(BuildContext context) {
    final theme = Theme.of(context);

    if (_presenter.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_presenter.errorMessage != null) {
      return Center(child: Text(_presenter.errorMessage!));
    }

    final cities = _presenter.cities;
    final best = _presenter.highestPaying;
    if (cities.isEmpty || best == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No cities match. Try a broader job type or a lower "Min jobs".',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: cities.length + 1,
      itemBuilder: (context, index) {
        // Summary: which location pays the most
        if (index == 0) {
          return Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            color: theme.colorScheme.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.emoji_events_outlined),
              title: Text('Highest paying: ${best.city}'),
              subtitle: Text(
                '${_money(best.averageSalary)} average across '
                '${best.jobCount} ${best.jobCount == 1 ? 'job' : 'jobs'} · '
                '${cities.length} cities compared',
              ),
            ),
          );
        }

        final city = cities[index - 1];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            leading: CircleAvatar(radius: 16, child: Text('$index')),
            title: Text(
              city.city,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  '${_money(city.averageSalary)} avg · '
                  '${city.jobCount} ${city.jobCount == 1 ? 'job' : 'jobs'} · '
                  '${_money(city.minSalary)}–${_money(city.maxSalary)}',
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: city.averageSalary / best.averageSalary,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
            children: [
              for (final cityJob in city.jobs)
                ListTile(
                  dense: true,
                  title: Text(cityJob.job.jobTitle),
                  subtitle: Text(cityJob.job.company),
                  trailing: Text(_money(cityJob.annualSalary)),
                ),
            ],
          ),
        );
      },
    );
  }
}
