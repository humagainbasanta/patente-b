// Review selection rules (docs/LEARNING_ENGINE.md, "Review selection").
import 'package:learning/learning.dart';
import 'package:test/test.dart';

final now = DateTime.utc(2026, 12, 21, 9);
const sched = Scheduler();

DueCandidate due(
  String id, {
  CardStatus status = CardStatus.review,
  int daysOverdue = 1,
  String topic = 't1',
  String? concept,
  double stability = 5,
  bool misconception = false,
  int importance = 0,
}) {
  final dueAt = now.subtract(Duration(days: daysOverdue));
  return DueCandidate(
    state: CardState(
      cardId: id,
      status: status,
      schedulerConfig: 'x',
      stability: stability,
      difficulty: 5,
      step: status == CardStatus.review ? null : 0,
      due: dueAt,
      lastReview: dueAt.subtract(Duration(days: stability.round())),
      reps: 3,
    ),
    conceptId: concept ?? id,
    topicId: topic,
    importance: importance,
    unresolvedHighConfidenceError: misconception,
  );
}

NewCandidate fresh(String id, int order,
        {String topic = 't1', bool ready = true}) =>
    NewCandidate(
        cardId: id,
        conceptId: id,
        topicId: topic,
        curriculumOrder: order,
        prerequisitesMet: ready);

List<String> ids(List<QueueItem> q) => q.map((i) => i.cardId).toList();

void main() {
  test('learning steps and misconceptions come first', () {
    final q = buildQueue(
        QueueRequest(nowUtc: now, size: 10, due: [
          due('r1', daysOverdue: 30),
          due('l1', status: CardStatus.learning, daysOverdue: 0),
          due('m1', misconception: true),
        ], fresh: const []),
        sched);
    expect(ids(q).take(2), unorderedEquals(['l1', 'm1']));
    expect(q.firstWhere((i) => i.cardId == 'm1').reason,
        QueueReason.misconception);
  });

  test('cards not yet due are excluded', () {
    final notDue = due('x', daysOverdue: -1);
    final q = buildQueue(
        QueueRequest(nowUtc: now, due: [notDue], fresh: const []), sched);
    expect(q, isEmpty);
  });

  test('about 70/30 due vs new when both are available', () {
    final q = buildQueue(
        QueueRequest(
          nowUtc: now,
          size: 10,
          due: [for (var i = 0; i < 20; i++) due('r$i', topic: 't${i % 3}')],
          fresh: [for (var i = 0; i < 20; i++) fresh('n$i', i)],
        ),
        sched);
    expect(q, hasLength(10));
    expect(q.where((i) => i.reason == QueueReason.newCard), hasLength(3));
  });

  test('new cards fill the queue when little is due', () {
    final q = buildQueue(
        QueueRequest(
          nowUtc: now,
          size: 10,
          due: [due('r1')],
          fresh: [for (var i = 0; i < 20; i++) fresh('n$i', i)],
        ),
        sched);
    expect(q, hasLength(10));
    expect(q.where((i) => i.reason == QueueReason.newCard), hasLength(9));
  });

  test('new cards follow curriculum order and prerequisites', () {
    final q = buildQueue(
        QueueRequest(nowUtc: now, size: 3, due: const [], fresh: [
          fresh('n3', 3),
          fresh('n1', 1),
          fresh('blocked', 0, ready: false),
          fresh('n2', 2),
        ]),
        sched);
    expect(ids(q), ['n1', 'n2', 'n3']);
  });

  test('no new cards when overdue exceeds 2x daily target, unless overridden',
      () {
    final backlog = [for (var i = 0; i < 21; i++) due('r$i')];
    final req = QueueRequest(
        nowUtc: now,
        size: 30,
        dailyReviewTarget: 10,
        due: backlog,
        fresh: [fresh('n1', 1)]);
    expect(buildQueue(req, sched).any((i) => i.reason == QueueReason.newCard),
        isFalse);
    final override = QueueRequest(
        nowUtc: now,
        size: 30,
        dailyReviewTarget: 10,
        due: backlog,
        fresh: [fresh('n1', 1)],
        allowNewDespiteBacklog: true);
    expect(buildQueue(override, sched).any((i) => i.cardId == 'n1'), isTrue);
  });

  test('starvation guard: oldest due cards get reserved slots', () {
    // Many urgent-by-recall cards would otherwise crowd out the oldest one.
    final q = buildQueue(
        QueueRequest(
          nowUtc: now,
          size: 5,
          due: [
            due('ancient', daysOverdue: 200, stability: 400),
            for (var i = 0; i < 10; i++)
              due('weak$i', daysOverdue: 2, stability: 0.5),
          ],
          fresh: const [],
        ),
        sched);
    expect(ids(q), contains('ancient'));
  });

  test('lower predicted recall is reviewed first among reviews', () {
    final q = buildQueue(
        QueueRequest(
          nowUtc: now,
          size: 2,
          starvationShare: 0,
          due: [
            due('strong', stability: 100, daysOverdue: 1),
            due('weak', stability: 1, daysOverdue: 1),
            due('mid', stability: 10, daysOverdue: 1),
          ],
          fresh: const [],
        ),
        sched);
    expect(ids(q), ['weak', 'mid']);
  });

  test('reviews are mixed across topics', () {
    final q = buildQueue(
        QueueRequest(
          nowUtc: now,
          size: 4,
          starvationShare: 0,
          due: [
            due('a1', topic: 'A', stability: 1),
            due('a2', topic: 'A', stability: 1.1),
            due('b1', topic: 'B', stability: 50),
            due('b2', topic: 'B', stability: 60),
          ],
          fresh: const [],
        ),
        sched);
    final topics = q.map((i) => i.cardId[0]).toList();
    expect(topics.take(2).toSet(), {'a', 'b'});
  });

  test('siblings: one card per concept, buried concepts skipped', () {
    final q = buildQueue(
        QueueRequest(
          nowUtc: now,
          size: 10,
          due: [
            due('strada|meaning', concept: 'strada'),
            due('strada|listening', concept: 'strada'),
            due('corsia|meaning', concept: 'corsia'),
          ],
          fresh: [fresh('incrocio', 1)],
          buriedConceptIds: const {'corsia'},
        ),
        sched);
    expect(q.where((i) => i.conceptId == 'strada'), hasLength(1));
    expect(q.any((i) => i.conceptId == 'corsia'), isFalse);
    expect(ids(q), contains('incrocio'));
  });

  test('never exceeds size and is deterministic', () {
    QueueRequest req() => QueueRequest(
        nowUtc: now,
        size: 7,
        due: [for (var i = 0; i < 15; i++) due('r$i', topic: 't${i % 4}')],
        fresh: [for (var i = 0; i < 15; i++) fresh('n$i', i)]);
    final a = buildQueue(req(), sched), b = buildQueue(req(), sched);
    expect(a, hasLength(7));
    expect(ids(a), ids(b));
  });

  group('insertRepair', () {
    final q = [
      for (var i = 0; i < 8; i++) QueueItem('c$i', 'c$i', QueueReason.review)
    ];
    const missed = QueueItem('c0', 'c0', QueueReason.review);

    test('re-asks after the gap', () {
      final r = insertRepair(q, 0, missed, gap: 3);
      expect(r.indexOf(missed, 1), 4);
      expect(r, hasLength(9));
    });

    test('goes to the end of a short queue', () {
      final r = insertRepair(q.take(2).toList(), 1, missed, gap: 3);
      expect(r.last, missed);
    });
  });
}
