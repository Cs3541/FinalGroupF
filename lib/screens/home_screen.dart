import 'package:flutter/material.dart';
import '../presenters/calendar_presenter.dart';
import '../widgets/calendar_strip_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.displayName = 'there'});

  final String displayName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

  class _HomeScreenState extends State<HomeScreen> {
    final CalendarPresenter _calendarPresenter = CalendarPresenter();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Welcome, ${widget.displayName}!',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
        CalendarStrip(
          presenter: _calendarPresenter,
          isMarked: (_) => false,
          onDaySelected: (_) => setState(() {}),
          ),
        const SizedBox(height: 24),
        Text(
          'Pinned jobs',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        const Text('Your saved jobs will appear here.'),
      ],
    );
  }
}
