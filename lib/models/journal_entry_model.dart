/// Job Search Journal model (Ethan).
///
/// Covers the three parts of the "Job Search Journal" feature in the spec:
///   e. record the experience (likes, first impressions, challenges,
///      suggestions to improve for an interview)
///   f. compare job positions based on the user's preferences
///   g. rate the job interview experience
///
/// Contents of this file:
///   1. Enums + JournalEntry (the data)
///   2. JournalRepository (contract the presenter talks to)
///   3. FirestoreJournalRepository (the real storage, per user)
///   4. InMemoryJournalRepository (mock for tests / before Firebase works)
///
/// Firestore layout: users/{uid}/journalEntries/{entryId}
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

// ===========================================================================
// 1. Data
// ===========================================================================

/// Where the user is with this job.
enum ApplicationStage {
  researching('Researching'),
  applied('Applied'),
  interviewing('Interviewing'),
  offer('Offer'),
  rejected('Rejected'),
  withdrawn('Withdrawn');

  const ApplicationStage(this.label);

  final String label;

  static ApplicationStage fromName(String? name) =>
      ApplicationStage.values.firstWhere(
        (s) => s.name == name,
        orElse: () => ApplicationStage.researching,
      );
}

/// Things a user can rate a position on (1–5) so positions can be compared.
enum PreferenceCriterion {
  salary('Salary'),
  location('Location'),
  culture('Company culture'),
  growth('Growth / learning'),
  workLifeBalance('Work-life balance'),
  remote('Remote flexibility'),
  benefits('Benefits');

  const PreferenceCriterion(this.label);

  final String label;

  static PreferenceCriterion? tryFromName(String name) {
    for (final c in PreferenceCriterion.values) {
      if (c.name == name) return c;
    }
    return null;
  }
}

class JournalEntry {
  JournalEntry({
    required this.id,
    required this.companyName,
    required this.positionTitle,
    this.location = '',
    this.salary,
    this.sourceJobId,
    this.stage = ApplicationStage.researching,
    this.interviewDate,
    this.firstImpressions = '',
    this.likes = '',
    this.challenges = '',
    this.improvementNotes = '',
    this.interviewRating,
    Map<PreferenceCriterion, int> preferenceRatings = const {},
    required this.createdAt,
    required this.updatedAt,
  }) : assert(
         interviewRating == null || _isValidRating(interviewRating),
         'interviewRating must be 1–5',
       ),
       preferenceRatings = Map.unmodifiable(
         Map.fromEntries(
           preferenceRatings.entries.where((e) => _isValidRating(e.value)),
         ),
       );

  static const int minRating = 1;
  static const int maxRating = 5;

  static bool _isValidRating(int r) => r >= minRating && r <= maxRating;

  final String id;

  // --- The job ---
  final String companyName;
  final String positionTitle;
  final String location;

  /// Annual salary in USD if known. Kept as a number so it can be compared.
  final double? salary;

  /// Optional link back to a row in the SE Jobs / AI Jobs dataset, e.g. when
  /// the user starts an entry from Job Search or a pinned job.
  final String? sourceJobId;

  final ApplicationStage stage;
  final DateTime? interviewDate;

  // --- (e) Recording the experience ---
  final String firstImpressions;
  final String likes;
  final String challenges;
  final String improvementNotes;

  // --- (g) Interview rating, 1–5, null = not rated yet ---
  final int? interviewRating;

  // --- (f) Per-criterion ratings used for comparison ---
  final Map<PreferenceCriterion, int> preferenceRatings;

  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasInterviewRating => interviewRating != null;

  /// Weighted score (1–5 scale) for comparing positions.
  ///
  /// [weights] is how much the user cares about each criterion (0 = ignore).
  /// Only criteria this entry has rated AND the user weights > 0 count.
  /// Returns null if nothing overlaps, so unrated entries don't look like 0s.
  double? weightedScore(Map<PreferenceCriterion, int> weights) {
    var total = 0.0;
    var weightSum = 0;
    for (final entry in preferenceRatings.entries) {
      final w = weights[entry.key] ?? 0;
      if (w <= 0) continue;
      total += entry.value * w;
      weightSum += w;
    }
    return weightSum == 0 ? null : total / weightSum;
  }

