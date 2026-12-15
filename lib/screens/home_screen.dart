import 'package:flutter/material.dart';
import '../presenters/calendar_presenter.dart';
import '../widgets/calendar_strip_widget.dart';
import '../widgets/day_selected_widget.dart';
import '../models/journal_entry_model.dart';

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
        ValueListenableBuilder<List<JournalEntry>>(
          valueListenable: _calendarPresenter.journalEntries,
          builder: (context, _, _) => Column(
            children: [
              CalendarStrip(
                presenter: _calendarPresenter,
                isMarked: (day) =>
                    _calendarPresenter.interviewsOn(day).isNotEmpty,
                onDaySelected: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              DaySelectedWidget(
                dayLabel: _calendarPresenter.selectedDayLabel,
                agenda: _calendarPresenter.interviewsOn(
                  _calendarPresenter.selectedDay,
                ),
                nextInterview: _calendarPresenter.nextInterview(),
              ),
            ],
          ),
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
