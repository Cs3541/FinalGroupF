// Adjust `cages` to the `name:` in your pubspec.yaml if it differs.
import 'package:finalgroupf/models/journal_entry_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('create, update, delete', () async {
    final repo = InMemoryJournalRepository();
    final e = await repo.createEntry(
      companyName: ' Acme ',
      positionTitle: 'SWE I',
    );
    expect(e.companyName, 'Acme');

    await repo.updateEntry(e.copyWith(likes: 'Great team', interviewRating: 4));
    final updated = await repo.getEntry(e.id);
    expect(updated!.likes, 'Great team');
    expect(updated.interviewRating, 4);

    await repo.deleteEntry(e.id);
    expect(await repo.getEntries(), isEmpty);
  });

  test('rejects blank company/title', () {
    final repo = InMemoryJournalRepository();
    expect(
      () => repo.createEntry(companyName: ' ', positionTitle: 'x'),
      throwsArgumentError,
    );
  });

  test('watchEntries emits current list then changes', () async {
    final repo = InMemoryJournalRepository();
    await repo.createEntry(companyName: 'A', positionTitle: 'x');
    final emissions = <int>[];
    final sub = repo.watchEntries().listen((l) => emissions.add(l.length));
    await pumpEventQueue();
    await repo.createEntry(companyName: 'B', positionTitle: 'y');
    await pumpEventQueue();
    expect(emissions, [1, 2]);
    await sub.cancel();
  });

  test('rankByPreferences orders by weighted score, unrated last', () async {
    final repo = InMemoryJournalRepository();
    final a = await repo.createEntry(companyName: 'A', positionTitle: 'x');
    final b = await repo.createEntry(companyName: 'B', positionTitle: 'y');
    await repo.createEntry(companyName: 'C', positionTitle: 'z'); // unrated

    await repo.updateEntry(
      a.copyWith(
        preferenceRatings: {
          PreferenceCriterion.salary: 5,
          PreferenceCriterion.culture: 1,
        },
      ),
    );
    await repo.updateEntry(
      b.copyWith(
        preferenceRatings: {
          PreferenceCriterion.salary: 2,
          PreferenceCriterion.culture: 5,
        },
      ),
    );

    // User cares about culture 3x as much as salary.
    final ranked = await repo.rankByPreferences({
      PreferenceCriterion.salary: 1,
      PreferenceCriterion.culture: 3,
    });
    expect(ranked.map((r) => r.entry.companyName), ['B', 'A', 'C']);
    expect(ranked.first.score, closeTo((2 * 1 + 5 * 3) / 4, 1e-9));
    expect(ranked.last.score, isNull);
  });
}