  /// Use the `clear…` flags to set a nullable field back to null, since
  /// passing null to copyWith means "keep the current value".
  JournalEntry copyWith({
    String? companyName,
    String? positionTitle,
    String? location,
    double? salary,
    bool clearSalary = false,
    String? sourceJobId,
    bool clearSourceJobId = false,
    ApplicationStage? stage,
    DateTime? interviewDate,
    bool clearInterviewDate = false,
    String? firstImpressions,
    String? likes,
    String? challenges,
    String? improvementNotes,
    int? interviewRating,
    bool clearInterviewRating = false,
    Map<PreferenceCriterion, int>? preferenceRatings,
    DateTime? updatedAt,
  }) {
    return JournalEntry(
      id: id,
      companyName: companyName ?? this.companyName,
      positionTitle: positionTitle ?? this.positionTitle,
      location: location ?? this.location,
      salary: clearSalary ? null : (salary ?? this.salary),
      sourceJobId: clearSourceJobId ? null : (sourceJobId ?? this.sourceJobId),
      stage: stage ?? this.stage,
      interviewDate: clearInterviewDate
          ? null
          : (interviewDate ?? this.interviewDate),
      firstImpressions: firstImpressions ?? this.firstImpressions,
      likes: likes ?? this.likes,
      challenges: challenges ?? this.challenges,
      improvementNotes: improvementNotes ?? this.improvementNotes,
      interviewRating: clearInterviewRating
          ? null
          : (interviewRating ?? this.interviewRating),
      preferenceRatings: preferenceRatings ?? this.preferenceRatings,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'companyName': companyName,
    'positionTitle': positionTitle,
    'location': location,
    'salary': salary,
    'sourceJobId': sourceJobId,
    'stage': stage.name,
    'interviewDate': interviewDate?.toIso8601String(),
    'firstImpressions': firstImpressions,
    'likes': likes,
    'challenges': challenges,
    'improvementNotes': improvementNotes,
    'interviewRating': interviewRating,
    'preferenceRatings': {
      for (final e in preferenceRatings.entries) e.key.name: e.value,
    },
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    final rawRatings =
        (json['preferenceRatings'] as Map?)?.cast<String, dynamic>() ?? {};
    final ratings = <PreferenceCriterion, int>{};
    rawRatings.forEach((key, value) {
      final criterion = PreferenceCriterion.tryFromName(key);
      if (criterion != null && value is num) ratings[criterion] = value.toInt();
    });

    final rating = (json['interviewRating'] as num?)?.toInt();

    return JournalEntry(
      id: json['id'] as String,
      companyName: json['companyName'] as String? ?? '',
      positionTitle: json['positionTitle'] as String? ?? '',
      location: json['location'] as String? ?? '',
      salary: (json['salary'] as num?)?.toDouble(),
      sourceJobId: json['sourceJobId'] as String?,
      stage: ApplicationStage.fromName(json['stage'] as String?),
      interviewDate: _parseDate(json['interviewDate']),
      firstImpressions: json['firstImpressions'] as String? ?? '',
      likes: json['likes'] as String? ?? '',
      challenges: json['challenges'] as String? ?? '',
      improvementNotes: json['improvementNotes'] as String? ?? '',
      // Drop out-of-range values from bad data instead of tripping the assert.
      interviewRating: rating != null && _isValidRating(rating) ? rating : null,
      preferenceRatings: ratings,
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(json['updatedAt']) ?? DateTime.now(),
    );
  }

  static DateTime? _parseDate(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  @override
  bool operator ==(Object other) =>
      other is JournalEntry && other.id == id && other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(id, updatedAt);

  @override
  String toString() =>
      'JournalEntry($id, $positionTitle @ $companyName, ${stage.name})';
}

// ===========================================================================
// 2. Repository contract
// ===========================================================================

/// What the Journal presenter talks to. It never knows where entries are
/// stored, so tests can use [InMemoryJournalRepository] and the app can use
/// [FirestoreJournalRepository] with no other code changes.
abstract class JournalRepository {
  /// Emits the current list right away, then again after every change.
  /// Sorted newest-updated first.
  Stream<List<JournalEntry>> watchEntries();

  Future<List<JournalEntry>> getEntries();

  Future<JournalEntry?> getEntry(String id);

  /// Creates a new entry and returns it with its generated id/timestamps.
  /// Throws [ArgumentError] if company or title is blank.
  Future<JournalEntry> createEntry({
    required String companyName,
    required String positionTitle,
    String location = '',
    double? salary,
    String? sourceJobId,
    ApplicationStage stage = ApplicationStage.researching,
  });

  /// Saves an edited entry (bumps updatedAt). Throws [StateError] if the id
  /// doesn't exist.
  Future<JournalEntry> updateEntry(JournalEntry entry);

  Future<void> deleteEntry(String id);

  /// (f) Entries ranked by how well they match the user's [weights].
  /// Entries with no usable ratings go last.
  Future<List<RankedJournalEntry>> rankByPreferences(
    Map<PreferenceCriterion, int> weights,
  ) async => rankEntries(await getEntries(), weights);

  void dispose() {}
}

class RankedJournalEntry {
  const RankedJournalEntry(this.entry, this.score);

  final JournalEntry entry;

  /// 1–5, or null if the entry couldn't be scored with the given weights.
  final double? score;
}

/// Shared ranking logic so every repository compares positions the same way.
List<RankedJournalEntry> rankEntries(
  List<JournalEntry> entries,
  Map<PreferenceCriterion, int> weights,
) {
  final ranked = [
    for (final e in entries) RankedJournalEntry(e, e.weightedScore(weights)),
  ];
  ranked.sort((a, b) {
    if (a.score == null && b.score == null) return 0;
    if (a.score == null) return 1;
    if (b.score == null) return -1;
    return b.score!.compareTo(a.score!);
  });
  return ranked;
}

/// Trims and checks the required fields; shared by both repositories.
(String, String) _validateRequired(String companyName, String positionTitle) {
  final company = companyName.trim();
  final title = positionTitle.trim();
  if (company.isEmpty || title.isEmpty) {
    throw ArgumentError('Company name and position title are required.');
  }
  return (company, title);
}

// ===========================================================================
// 3. Firestore (main storage)
// ===========================================================================

/// Stores each user's entries at `users/{userId}/journalEntries/{entryId}`.
///
/// [userId] should be the Firebase Auth uid from the auth gate, e.g.
/// `FirebaseAuth.instance.currentUser!.uid`. Make a new repository when the
/// signed-in user changes.
class FirestoreJournalRepository extends JournalRepository {
  FirestoreJournalRepository({
    required this.userId,
    FirebaseFirestore? firestore,
    DateTime Function()? clock,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _now = clock ?? DateTime.now;

  final String userId;
  final FirebaseFirestore _db;
  final DateTime Function() _now;

  static const _dateFields = ['interviewDate', 'createdAt', 'updatedAt'];

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection('users').doc(userId).collection('journalEntries');

  /// JournalEntry -> Firestore document. Dates become Timestamps so
  /// Firestore can sort by them; the id is the document id, not a field.
  Map<String, dynamic> _toDoc(JournalEntry entry) {
    final data = entry.toJson()..remove('id');
    for (final field in _dateFields) {
      final value = data[field];
      if (value is String) {
        data[field] = Timestamp.fromDate(DateTime.parse(value));
      }
    }
    return data;
  }

  /// Firestore document -> JournalEntry (reverse of [_toDoc]).
  JournalEntry _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data() ?? const {});
    for (final field in _dateFields) {
      final value = data[field];
      if (value is Timestamp) data[field] = value.toDate().toIso8601String();
    }
    data['id'] = doc.id;
    return JournalEntry.fromJson(data);
  }

  @override
  Stream<List<JournalEntry>> watchEntries() => _collection
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((snap) => List.unmodifiable(snap.docs.map(_fromDoc)));

  @override
  Future<List<JournalEntry>> getEntries() async {
    final snap = await _collection.orderBy('updatedAt', descending: true).get();
    return List.unmodifiable(snap.docs.map(_fromDoc));
  }

  @override
  Future<JournalEntry?> getEntry(String id) async {
    final doc = await _collection.doc(id).get();
    return doc.exists ? _fromDoc(doc) : null;
  }

  @override
  Future<JournalEntry> createEntry({
    required String companyName,
    required String positionTitle,
    String location = '',
    double? salary,
    String? sourceJobId,
    ApplicationStage stage = ApplicationStage.researching,
  }) async {
    final (company, title) = _validateRequired(companyName, positionTitle);
    final ref = _collection.doc(); // Firestore generates the id
    final now = _now();
    final entry = JournalEntry(
      id: ref.id,
      companyName: company,
      positionTitle: title,
      location: location.trim(),
      salary: salary,
      sourceJobId: sourceJobId,
      stage: stage,
      createdAt: now,
      updatedAt: now,
    );
    await ref.set(_toDoc(entry));
    return entry;
  }

  @override
  Future<JournalEntry> updateEntry(JournalEntry entry) async {
    final saved = entry.copyWith(updatedAt: _now());
    try {
      // update() (not set()) so a deleted entry isn't silently recreated.
      await _collection.doc(saved.id).update(_toDoc(saved));
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        throw StateError('No journal entry with id ${saved.id}');
      }
      rethrow;
    }
    return saved;
  }

  @override
  Future<void> deleteEntry(String id) => _collection.doc(id).delete();
}

// ===========================================================================
// 4. In-memory mock (tests, demos without Firebase)
// ===========================================================================

class InMemoryJournalRepository extends JournalRepository {
  InMemoryJournalRepository({DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final DateTime Function() _now;

  final Map<String, JournalEntry> _entries = {};
  final StreamController<List<JournalEntry>> _changes =
      StreamController.broadcast();

  int _idCounter = 0;

  List<JournalEntry> _snapshot() {
    final list = _entries.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(list);
  }

  void _notify() => _changes.add(_snapshot());

  @override
  Stream<List<JournalEntry>> watchEntries() {
    // Per-listener controller so each new listener gets the current list
    // immediately, the same way Firestore's snapshots() does.
    StreamSubscription<List<JournalEntry>>? sub;
    late final StreamController<List<JournalEntry>> controller;
    controller = StreamController<List<JournalEntry>>(
      onListen: () {
        controller.add(_snapshot());
        sub = _changes.stream.listen(controller.add);
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<List<JournalEntry>> getEntries() async => _snapshot();

  @override
  Future<JournalEntry?> getEntry(String id) async => _entries[id];

  @override
  Future<JournalEntry> createEntry({
    required String companyName,
    required String positionTitle,
    String location = '',
    double? salary,
    String? sourceJobId,
    ApplicationStage stage = ApplicationStage.researching,
  }) async {
    final (company, title) = _validateRequired(companyName, positionTitle);
    final now = _now();
    final entry = JournalEntry(
      id: '${now.microsecondsSinceEpoch}-${_idCounter++}',
      companyName: company,
      positionTitle: title,
      location: location.trim(),
      salary: salary,
      sourceJobId: sourceJobId,
      stage: stage,
      createdAt: now,
      updatedAt: now,
    );
    _entries[entry.id] = entry;
    _notify();
    return entry;
  }

  @override
  Future<JournalEntry> updateEntry(JournalEntry entry) async {
    if (!_entries.containsKey(entry.id)) {
      throw StateError('No journal entry with id ${entry.id}');
    }
    final saved = entry.copyWith(updatedAt: _now());
    _entries[saved.id] = saved;
    _notify();
    return saved;
  }

  @override
  Future<void> deleteEntry(String id) async {
    if (_entries.remove(id) != null) _notify();
  }

  @override
  void dispose() => _changes.close();
}
