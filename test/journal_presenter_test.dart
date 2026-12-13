import 'package:finalgroupf/models/journal_entry_model.dart';
import 'package:finalgroupf/presenters/journal_presenter.dart';
import 'package:finalgroupf/views/journal_view.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeView implements JournalView {
  List<JournalEntry> entries = const [];
  final errors = <String>[];

  @override
  void showLoading() {}
  @override
  void showEntries(List<JournalEntry> e) => entries = e;
  @override
  void showError(String message) => errors.add(message);
}

void main() {
  test('saving a new form creates an entry with all its details', () async {
    final view = _FakeView();
    final presenter = JournalPresenter(view, InMemoryJournalRepository())
      ..start();

    await presenter.save(
      const JournalEntryForm(
        companyName: 'Acme',
        positionTitle: 'SWE I',
        likes: 'Nice team',
        interviewRating: 4,
        preferenceRatings: {PreferenceCriterion.salary: 5},
      ),
    );
    await pumpEventQueue();

    final saved = view.entries.single;
    expect(saved.likes, 'Nice team');
    expect(saved.interviewRating, 4);
    expect(saved.preferenceRatings[PreferenceCriterion.salary], 5);
    expect(view.errors, isEmpty);
    presenter.dispose();
  });

  test('editing can clear a rating', () async {
    final view = _FakeView();
    final presenter = JournalPresenter(view, InMemoryJournalRepository())
      ..start();
    await presenter.save(
      const JournalEntryForm(
        companyName: 'A',
        positionTitle: 'x',
        interviewRating: 3,
      ),
    );
    await pumpEventQueue();

    await presenter.save(
      const JournalEntryForm(companyName: 'A', positionTitle: 'x'),
      existing: view.entries.single,
    );
    await pumpEventQueue();

    expect(view.entries.single.interviewRating, isNull);
    presenter.dispose();
  });

  test('blank company shows an error instead of crashing', () async {
    final view = _FakeView();
    final presenter = JournalPresenter(view, InMemoryJournalRepository())
      ..start();
    await presenter.save(
      const JournalEntryForm(companyName: ' ', positionTitle: 'x'),
    );
    expect(view.errors, hasLength(1));
    presenter.dispose();
  });
}
