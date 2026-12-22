// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'learner_database.dart';

// ignore_for_file: type=lint
class $LearnerCardsTable extends LearnerCards
    with TableInfo<$LearnerCardsTable, LearnerCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnerCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueUtcUsMeta = const VerificationMeta(
    'dueUtcUs',
  );
  @override
  late final GeneratedColumn<int> dueUtcUs = GeneratedColumn<int>(
    'due_utc_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReviewUtcUsMeta = const VerificationMeta(
    'lastReviewUtcUs',
  );
  @override
  late final GeneratedColumn<int> lastReviewUtcUs = GeneratedColumn<int>(
    'last_review_utc_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schedulerConfigMeta = const VerificationMeta(
    'schedulerConfig',
  );
  @override
  late final GeneratedColumn<String> schedulerConfig = GeneratedColumn<String>(
    'scheduler_config',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cardId,
    status,
    stability,
    difficulty,
    step,
    dueUtcUs,
    lastReviewUtcUs,
    reps,
    lapses,
    schedulerConfig,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learner_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearnerCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('due_utc_us')) {
      context.handle(
        _dueUtcUsMeta,
        dueUtcUs.isAcceptableOrUnknown(data['due_utc_us']!, _dueUtcUsMeta),
      );
    }
    if (data.containsKey('last_review_utc_us')) {
      context.handle(
        _lastReviewUtcUsMeta,
        lastReviewUtcUs.isAcceptableOrUnknown(
          data['last_review_utc_us']!,
          _lastReviewUtcUsMeta,
        ),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    } else if (isInserting) {
      context.missing(_lapsesMeta);
    }
    if (data.containsKey('scheduler_config')) {
      context.handle(
        _schedulerConfigMeta,
        schedulerConfig.isAcceptableOrUnknown(
          data['scheduler_config']!,
          _schedulerConfigMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schedulerConfigMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId};
  @override
  LearnerCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearnerCard(
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      ),
      dueUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_utc_us'],
      ),
      lastReviewUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_review_utc_us'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      schedulerConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduler_config'],
      )!,
    );
  }

  @override
  $LearnerCardsTable createAlias(String alias) {
    return $LearnerCardsTable(attachedDatabase, alias);
  }
}

class LearnerCard extends DataClass implements Insertable<LearnerCard> {
  final String cardId;
  final String status;
  final double? stability;
  final double? difficulty;
  final int? step;
  final int? dueUtcUs;
  final int? lastReviewUtcUs;
  final int reps;
  final int lapses;
  final String schedulerConfig;
  const LearnerCard({
    required this.cardId,
    required this.status,
    this.stability,
    this.difficulty,
    this.step,
    this.dueUtcUs,
    this.lastReviewUtcUs,
    required this.reps,
    required this.lapses,
    required this.schedulerConfig,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<String>(cardId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    if (!nullToAbsent || step != null) {
      map['step'] = Variable<int>(step);
    }
    if (!nullToAbsent || dueUtcUs != null) {
      map['due_utc_us'] = Variable<int>(dueUtcUs);
    }
    if (!nullToAbsent || lastReviewUtcUs != null) {
      map['last_review_utc_us'] = Variable<int>(lastReviewUtcUs);
    }
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    map['scheduler_config'] = Variable<String>(schedulerConfig);
    return map;
  }

  LearnerCardsCompanion toCompanion(bool nullToAbsent) {
    return LearnerCardsCompanion(
      cardId: Value(cardId),
      status: Value(status),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      step: step == null && nullToAbsent ? const Value.absent() : Value(step),
      dueUtcUs: dueUtcUs == null && nullToAbsent
          ? const Value.absent()
          : Value(dueUtcUs),
      lastReviewUtcUs: lastReviewUtcUs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewUtcUs),
      reps: Value(reps),
      lapses: Value(lapses),
      schedulerConfig: Value(schedulerConfig),
    );
  }

  factory LearnerCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearnerCard(
      cardId: serializer.fromJson<String>(json['cardId']),
      status: serializer.fromJson<String>(json['status']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      step: serializer.fromJson<int?>(json['step']),
      dueUtcUs: serializer.fromJson<int?>(json['dueUtcUs']),
      lastReviewUtcUs: serializer.fromJson<int?>(json['lastReviewUtcUs']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      schedulerConfig: serializer.fromJson<String>(json['schedulerConfig']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<String>(cardId),
      'status': serializer.toJson<String>(status),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'step': serializer.toJson<int?>(step),
      'dueUtcUs': serializer.toJson<int?>(dueUtcUs),
      'lastReviewUtcUs': serializer.toJson<int?>(lastReviewUtcUs),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'schedulerConfig': serializer.toJson<String>(schedulerConfig),
    };
  }

  LearnerCard copyWith({
    String? cardId,
    String? status,
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    Value<int?> step = const Value.absent(),
    Value<int?> dueUtcUs = const Value.absent(),
    Value<int?> lastReviewUtcUs = const Value.absent(),
    int? reps,
    int? lapses,
    String? schedulerConfig,
  }) => LearnerCard(
    cardId: cardId ?? this.cardId,
    status: status ?? this.status,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    step: step.present ? step.value : this.step,
    dueUtcUs: dueUtcUs.present ? dueUtcUs.value : this.dueUtcUs,
    lastReviewUtcUs: lastReviewUtcUs.present
        ? lastReviewUtcUs.value
        : this.lastReviewUtcUs,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    schedulerConfig: schedulerConfig ?? this.schedulerConfig,
  );
  LearnerCard copyWithCompanion(LearnerCardsCompanion data) {
    return LearnerCard(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      status: data.status.present ? data.status.value : this.status,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      step: data.step.present ? data.step.value : this.step,
      dueUtcUs: data.dueUtcUs.present ? data.dueUtcUs.value : this.dueUtcUs,
      lastReviewUtcUs: data.lastReviewUtcUs.present
          ? data.lastReviewUtcUs.value
          : this.lastReviewUtcUs,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      schedulerConfig: data.schedulerConfig.present
          ? data.schedulerConfig.value
          : this.schedulerConfig,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearnerCard(')
          ..write('cardId: $cardId, ')
          ..write('status: $status, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('step: $step, ')
          ..write('dueUtcUs: $dueUtcUs, ')
          ..write('lastReviewUtcUs: $lastReviewUtcUs, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('schedulerConfig: $schedulerConfig')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cardId,
    status,
    stability,
    difficulty,
    step,
    dueUtcUs,
    lastReviewUtcUs,
    reps,
    lapses,
    schedulerConfig,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearnerCard &&
          other.cardId == this.cardId &&
          other.status == this.status &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.step == this.step &&
          other.dueUtcUs == this.dueUtcUs &&
          other.lastReviewUtcUs == this.lastReviewUtcUs &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.schedulerConfig == this.schedulerConfig);
}

class LearnerCardsCompanion extends UpdateCompanion<LearnerCard> {
  final Value<String> cardId;
  final Value<String> status;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<int?> step;
  final Value<int?> dueUtcUs;
  final Value<int?> lastReviewUtcUs;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<String> schedulerConfig;
  final Value<int> rowid;
  const LearnerCardsCompanion({
    this.cardId = const Value.absent(),
    this.status = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.step = const Value.absent(),
    this.dueUtcUs = const Value.absent(),
    this.lastReviewUtcUs = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.schedulerConfig = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearnerCardsCompanion.insert({
    required String cardId,
    required String status,
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.step = const Value.absent(),
    this.dueUtcUs = const Value.absent(),
    this.lastReviewUtcUs = const Value.absent(),
    required int reps,
    required int lapses,
    required String schedulerConfig,
    this.rowid = const Value.absent(),
  }) : cardId = Value(cardId),
       status = Value(status),
       reps = Value(reps),
       lapses = Value(lapses),
       schedulerConfig = Value(schedulerConfig);
  static Insertable<LearnerCard> custom({
    Expression<String>? cardId,
    Expression<String>? status,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? step,
    Expression<int>? dueUtcUs,
    Expression<int>? lastReviewUtcUs,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<String>? schedulerConfig,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (status != null) 'status': status,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (step != null) 'step': step,
      if (dueUtcUs != null) 'due_utc_us': dueUtcUs,
      if (lastReviewUtcUs != null) 'last_review_utc_us': lastReviewUtcUs,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (schedulerConfig != null) 'scheduler_config': schedulerConfig,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearnerCardsCompanion copyWith({
    Value<String>? cardId,
    Value<String>? status,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<int?>? step,
    Value<int?>? dueUtcUs,
    Value<int?>? lastReviewUtcUs,
    Value<int>? reps,
    Value<int>? lapses,
    Value<String>? schedulerConfig,
    Value<int>? rowid,
  }) {
    return LearnerCardsCompanion(
      cardId: cardId ?? this.cardId,
      status: status ?? this.status,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      step: step ?? this.step,
      dueUtcUs: dueUtcUs ?? this.dueUtcUs,
      lastReviewUtcUs: lastReviewUtcUs ?? this.lastReviewUtcUs,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      schedulerConfig: schedulerConfig ?? this.schedulerConfig,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (dueUtcUs.present) {
      map['due_utc_us'] = Variable<int>(dueUtcUs.value);
    }
    if (lastReviewUtcUs.present) {
      map['last_review_utc_us'] = Variable<int>(lastReviewUtcUs.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (schedulerConfig.present) {
      map['scheduler_config'] = Variable<String>(schedulerConfig.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnerCardsCompanion(')
          ..write('cardId: $cardId, ')
          ..write('status: $status, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('step: $step, ')
          ..write('dueUtcUs: $dueUtcUs, ')
          ..write('lastReviewUtcUs: $lastReviewUtcUs, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('schedulerConfig: $schedulerConfig, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LearnerEventsTable extends LearnerEvents
    with TableInfo<$LearnerEventsTable, LearnerEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnerEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atUtcUsMeta = const VerificationMeta(
    'atUtcUs',
  );
  @override
  late final GeneratedColumn<int> atUtcUs = GeneratedColumn<int>(
    'at_utc_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sequence,
    eventId,
    sessionId,
    cardId,
    atUtcUs,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learner_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearnerEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('at_utc_us')) {
      context.handle(
        _atUtcUsMeta,
        atUtcUs.isAcceptableOrUnknown(data['at_utc_us']!, _atUtcUsMeta),
      );
    } else if (isInserting) {
      context.missing(_atUtcUsMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sequence};
  @override
  LearnerEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearnerEvent(
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      atUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_utc_us'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $LearnerEventsTable createAlias(String alias) {
    return $LearnerEventsTable(attachedDatabase, alias);
  }
}

class LearnerEvent extends DataClass implements Insertable<LearnerEvent> {
  final int sequence;
  final String eventId;
  final String sessionId;
  final String cardId;
  final int atUtcUs;
  final String payload;
  const LearnerEvent({
    required this.sequence,
    required this.eventId,
    required this.sessionId,
    required this.cardId,
    required this.atUtcUs,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sequence'] = Variable<int>(sequence);
    map['event_id'] = Variable<String>(eventId);
    map['session_id'] = Variable<String>(sessionId);
    map['card_id'] = Variable<String>(cardId);
    map['at_utc_us'] = Variable<int>(atUtcUs);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  LearnerEventsCompanion toCompanion(bool nullToAbsent) {
    return LearnerEventsCompanion(
      sequence: Value(sequence),
      eventId: Value(eventId),
      sessionId: Value(sessionId),
      cardId: Value(cardId),
      atUtcUs: Value(atUtcUs),
      payload: Value(payload),
    );
  }

  factory LearnerEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearnerEvent(
      sequence: serializer.fromJson<int>(json['sequence']),
      eventId: serializer.fromJson<String>(json['eventId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      cardId: serializer.fromJson<String>(json['cardId']),
      atUtcUs: serializer.fromJson<int>(json['atUtcUs']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sequence': serializer.toJson<int>(sequence),
      'eventId': serializer.toJson<String>(eventId),
      'sessionId': serializer.toJson<String>(sessionId),
      'cardId': serializer.toJson<String>(cardId),
      'atUtcUs': serializer.toJson<int>(atUtcUs),
      'payload': serializer.toJson<String>(payload),
    };
  }

  LearnerEvent copyWith({
    int? sequence,
    String? eventId,
    String? sessionId,
    String? cardId,
    int? atUtcUs,
    String? payload,
  }) => LearnerEvent(
    sequence: sequence ?? this.sequence,
    eventId: eventId ?? this.eventId,
    sessionId: sessionId ?? this.sessionId,
    cardId: cardId ?? this.cardId,
    atUtcUs: atUtcUs ?? this.atUtcUs,
    payload: payload ?? this.payload,
  );
  LearnerEvent copyWithCompanion(LearnerEventsCompanion data) {
    return LearnerEvent(
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      atUtcUs: data.atUtcUs.present ? data.atUtcUs.value : this.atUtcUs,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearnerEvent(')
          ..write('sequence: $sequence, ')
          ..write('eventId: $eventId, ')
          ..write('sessionId: $sessionId, ')
          ..write('cardId: $cardId, ')
          ..write('atUtcUs: $atUtcUs, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(sequence, eventId, sessionId, cardId, atUtcUs, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearnerEvent &&
          other.sequence == this.sequence &&
          other.eventId == this.eventId &&
          other.sessionId == this.sessionId &&
          other.cardId == this.cardId &&
          other.atUtcUs == this.atUtcUs &&
          other.payload == this.payload);
}

class LearnerEventsCompanion extends UpdateCompanion<LearnerEvent> {
  final Value<int> sequence;
  final Value<String> eventId;
  final Value<String> sessionId;
  final Value<String> cardId;
  final Value<int> atUtcUs;
  final Value<String> payload;
  const LearnerEventsCompanion({
    this.sequence = const Value.absent(),
    this.eventId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.atUtcUs = const Value.absent(),
    this.payload = const Value.absent(),
  });
  LearnerEventsCompanion.insert({
    this.sequence = const Value.absent(),
    required String eventId,
    required String sessionId,
    required String cardId,
    required int atUtcUs,
    required String payload,
  }) : eventId = Value(eventId),
       sessionId = Value(sessionId),
       cardId = Value(cardId),
       atUtcUs = Value(atUtcUs),
       payload = Value(payload);
  static Insertable<LearnerEvent> custom({
    Expression<int>? sequence,
    Expression<String>? eventId,
    Expression<String>? sessionId,
    Expression<String>? cardId,
    Expression<int>? atUtcUs,
    Expression<String>? payload,
  }) {
    return RawValuesInsertable({
      if (sequence != null) 'sequence': sequence,
      if (eventId != null) 'event_id': eventId,
      if (sessionId != null) 'session_id': sessionId,
      if (cardId != null) 'card_id': cardId,
      if (atUtcUs != null) 'at_utc_us': atUtcUs,
      if (payload != null) 'payload': payload,
    });
  }

  LearnerEventsCompanion copyWith({
    Value<int>? sequence,
    Value<String>? eventId,
    Value<String>? sessionId,
    Value<String>? cardId,
    Value<int>? atUtcUs,
    Value<String>? payload,
  }) {
    return LearnerEventsCompanion(
      sequence: sequence ?? this.sequence,
      eventId: eventId ?? this.eventId,
      sessionId: sessionId ?? this.sessionId,
      cardId: cardId ?? this.cardId,
      atUtcUs: atUtcUs ?? this.atUtcUs,
      payload: payload ?? this.payload,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (atUtcUs.present) {
      map['at_utc_us'] = Variable<int>(atUtcUs.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnerEventsCompanion(')
          ..write('sequence: $sequence, ')
          ..write('eventId: $eventId, ')
          ..write('sessionId: $sessionId, ')
          ..write('cardId: $cardId, ')
          ..write('atUtcUs: $atUtcUs, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }
}

class $LearnerSessionsTable extends LearnerSessions
    with TableInfo<$LearnerSessionsTable, LearnerSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnerSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<int> cursor = GeneratedColumn<int>(
    'cursor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcUsMeta = const VerificationMeta(
    'updatedAtUtcUs',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtcUs = GeneratedColumn<int>(
    'updated_at_utc_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastEventIdMeta = const VerificationMeta(
    'lastEventId',
  );
  @override
  late final GeneratedColumn<String> lastEventId = GeneratedColumn<String>(
    'last_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    cursor,
    updatedAtUtcUs,
    lastEventId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learner_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearnerSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    } else if (isInserting) {
      context.missing(_cursorMeta);
    }
    if (data.containsKey('updated_at_utc_us')) {
      context.handle(
        _updatedAtUtcUsMeta,
        updatedAtUtcUs.isAcceptableOrUnknown(
          data['updated_at_utc_us']!,
          _updatedAtUtcUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcUsMeta);
    }
    if (data.containsKey('last_event_id')) {
      context.handle(
        _lastEventIdMeta,
        lastEventId.isAcceptableOrUnknown(
          data['last_event_id']!,
          _lastEventIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  LearnerSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearnerSession(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor'],
      )!,
      updatedAtUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc_us'],
      )!,
      lastEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_event_id'],
      ),
    );
  }

  @override
  $LearnerSessionsTable createAlias(String alias) {
    return $LearnerSessionsTable(attachedDatabase, alias);
  }
}

class LearnerSession extends DataClass implements Insertable<LearnerSession> {
  final String sessionId;
  final int cursor;
  final int updatedAtUtcUs;
  final String? lastEventId;
  const LearnerSession({
    required this.sessionId,
    required this.cursor,
    required this.updatedAtUtcUs,
    this.lastEventId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['cursor'] = Variable<int>(cursor);
    map['updated_at_utc_us'] = Variable<int>(updatedAtUtcUs);
    if (!nullToAbsent || lastEventId != null) {
      map['last_event_id'] = Variable<String>(lastEventId);
    }
    return map;
  }

  LearnerSessionsCompanion toCompanion(bool nullToAbsent) {
    return LearnerSessionsCompanion(
      sessionId: Value(sessionId),
      cursor: Value(cursor),
      updatedAtUtcUs: Value(updatedAtUtcUs),
      lastEventId: lastEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastEventId),
    );
  }

  factory LearnerSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearnerSession(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      cursor: serializer.fromJson<int>(json['cursor']),
      updatedAtUtcUs: serializer.fromJson<int>(json['updatedAtUtcUs']),
      lastEventId: serializer.fromJson<String?>(json['lastEventId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'cursor': serializer.toJson<int>(cursor),
      'updatedAtUtcUs': serializer.toJson<int>(updatedAtUtcUs),
      'lastEventId': serializer.toJson<String?>(lastEventId),
    };
  }

  LearnerSession copyWith({
    String? sessionId,
    int? cursor,
    int? updatedAtUtcUs,
    Value<String?> lastEventId = const Value.absent(),
  }) => LearnerSession(
    sessionId: sessionId ?? this.sessionId,
    cursor: cursor ?? this.cursor,
    updatedAtUtcUs: updatedAtUtcUs ?? this.updatedAtUtcUs,
    lastEventId: lastEventId.present ? lastEventId.value : this.lastEventId,
  );
  LearnerSession copyWithCompanion(LearnerSessionsCompanion data) {
    return LearnerSession(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      updatedAtUtcUs: data.updatedAtUtcUs.present
          ? data.updatedAtUtcUs.value
          : this.updatedAtUtcUs,
      lastEventId: data.lastEventId.present
          ? data.lastEventId.value
          : this.lastEventId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearnerSession(')
          ..write('sessionId: $sessionId, ')
          ..write('cursor: $cursor, ')
          ..write('updatedAtUtcUs: $updatedAtUtcUs, ')
          ..write('lastEventId: $lastEventId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(sessionId, cursor, updatedAtUtcUs, lastEventId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearnerSession &&
          other.sessionId == this.sessionId &&
          other.cursor == this.cursor &&
          other.updatedAtUtcUs == this.updatedAtUtcUs &&
          other.lastEventId == this.lastEventId);
}

class LearnerSessionsCompanion extends UpdateCompanion<LearnerSession> {
  final Value<String> sessionId;
  final Value<int> cursor;
  final Value<int> updatedAtUtcUs;
  final Value<String?> lastEventId;
  final Value<int> rowid;
  const LearnerSessionsCompanion({
    this.sessionId = const Value.absent(),
    this.cursor = const Value.absent(),
    this.updatedAtUtcUs = const Value.absent(),
    this.lastEventId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearnerSessionsCompanion.insert({
    required String sessionId,
    required int cursor,
    required int updatedAtUtcUs,
    this.lastEventId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       cursor = Value(cursor),
       updatedAtUtcUs = Value(updatedAtUtcUs);
  static Insertable<LearnerSession> custom({
    Expression<String>? sessionId,
    Expression<int>? cursor,
    Expression<int>? updatedAtUtcUs,
    Expression<String>? lastEventId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (cursor != null) 'cursor': cursor,
      if (updatedAtUtcUs != null) 'updated_at_utc_us': updatedAtUtcUs,
      if (lastEventId != null) 'last_event_id': lastEventId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearnerSessionsCompanion copyWith({
    Value<String>? sessionId,
    Value<int>? cursor,
    Value<int>? updatedAtUtcUs,
    Value<String?>? lastEventId,
    Value<int>? rowid,
  }) {
    return LearnerSessionsCompanion(
      sessionId: sessionId ?? this.sessionId,
      cursor: cursor ?? this.cursor,
      updatedAtUtcUs: updatedAtUtcUs ?? this.updatedAtUtcUs,
      lastEventId: lastEventId ?? this.lastEventId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<int>(cursor.value);
    }
    if (updatedAtUtcUs.present) {
      map['updated_at_utc_us'] = Variable<int>(updatedAtUtcUs.value);
    }
    if (lastEventId.present) {
      map['last_event_id'] = Variable<String>(lastEventId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnerSessionsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('cursor: $cursor, ')
          ..write('updatedAtUtcUs: $updatedAtUtcUs, ')
          ..write('lastEventId: $lastEventId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamSimulationsTable extends ExamSimulations
    with TableInfo<$ExamSimulationsTable, ExamSimulation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamSimulationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('official_sim'),
  );
  static const VerificationMeta _completedAtUtcUsMeta = const VerificationMeta(
    'completedAtUtcUs',
  );
  @override
  late final GeneratedColumn<int> completedAtUtcUs = GeneratedColumn<int>(
    'completed_at_utc_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalQuestionsMeta = const VerificationMeta(
    'totalQuestions',
  );
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
    'total_questions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<int> correct = GeneratedColumn<int>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wrongMeta = const VerificationMeta('wrong');
  @override
  late final GeneratedColumn<int> wrong = GeneratedColumn<int>(
    'wrong',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unansweredMeta = const VerificationMeta(
    'unanswered',
  );
  @override
  late final GeneratedColumn<int> unanswered = GeneratedColumn<int>(
    'unanswered',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorsMeta = const VerificationMeta('errors');
  @override
  late final GeneratedColumn<int> errors = GeneratedColumn<int>(
    'errors',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passedMeta = const VerificationMeta('passed');
  @override
  late final GeneratedColumn<bool> passed = GeneratedColumn<bool>(
    'passed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("passed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _wrongQuestionIdsJsonMeta =
      const VerificationMeta('wrongQuestionIdsJson');
  @override
  late final GeneratedColumn<String> wrongQuestionIdsJson =
      GeneratedColumn<String>(
        'wrong_question_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _unansweredQuestionIdsJsonMeta =
      const VerificationMeta('unansweredQuestionIdsJson');
  @override
  late final GeneratedColumn<String> unansweredQuestionIdsJson =
      GeneratedColumn<String>(
        'unanswered_question_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    completedAtUtcUs,
    durationSeconds,
    totalQuestions,
    correct,
    wrong,
    unanswered,
    errors,
    passed,
    wrongQuestionIdsJson,
    unansweredQuestionIdsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_simulations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamSimulation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('completed_at_utc_us')) {
      context.handle(
        _completedAtUtcUsMeta,
        completedAtUtcUs.isAcceptableOrUnknown(
          data['completed_at_utc_us']!,
          _completedAtUtcUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtUtcUsMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('total_questions')) {
      context.handle(
        _totalQuestionsMeta,
        totalQuestions.isAcceptableOrUnknown(
          data['total_questions']!,
          _totalQuestionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalQuestionsMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('wrong')) {
      context.handle(
        _wrongMeta,
        wrong.isAcceptableOrUnknown(data['wrong']!, _wrongMeta),
      );
    } else if (isInserting) {
      context.missing(_wrongMeta);
    }
    if (data.containsKey('unanswered')) {
      context.handle(
        _unansweredMeta,
        unanswered.isAcceptableOrUnknown(data['unanswered']!, _unansweredMeta),
      );
    } else if (isInserting) {
      context.missing(_unansweredMeta);
    }
    if (data.containsKey('errors')) {
      context.handle(
        _errorsMeta,
        errors.isAcceptableOrUnknown(data['errors']!, _errorsMeta),
      );
    } else if (isInserting) {
      context.missing(_errorsMeta);
    }
    if (data.containsKey('passed')) {
      context.handle(
        _passedMeta,
        passed.isAcceptableOrUnknown(data['passed']!, _passedMeta),
      );
    } else if (isInserting) {
      context.missing(_passedMeta);
    }
    if (data.containsKey('wrong_question_ids_json')) {
      context.handle(
        _wrongQuestionIdsJsonMeta,
        wrongQuestionIdsJson.isAcceptableOrUnknown(
          data['wrong_question_ids_json']!,
          _wrongQuestionIdsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wrongQuestionIdsJsonMeta);
    }
    if (data.containsKey('unanswered_question_ids_json')) {
      context.handle(
        _unansweredQuestionIdsJsonMeta,
        unansweredQuestionIdsJson.isAcceptableOrUnknown(
          data['unanswered_question_ids_json']!,
          _unansweredQuestionIdsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamSimulation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamSimulation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      completedAtUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_utc_us'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      totalQuestions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_questions'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct'],
      )!,
      wrong: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong'],
      )!,
      unanswered: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unanswered'],
      )!,
      errors: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}errors'],
      )!,
      passed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}passed'],
      )!,
      wrongQuestionIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wrong_question_ids_json'],
      )!,
      unansweredQuestionIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unanswered_question_ids_json'],
      )!,
    );
  }

  @override
  $ExamSimulationsTable createAlias(String alias) {
    return $ExamSimulationsTable(attachedDatabase, alias);
  }
}

class ExamSimulation extends DataClass implements Insertable<ExamSimulation> {
  final int id;
  final String kind;
  final int completedAtUtcUs;
  final int durationSeconds;
  final int totalQuestions;
  final int correct;
  final int wrong;
  final int unanswered;
  final int errors;
  final bool passed;
  final String wrongQuestionIdsJson;
  final String unansweredQuestionIdsJson;
  const ExamSimulation({
    required this.id,
    required this.kind,
    required this.completedAtUtcUs,
    required this.durationSeconds,
    required this.totalQuestions,
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.errors,
    required this.passed,
    required this.wrongQuestionIdsJson,
    required this.unansweredQuestionIdsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['completed_at_utc_us'] = Variable<int>(completedAtUtcUs);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['total_questions'] = Variable<int>(totalQuestions);
    map['correct'] = Variable<int>(correct);
    map['wrong'] = Variable<int>(wrong);
    map['unanswered'] = Variable<int>(unanswered);
    map['errors'] = Variable<int>(errors);
    map['passed'] = Variable<bool>(passed);
    map['wrong_question_ids_json'] = Variable<String>(wrongQuestionIdsJson);
    map['unanswered_question_ids_json'] = Variable<String>(
      unansweredQuestionIdsJson,
    );
    return map;
  }

  ExamSimulationsCompanion toCompanion(bool nullToAbsent) {
    return ExamSimulationsCompanion(
      id: Value(id),
      kind: Value(kind),
      completedAtUtcUs: Value(completedAtUtcUs),
      durationSeconds: Value(durationSeconds),
      totalQuestions: Value(totalQuestions),
      correct: Value(correct),
      wrong: Value(wrong),
      unanswered: Value(unanswered),
      errors: Value(errors),
      passed: Value(passed),
      wrongQuestionIdsJson: Value(wrongQuestionIdsJson),
      unansweredQuestionIdsJson: Value(unansweredQuestionIdsJson),
    );
  }

  factory ExamSimulation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamSimulation(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      completedAtUtcUs: serializer.fromJson<int>(json['completedAtUtcUs']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
      correct: serializer.fromJson<int>(json['correct']),
      wrong: serializer.fromJson<int>(json['wrong']),
      unanswered: serializer.fromJson<int>(json['unanswered']),
      errors: serializer.fromJson<int>(json['errors']),
      passed: serializer.fromJson<bool>(json['passed']),
      wrongQuestionIdsJson: serializer.fromJson<String>(
        json['wrongQuestionIdsJson'],
      ),
      unansweredQuestionIdsJson: serializer.fromJson<String>(
        json['unansweredQuestionIdsJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'completedAtUtcUs': serializer.toJson<int>(completedAtUtcUs),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
      'correct': serializer.toJson<int>(correct),
      'wrong': serializer.toJson<int>(wrong),
      'unanswered': serializer.toJson<int>(unanswered),
      'errors': serializer.toJson<int>(errors),
      'passed': serializer.toJson<bool>(passed),
      'wrongQuestionIdsJson': serializer.toJson<String>(wrongQuestionIdsJson),
      'unansweredQuestionIdsJson': serializer.toJson<String>(
        unansweredQuestionIdsJson,
      ),
    };
  }

  ExamSimulation copyWith({
    int? id,
    String? kind,
    int? completedAtUtcUs,
    int? durationSeconds,
    int? totalQuestions,
    int? correct,
    int? wrong,
    int? unanswered,
    int? errors,
    bool? passed,
    String? wrongQuestionIdsJson,
    String? unansweredQuestionIdsJson,
  }) => ExamSimulation(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    completedAtUtcUs: completedAtUtcUs ?? this.completedAtUtcUs,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    totalQuestions: totalQuestions ?? this.totalQuestions,
    correct: correct ?? this.correct,
    wrong: wrong ?? this.wrong,
    unanswered: unanswered ?? this.unanswered,
    errors: errors ?? this.errors,
    passed: passed ?? this.passed,
    wrongQuestionIdsJson: wrongQuestionIdsJson ?? this.wrongQuestionIdsJson,
    unansweredQuestionIdsJson:
        unansweredQuestionIdsJson ?? this.unansweredQuestionIdsJson,
  );
  ExamSimulation copyWithCompanion(ExamSimulationsCompanion data) {
    return ExamSimulation(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      completedAtUtcUs: data.completedAtUtcUs.present
          ? data.completedAtUtcUs.value
          : this.completedAtUtcUs,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
      correct: data.correct.present ? data.correct.value : this.correct,
      wrong: data.wrong.present ? data.wrong.value : this.wrong,
      unanswered: data.unanswered.present
          ? data.unanswered.value
          : this.unanswered,
      errors: data.errors.present ? data.errors.value : this.errors,
      passed: data.passed.present ? data.passed.value : this.passed,
      wrongQuestionIdsJson: data.wrongQuestionIdsJson.present
          ? data.wrongQuestionIdsJson.value
          : this.wrongQuestionIdsJson,
      unansweredQuestionIdsJson: data.unansweredQuestionIdsJson.present
          ? data.unansweredQuestionIdsJson.value
          : this.unansweredQuestionIdsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamSimulation(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('completedAtUtcUs: $completedAtUtcUs, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('correct: $correct, ')
          ..write('wrong: $wrong, ')
          ..write('unanswered: $unanswered, ')
          ..write('errors: $errors, ')
          ..write('passed: $passed, ')
          ..write('wrongQuestionIdsJson: $wrongQuestionIdsJson, ')
          ..write('unansweredQuestionIdsJson: $unansweredQuestionIdsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    completedAtUtcUs,
    durationSeconds,
    totalQuestions,
    correct,
    wrong,
    unanswered,
    errors,
    passed,
    wrongQuestionIdsJson,
    unansweredQuestionIdsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamSimulation &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.completedAtUtcUs == this.completedAtUtcUs &&
          other.durationSeconds == this.durationSeconds &&
          other.totalQuestions == this.totalQuestions &&
          other.correct == this.correct &&
          other.wrong == this.wrong &&
          other.unanswered == this.unanswered &&
          other.errors == this.errors &&
          other.passed == this.passed &&
          other.wrongQuestionIdsJson == this.wrongQuestionIdsJson &&
          other.unansweredQuestionIdsJson == this.unansweredQuestionIdsJson);
}

class ExamSimulationsCompanion extends UpdateCompanion<ExamSimulation> {
  final Value<int> id;
  final Value<String> kind;
  final Value<int> completedAtUtcUs;
  final Value<int> durationSeconds;
  final Value<int> totalQuestions;
  final Value<int> correct;
  final Value<int> wrong;
  final Value<int> unanswered;
  final Value<int> errors;
  final Value<bool> passed;
  final Value<String> wrongQuestionIdsJson;
  final Value<String> unansweredQuestionIdsJson;
  const ExamSimulationsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.completedAtUtcUs = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.correct = const Value.absent(),
    this.wrong = const Value.absent(),
    this.unanswered = const Value.absent(),
    this.errors = const Value.absent(),
    this.passed = const Value.absent(),
    this.wrongQuestionIdsJson = const Value.absent(),
    this.unansweredQuestionIdsJson = const Value.absent(),
  });
  ExamSimulationsCompanion.insert({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    required int completedAtUtcUs,
    required int durationSeconds,
    required int totalQuestions,
    required int correct,
    required int wrong,
    required int unanswered,
    required int errors,
    required bool passed,
    required String wrongQuestionIdsJson,
    this.unansweredQuestionIdsJson = const Value.absent(),
  }) : completedAtUtcUs = Value(completedAtUtcUs),
       durationSeconds = Value(durationSeconds),
       totalQuestions = Value(totalQuestions),
       correct = Value(correct),
       wrong = Value(wrong),
       unanswered = Value(unanswered),
       errors = Value(errors),
       passed = Value(passed),
       wrongQuestionIdsJson = Value(wrongQuestionIdsJson);
  static Insertable<ExamSimulation> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? completedAtUtcUs,
    Expression<int>? durationSeconds,
    Expression<int>? totalQuestions,
    Expression<int>? correct,
    Expression<int>? wrong,
    Expression<int>? unanswered,
    Expression<int>? errors,
    Expression<bool>? passed,
    Expression<String>? wrongQuestionIdsJson,
    Expression<String>? unansweredQuestionIdsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (completedAtUtcUs != null) 'completed_at_utc_us': completedAtUtcUs,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (totalQuestions != null) 'total_questions': totalQuestions,
      if (correct != null) 'correct': correct,
      if (wrong != null) 'wrong': wrong,
      if (unanswered != null) 'unanswered': unanswered,
      if (errors != null) 'errors': errors,
      if (passed != null) 'passed': passed,
      if (wrongQuestionIdsJson != null)
        'wrong_question_ids_json': wrongQuestionIdsJson,
      if (unansweredQuestionIdsJson != null)
        'unanswered_question_ids_json': unansweredQuestionIdsJson,
    });
  }

  ExamSimulationsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<int>? completedAtUtcUs,
    Value<int>? durationSeconds,
    Value<int>? totalQuestions,
    Value<int>? correct,
    Value<int>? wrong,
    Value<int>? unanswered,
    Value<int>? errors,
    Value<bool>? passed,
    Value<String>? wrongQuestionIdsJson,
    Value<String>? unansweredQuestionIdsJson,
  }) {
    return ExamSimulationsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      completedAtUtcUs: completedAtUtcUs ?? this.completedAtUtcUs,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      correct: correct ?? this.correct,
      wrong: wrong ?? this.wrong,
      unanswered: unanswered ?? this.unanswered,
      errors: errors ?? this.errors,
      passed: passed ?? this.passed,
      wrongQuestionIdsJson: wrongQuestionIdsJson ?? this.wrongQuestionIdsJson,
      unansweredQuestionIdsJson:
          unansweredQuestionIdsJson ?? this.unansweredQuestionIdsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (completedAtUtcUs.present) {
      map['completed_at_utc_us'] = Variable<int>(completedAtUtcUs.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    if (correct.present) {
      map['correct'] = Variable<int>(correct.value);
    }
    if (wrong.present) {
      map['wrong'] = Variable<int>(wrong.value);
    }
    if (unanswered.present) {
      map['unanswered'] = Variable<int>(unanswered.value);
    }
    if (errors.present) {
      map['errors'] = Variable<int>(errors.value);
    }
    if (passed.present) {
      map['passed'] = Variable<bool>(passed.value);
    }
    if (wrongQuestionIdsJson.present) {
      map['wrong_question_ids_json'] = Variable<String>(
        wrongQuestionIdsJson.value,
      );
    }
    if (unansweredQuestionIdsJson.present) {
      map['unanswered_question_ids_json'] = Variable<String>(
        unansweredQuestionIdsJson.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamSimulationsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('completedAtUtcUs: $completedAtUtcUs, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('correct: $correct, ')
          ..write('wrong: $wrong, ')
          ..write('unanswered: $unanswered, ')
          ..write('errors: $errors, ')
          ..write('passed: $passed, ')
          ..write('wrongQuestionIdsJson: $wrongQuestionIdsJson, ')
          ..write('unansweredQuestionIdsJson: $unansweredQuestionIdsJson')
          ..write(')'))
        .toString();
  }
}

class $ChapterPracticeSessionsTable extends ChapterPracticeSessions
    with TableInfo<$ChapterPracticeSessionsTable, ChapterPracticeSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterPracticeSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtUtcUsMeta = const VerificationMeta(
    'completedAtUtcUs',
  );
  @override
  late final GeneratedColumn<int> completedAtUtcUs = GeneratedColumn<int>(
    'completed_at_utc_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answeredMeta = const VerificationMeta(
    'answered',
  );
  @override
  late final GeneratedColumn<int> answered = GeneratedColumn<int>(
    'answered',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<int> correct = GeneratedColumn<int>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wrongMeta = const VerificationMeta('wrong');
  @override
  late final GeneratedColumn<int> wrong = GeneratedColumn<int>(
    'wrong',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chapterId,
    completedAtUtcUs,
    answered,
    correct,
    wrong,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_practice_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterPracticeSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('completed_at_utc_us')) {
      context.handle(
        _completedAtUtcUsMeta,
        completedAtUtcUs.isAcceptableOrUnknown(
          data['completed_at_utc_us']!,
          _completedAtUtcUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtUtcUsMeta);
    }
    if (data.containsKey('answered')) {
      context.handle(
        _answeredMeta,
        answered.isAcceptableOrUnknown(data['answered']!, _answeredMeta),
      );
    } else if (isInserting) {
      context.missing(_answeredMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('wrong')) {
      context.handle(
        _wrongMeta,
        wrong.isAcceptableOrUnknown(data['wrong']!, _wrongMeta),
      );
    } else if (isInserting) {
      context.missing(_wrongMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChapterPracticeSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterPracticeSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      completedAtUtcUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_utc_us'],
      )!,
      answered: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answered'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct'],
      )!,
      wrong: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong'],
      )!,
    );
  }

  @override
  $ChapterPracticeSessionsTable createAlias(String alias) {
    return $ChapterPracticeSessionsTable(attachedDatabase, alias);
  }
}

class ChapterPracticeSession extends DataClass
    implements Insertable<ChapterPracticeSession> {
  final int id;
  final String chapterId;
  final int completedAtUtcUs;
  final int answered;
  final int correct;
  final int wrong;
  const ChapterPracticeSession({
    required this.id,
    required this.chapterId,
    required this.completedAtUtcUs,
    required this.answered,
    required this.correct,
    required this.wrong,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chapter_id'] = Variable<String>(chapterId);
    map['completed_at_utc_us'] = Variable<int>(completedAtUtcUs);
    map['answered'] = Variable<int>(answered);
    map['correct'] = Variable<int>(correct);
    map['wrong'] = Variable<int>(wrong);
    return map;
  }

  ChapterPracticeSessionsCompanion toCompanion(bool nullToAbsent) {
    return ChapterPracticeSessionsCompanion(
      id: Value(id),
      chapterId: Value(chapterId),
      completedAtUtcUs: Value(completedAtUtcUs),
      answered: Value(answered),
      correct: Value(correct),
      wrong: Value(wrong),
    );
  }

  factory ChapterPracticeSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterPracticeSession(
      id: serializer.fromJson<int>(json['id']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      completedAtUtcUs: serializer.fromJson<int>(json['completedAtUtcUs']),
      answered: serializer.fromJson<int>(json['answered']),
      correct: serializer.fromJson<int>(json['correct']),
      wrong: serializer.fromJson<int>(json['wrong']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chapterId': serializer.toJson<String>(chapterId),
      'completedAtUtcUs': serializer.toJson<int>(completedAtUtcUs),
      'answered': serializer.toJson<int>(answered),
      'correct': serializer.toJson<int>(correct),
      'wrong': serializer.toJson<int>(wrong),
    };
  }

  ChapterPracticeSession copyWith({
    int? id,
    String? chapterId,
    int? completedAtUtcUs,
    int? answered,
    int? correct,
    int? wrong,
  }) => ChapterPracticeSession(
    id: id ?? this.id,
    chapterId: chapterId ?? this.chapterId,
    completedAtUtcUs: completedAtUtcUs ?? this.completedAtUtcUs,
    answered: answered ?? this.answered,
    correct: correct ?? this.correct,
    wrong: wrong ?? this.wrong,
  );
  ChapterPracticeSession copyWithCompanion(
    ChapterPracticeSessionsCompanion data,
  ) {
    return ChapterPracticeSession(
      id: data.id.present ? data.id.value : this.id,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      completedAtUtcUs: data.completedAtUtcUs.present
          ? data.completedAtUtcUs.value
          : this.completedAtUtcUs,
      answered: data.answered.present ? data.answered.value : this.answered,
      correct: data.correct.present ? data.correct.value : this.correct,
      wrong: data.wrong.present ? data.wrong.value : this.wrong,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterPracticeSession(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('completedAtUtcUs: $completedAtUtcUs, ')
          ..write('answered: $answered, ')
          ..write('correct: $correct, ')
          ..write('wrong: $wrong')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, chapterId, completedAtUtcUs, answered, correct, wrong);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterPracticeSession &&
          other.id == this.id &&
          other.chapterId == this.chapterId &&
          other.completedAtUtcUs == this.completedAtUtcUs &&
          other.answered == this.answered &&
          other.correct == this.correct &&
          other.wrong == this.wrong);
}

class ChapterPracticeSessionsCompanion
    extends UpdateCompanion<ChapterPracticeSession> {
  final Value<int> id;
  final Value<String> chapterId;
  final Value<int> completedAtUtcUs;
  final Value<int> answered;
  final Value<int> correct;
  final Value<int> wrong;
  const ChapterPracticeSessionsCompanion({
    this.id = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.completedAtUtcUs = const Value.absent(),
    this.answered = const Value.absent(),
    this.correct = const Value.absent(),
    this.wrong = const Value.absent(),
  });
  ChapterPracticeSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String chapterId,
    required int completedAtUtcUs,
    required int answered,
    required int correct,
    required int wrong,
  }) : chapterId = Value(chapterId),
       completedAtUtcUs = Value(completedAtUtcUs),
       answered = Value(answered),
       correct = Value(correct),
       wrong = Value(wrong);
  static Insertable<ChapterPracticeSession> custom({
    Expression<int>? id,
    Expression<String>? chapterId,
    Expression<int>? completedAtUtcUs,
    Expression<int>? answered,
    Expression<int>? correct,
    Expression<int>? wrong,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chapterId != null) 'chapter_id': chapterId,
      if (completedAtUtcUs != null) 'completed_at_utc_us': completedAtUtcUs,
      if (answered != null) 'answered': answered,
      if (correct != null) 'correct': correct,
      if (wrong != null) 'wrong': wrong,
    });
  }

  ChapterPracticeSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? chapterId,
    Value<int>? completedAtUtcUs,
    Value<int>? answered,
    Value<int>? correct,
    Value<int>? wrong,
  }) {
    return ChapterPracticeSessionsCompanion(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      completedAtUtcUs: completedAtUtcUs ?? this.completedAtUtcUs,
      answered: answered ?? this.answered,
      correct: correct ?? this.correct,
      wrong: wrong ?? this.wrong,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (completedAtUtcUs.present) {
      map['completed_at_utc_us'] = Variable<int>(completedAtUtcUs.value);
    }
    if (answered.present) {
      map['answered'] = Variable<int>(answered.value);
    }
    if (correct.present) {
      map['correct'] = Variable<int>(correct.value);
    }
    if (wrong.present) {
      map['wrong'] = Variable<int>(wrong.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterPracticeSessionsCompanion(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('completedAtUtcUs: $completedAtUtcUs, ')
          ..write('answered: $answered, ')
          ..write('correct: $correct, ')
          ..write('wrong: $wrong')
          ..write(')'))
        .toString();
  }
}

abstract class _$LearnerDatabase extends GeneratedDatabase {
  _$LearnerDatabase(QueryExecutor e) : super(e);
  $LearnerDatabaseManager get managers => $LearnerDatabaseManager(this);
  late final $LearnerCardsTable learnerCards = $LearnerCardsTable(this);
  late final $LearnerEventsTable learnerEvents = $LearnerEventsTable(this);
  late final $LearnerSessionsTable learnerSessions = $LearnerSessionsTable(
    this,
  );
  late final $ExamSimulationsTable examSimulations = $ExamSimulationsTable(
    this,
  );
  late final $ChapterPracticeSessionsTable chapterPracticeSessions =
      $ChapterPracticeSessionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    learnerCards,
    learnerEvents,
    learnerSessions,
    examSimulations,
    chapterPracticeSessions,
  ];
}

typedef $$LearnerCardsTableCreateCompanionBuilder =
    LearnerCardsCompanion Function({
      required String cardId,
      required String status,
      Value<double?> stability,
      Value<double?> difficulty,
      Value<int?> step,
      Value<int?> dueUtcUs,
      Value<int?> lastReviewUtcUs,
      required int reps,
      required int lapses,
      required String schedulerConfig,
      Value<int> rowid,
    });
typedef $$LearnerCardsTableUpdateCompanionBuilder =
    LearnerCardsCompanion Function({
      Value<String> cardId,
      Value<String> status,
      Value<double?> stability,
      Value<double?> difficulty,
      Value<int?> step,
      Value<int?> dueUtcUs,
      Value<int?> lastReviewUtcUs,
      Value<int> reps,
      Value<int> lapses,
      Value<String> schedulerConfig,
      Value<int> rowid,
    });

class $$LearnerCardsTableFilterComposer
    extends Composer<_$LearnerDatabase, $LearnerCardsTable> {
  $$LearnerCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueUtcUs => $composableBuilder(
    column: $table.dueUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReviewUtcUs => $composableBuilder(
    column: $table.lastReviewUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schedulerConfig => $composableBuilder(
    column: $table.schedulerConfig,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearnerCardsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $LearnerCardsTable> {
  $$LearnerCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueUtcUs => $composableBuilder(
    column: $table.dueUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewUtcUs => $composableBuilder(
    column: $table.lastReviewUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schedulerConfig => $composableBuilder(
    column: $table.schedulerConfig,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnerCardsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $LearnerCardsTable> {
  $$LearnerCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<int> get dueUtcUs =>
      $composableBuilder(column: $table.dueUtcUs, builder: (column) => column);

  GeneratedColumn<int> get lastReviewUtcUs => $composableBuilder(
    column: $table.lastReviewUtcUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<String> get schedulerConfig => $composableBuilder(
    column: $table.schedulerConfig,
    builder: (column) => column,
  );
}

class $$LearnerCardsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $LearnerCardsTable,
          LearnerCard,
          $$LearnerCardsTableFilterComposer,
          $$LearnerCardsTableOrderingComposer,
          $$LearnerCardsTableAnnotationComposer,
          $$LearnerCardsTableCreateCompanionBuilder,
          $$LearnerCardsTableUpdateCompanionBuilder,
          (
            LearnerCard,
            BaseReferences<_$LearnerDatabase, $LearnerCardsTable, LearnerCard>,
          ),
          LearnerCard,
          PrefetchHooks Function()
        > {
  $$LearnerCardsTableTableManager(
    _$LearnerDatabase db,
    $LearnerCardsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnerCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnerCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearnerCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cardId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int?> step = const Value.absent(),
                Value<int?> dueUtcUs = const Value.absent(),
                Value<int?> lastReviewUtcUs = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<String> schedulerConfig = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnerCardsCompanion(
                cardId: cardId,
                status: status,
                stability: stability,
                difficulty: difficulty,
                step: step,
                dueUtcUs: dueUtcUs,
                lastReviewUtcUs: lastReviewUtcUs,
                reps: reps,
                lapses: lapses,
                schedulerConfig: schedulerConfig,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cardId,
                required String status,
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int?> step = const Value.absent(),
                Value<int?> dueUtcUs = const Value.absent(),
                Value<int?> lastReviewUtcUs = const Value.absent(),
                required int reps,
                required int lapses,
                required String schedulerConfig,
                Value<int> rowid = const Value.absent(),
              }) => LearnerCardsCompanion.insert(
                cardId: cardId,
                status: status,
                stability: stability,
                difficulty: difficulty,
                step: step,
                dueUtcUs: dueUtcUs,
                lastReviewUtcUs: lastReviewUtcUs,
                reps: reps,
                lapses: lapses,
                schedulerConfig: schedulerConfig,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnerCardsTable, LearnerCard>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $LearnerCardsTable,
                    LearnerCard
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LearnerCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $LearnerCardsTable,
      LearnerCard,
      $$LearnerCardsTableFilterComposer,
      $$LearnerCardsTableOrderingComposer,
      $$LearnerCardsTableAnnotationComposer,
      $$LearnerCardsTableCreateCompanionBuilder,
      $$LearnerCardsTableUpdateCompanionBuilder,
      (
        LearnerCard,
        BaseReferences<_$LearnerDatabase, $LearnerCardsTable, LearnerCard>,
      ),
      LearnerCard,
      PrefetchHooks Function()
    >;
typedef $$LearnerEventsTableCreateCompanionBuilder =
    LearnerEventsCompanion Function({
      Value<int> sequence,
      required String eventId,
      required String sessionId,
      required String cardId,
      required int atUtcUs,
      required String payload,
    });
typedef $$LearnerEventsTableUpdateCompanionBuilder =
    LearnerEventsCompanion Function({
      Value<int> sequence,
      Value<String> eventId,
      Value<String> sessionId,
      Value<String> cardId,
      Value<int> atUtcUs,
      Value<String> payload,
    });

class $$LearnerEventsTableFilterComposer
    extends Composer<_$LearnerDatabase, $LearnerEventsTable> {
  $$LearnerEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atUtcUs => $composableBuilder(
    column: $table.atUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearnerEventsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $LearnerEventsTable> {
  $$LearnerEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atUtcUs => $composableBuilder(
    column: $table.atUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnerEventsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $LearnerEventsTable> {
  $$LearnerEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<int> get atUtcUs =>
      $composableBuilder(column: $table.atUtcUs, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$LearnerEventsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $LearnerEventsTable,
          LearnerEvent,
          $$LearnerEventsTableFilterComposer,
          $$LearnerEventsTableOrderingComposer,
          $$LearnerEventsTableAnnotationComposer,
          $$LearnerEventsTableCreateCompanionBuilder,
          $$LearnerEventsTableUpdateCompanionBuilder,
          (
            LearnerEvent,
            BaseReferences<
              _$LearnerDatabase,
              $LearnerEventsTable,
              LearnerEvent
            >,
          ),
          LearnerEvent,
          PrefetchHooks Function()
        > {
  $$LearnerEventsTableTableManager(
    _$LearnerDatabase db,
    $LearnerEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnerEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnerEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearnerEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> sequence = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> cardId = const Value.absent(),
                Value<int> atUtcUs = const Value.absent(),
                Value<String> payload = const Value.absent(),
              }) => LearnerEventsCompanion(
                sequence: sequence,
                eventId: eventId,
                sessionId: sessionId,
                cardId: cardId,
                atUtcUs: atUtcUs,
                payload: payload,
              ),
          createCompanionCallback:
              ({
                Value<int> sequence = const Value.absent(),
                required String eventId,
                required String sessionId,
                required String cardId,
                required int atUtcUs,
                required String payload,
              }) => LearnerEventsCompanion.insert(
                sequence: sequence,
                eventId: eventId,
                sessionId: sessionId,
                cardId: cardId,
                atUtcUs: atUtcUs,
                payload: payload,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnerEventsTable, LearnerEvent>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $LearnerEventsTable,
                    LearnerEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LearnerEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $LearnerEventsTable,
      LearnerEvent,
      $$LearnerEventsTableFilterComposer,
      $$LearnerEventsTableOrderingComposer,
      $$LearnerEventsTableAnnotationComposer,
      $$LearnerEventsTableCreateCompanionBuilder,
      $$LearnerEventsTableUpdateCompanionBuilder,
      (
        LearnerEvent,
        BaseReferences<_$LearnerDatabase, $LearnerEventsTable, LearnerEvent>,
      ),
      LearnerEvent,
      PrefetchHooks Function()
    >;
typedef $$LearnerSessionsTableCreateCompanionBuilder =
    LearnerSessionsCompanion Function({
      required String sessionId,
      required int cursor,
      required int updatedAtUtcUs,
      Value<String?> lastEventId,
      Value<int> rowid,
    });
typedef $$LearnerSessionsTableUpdateCompanionBuilder =
    LearnerSessionsCompanion Function({
      Value<String> sessionId,
      Value<int> cursor,
      Value<int> updatedAtUtcUs,
      Value<String?> lastEventId,
      Value<int> rowid,
    });

class $$LearnerSessionsTableFilterComposer
    extends Composer<_$LearnerDatabase, $LearnerSessionsTable> {
  $$LearnerSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtcUs => $composableBuilder(
    column: $table.updatedAtUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastEventId => $composableBuilder(
    column: $table.lastEventId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearnerSessionsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $LearnerSessionsTable> {
  $$LearnerSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtcUs => $composableBuilder(
    column: $table.updatedAtUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastEventId => $composableBuilder(
    column: $table.lastEventId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnerSessionsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $LearnerSessionsTable> {
  $$LearnerSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<int> get updatedAtUtcUs => $composableBuilder(
    column: $table.updatedAtUtcUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastEventId => $composableBuilder(
    column: $table.lastEventId,
    builder: (column) => column,
  );
}

class $$LearnerSessionsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $LearnerSessionsTable,
          LearnerSession,
          $$LearnerSessionsTableFilterComposer,
          $$LearnerSessionsTableOrderingComposer,
          $$LearnerSessionsTableAnnotationComposer,
          $$LearnerSessionsTableCreateCompanionBuilder,
          $$LearnerSessionsTableUpdateCompanionBuilder,
          (
            LearnerSession,
            BaseReferences<
              _$LearnerDatabase,
              $LearnerSessionsTable,
              LearnerSession
            >,
          ),
          LearnerSession,
          PrefetchHooks Function()
        > {
  $$LearnerSessionsTableTableManager(
    _$LearnerDatabase db,
    $LearnerSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnerSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnerSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearnerSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<int> cursor = const Value.absent(),
                Value<int> updatedAtUtcUs = const Value.absent(),
                Value<String?> lastEventId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnerSessionsCompanion(
                sessionId: sessionId,
                cursor: cursor,
                updatedAtUtcUs: updatedAtUtcUs,
                lastEventId: lastEventId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required int cursor,
                required int updatedAtUtcUs,
                Value<String?> lastEventId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnerSessionsCompanion.insert(
                sessionId: sessionId,
                cursor: cursor,
                updatedAtUtcUs: updatedAtUtcUs,
                lastEventId: lastEventId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnerSessionsTable, LearnerSession>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $LearnerSessionsTable,
                    LearnerSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LearnerSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $LearnerSessionsTable,
      LearnerSession,
      $$LearnerSessionsTableFilterComposer,
      $$LearnerSessionsTableOrderingComposer,
      $$LearnerSessionsTableAnnotationComposer,
      $$LearnerSessionsTableCreateCompanionBuilder,
      $$LearnerSessionsTableUpdateCompanionBuilder,
      (
        LearnerSession,
        BaseReferences<
          _$LearnerDatabase,
          $LearnerSessionsTable,
          LearnerSession
        >,
      ),
      LearnerSession,
      PrefetchHooks Function()
    >;
typedef $$ExamSimulationsTableCreateCompanionBuilder =
    ExamSimulationsCompanion Function({
      Value<int> id,
      Value<String> kind,
      required int completedAtUtcUs,
      required int durationSeconds,
      required int totalQuestions,
      required int correct,
      required int wrong,
      required int unanswered,
      required int errors,
      required bool passed,
      required String wrongQuestionIdsJson,
      Value<String> unansweredQuestionIdsJson,
    });
typedef $$ExamSimulationsTableUpdateCompanionBuilder =
    ExamSimulationsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<int> completedAtUtcUs,
      Value<int> durationSeconds,
      Value<int> totalQuestions,
      Value<int> correct,
      Value<int> wrong,
      Value<int> unanswered,
      Value<int> errors,
      Value<bool> passed,
      Value<String> wrongQuestionIdsJson,
      Value<String> unansweredQuestionIdsJson,
    });

class $$ExamSimulationsTableFilterComposer
    extends Composer<_$LearnerDatabase, $ExamSimulationsTable> {
  $$ExamSimulationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtUtcUs => $composableBuilder(
    column: $table.completedAtUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unanswered => $composableBuilder(
    column: $table.unanswered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get errors => $composableBuilder(
    column: $table.errors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wrongQuestionIdsJson => $composableBuilder(
    column: $table.wrongQuestionIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unansweredQuestionIdsJson => $composableBuilder(
    column: $table.unansweredQuestionIdsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamSimulationsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $ExamSimulationsTable> {
  $$ExamSimulationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtUtcUs => $composableBuilder(
    column: $table.completedAtUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unanswered => $composableBuilder(
    column: $table.unanswered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get errors => $composableBuilder(
    column: $table.errors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wrongQuestionIdsJson => $composableBuilder(
    column: $table.wrongQuestionIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unansweredQuestionIdsJson => $composableBuilder(
    column: $table.unansweredQuestionIdsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamSimulationsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $ExamSimulationsTable> {
  $$ExamSimulationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get completedAtUtcUs => $composableBuilder(
    column: $table.completedAtUtcUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get wrong =>
      $composableBuilder(column: $table.wrong, builder: (column) => column);

  GeneratedColumn<int> get unanswered => $composableBuilder(
    column: $table.unanswered,
    builder: (column) => column,
  );

  GeneratedColumn<int> get errors =>
      $composableBuilder(column: $table.errors, builder: (column) => column);

  GeneratedColumn<bool> get passed =>
      $composableBuilder(column: $table.passed, builder: (column) => column);

  GeneratedColumn<String> get wrongQuestionIdsJson => $composableBuilder(
    column: $table.wrongQuestionIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unansweredQuestionIdsJson => $composableBuilder(
    column: $table.unansweredQuestionIdsJson,
    builder: (column) => column,
  );
}

class $$ExamSimulationsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $ExamSimulationsTable,
          ExamSimulation,
          $$ExamSimulationsTableFilterComposer,
          $$ExamSimulationsTableOrderingComposer,
          $$ExamSimulationsTableAnnotationComposer,
          $$ExamSimulationsTableCreateCompanionBuilder,
          $$ExamSimulationsTableUpdateCompanionBuilder,
          (
            ExamSimulation,
            BaseReferences<
              _$LearnerDatabase,
              $ExamSimulationsTable,
              ExamSimulation
            >,
          ),
          ExamSimulation,
          PrefetchHooks Function()
        > {
  $$ExamSimulationsTableTableManager(
    _$LearnerDatabase db,
    $ExamSimulationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamSimulationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamSimulationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamSimulationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> completedAtUtcUs = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<int> totalQuestions = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<int> wrong = const Value.absent(),
                Value<int> unanswered = const Value.absent(),
                Value<int> errors = const Value.absent(),
                Value<bool> passed = const Value.absent(),
                Value<String> wrongQuestionIdsJson = const Value.absent(),
                Value<String> unansweredQuestionIdsJson = const Value.absent(),
              }) => ExamSimulationsCompanion(
                id: id,
                kind: kind,
                completedAtUtcUs: completedAtUtcUs,
                durationSeconds: durationSeconds,
                totalQuestions: totalQuestions,
                correct: correct,
                wrong: wrong,
                unanswered: unanswered,
                errors: errors,
                passed: passed,
                wrongQuestionIdsJson: wrongQuestionIdsJson,
                unansweredQuestionIdsJson: unansweredQuestionIdsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                required int completedAtUtcUs,
                required int durationSeconds,
                required int totalQuestions,
                required int correct,
                required int wrong,
                required int unanswered,
                required int errors,
                required bool passed,
                required String wrongQuestionIdsJson,
                Value<String> unansweredQuestionIdsJson = const Value.absent(),
              }) => ExamSimulationsCompanion.insert(
                id: id,
                kind: kind,
                completedAtUtcUs: completedAtUtcUs,
                durationSeconds: durationSeconds,
                totalQuestions: totalQuestions,
                correct: correct,
                wrong: wrong,
                unanswered: unanswered,
                errors: errors,
                passed: passed,
                wrongQuestionIdsJson: wrongQuestionIdsJson,
                unansweredQuestionIdsJson: unansweredQuestionIdsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamSimulationsTable, ExamSimulation>(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $ExamSimulationsTable,
                    ExamSimulation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamSimulationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $ExamSimulationsTable,
      ExamSimulation,
      $$ExamSimulationsTableFilterComposer,
      $$ExamSimulationsTableOrderingComposer,
      $$ExamSimulationsTableAnnotationComposer,
      $$ExamSimulationsTableCreateCompanionBuilder,
      $$ExamSimulationsTableUpdateCompanionBuilder,
      (
        ExamSimulation,
        BaseReferences<
          _$LearnerDatabase,
          $ExamSimulationsTable,
          ExamSimulation
        >,
      ),
      ExamSimulation,
      PrefetchHooks Function()
    >;
typedef $$ChapterPracticeSessionsTableCreateCompanionBuilder =
    ChapterPracticeSessionsCompanion Function({
      Value<int> id,
      required String chapterId,
      required int completedAtUtcUs,
      required int answered,
      required int correct,
      required int wrong,
    });
typedef $$ChapterPracticeSessionsTableUpdateCompanionBuilder =
    ChapterPracticeSessionsCompanion Function({
      Value<int> id,
      Value<String> chapterId,
      Value<int> completedAtUtcUs,
      Value<int> answered,
      Value<int> correct,
      Value<int> wrong,
    });

class $$ChapterPracticeSessionsTableFilterComposer
    extends Composer<_$LearnerDatabase, $ChapterPracticeSessionsTable> {
  $$ChapterPracticeSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtUtcUs => $composableBuilder(
    column: $table.completedAtUtcUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answered => $composableBuilder(
    column: $table.answered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChapterPracticeSessionsTableOrderingComposer
    extends Composer<_$LearnerDatabase, $ChapterPracticeSessionsTable> {
  $$ChapterPracticeSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtUtcUs => $composableBuilder(
    column: $table.completedAtUtcUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answered => $composableBuilder(
    column: $table.answered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrong => $composableBuilder(
    column: $table.wrong,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChapterPracticeSessionsTableAnnotationComposer
    extends Composer<_$LearnerDatabase, $ChapterPracticeSessionsTable> {
  $$ChapterPracticeSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get completedAtUtcUs => $composableBuilder(
    column: $table.completedAtUtcUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get answered =>
      $composableBuilder(column: $table.answered, builder: (column) => column);

  GeneratedColumn<int> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get wrong =>
      $composableBuilder(column: $table.wrong, builder: (column) => column);
}

class $$ChapterPracticeSessionsTableTableManager
    extends
        RootTableManager<
          _$LearnerDatabase,
          $ChapterPracticeSessionsTable,
          ChapterPracticeSession,
          $$ChapterPracticeSessionsTableFilterComposer,
          $$ChapterPracticeSessionsTableOrderingComposer,
          $$ChapterPracticeSessionsTableAnnotationComposer,
          $$ChapterPracticeSessionsTableCreateCompanionBuilder,
          $$ChapterPracticeSessionsTableUpdateCompanionBuilder,
          (
            ChapterPracticeSession,
            BaseReferences<
              _$LearnerDatabase,
              $ChapterPracticeSessionsTable,
              ChapterPracticeSession
            >,
          ),
          ChapterPracticeSession,
          PrefetchHooks Function()
        > {
  $$ChapterPracticeSessionsTableTableManager(
    _$LearnerDatabase db,
    $ChapterPracticeSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterPracticeSessionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ChapterPracticeSessionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ChapterPracticeSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<int> completedAtUtcUs = const Value.absent(),
                Value<int> answered = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<int> wrong = const Value.absent(),
              }) => ChapterPracticeSessionsCompanion(
                id: id,
                chapterId: chapterId,
                completedAtUtcUs: completedAtUtcUs,
                answered: answered,
                correct: correct,
                wrong: wrong,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String chapterId,
                required int completedAtUtcUs,
                required int answered,
                required int correct,
                required int wrong,
              }) => ChapterPracticeSessionsCompanion.insert(
                id: id,
                chapterId: chapterId,
                completedAtUtcUs: completedAtUtcUs,
                answered: answered,
                correct: correct,
                wrong: wrong,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ChapterPracticeSessionsTable,
                    ChapterPracticeSession
                  >(table),
                  BaseReferences<
                    _$LearnerDatabase,
                    $ChapterPracticeSessionsTable,
                    ChapterPracticeSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChapterPracticeSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$LearnerDatabase,
      $ChapterPracticeSessionsTable,
      ChapterPracticeSession,
      $$ChapterPracticeSessionsTableFilterComposer,
      $$ChapterPracticeSessionsTableOrderingComposer,
      $$ChapterPracticeSessionsTableAnnotationComposer,
      $$ChapterPracticeSessionsTableCreateCompanionBuilder,
      $$ChapterPracticeSessionsTableUpdateCompanionBuilder,
      (
        ChapterPracticeSession,
        BaseReferences<
          _$LearnerDatabase,
          $ChapterPracticeSessionsTable,
          ChapterPracticeSession
        >,
      ),
      ChapterPracticeSession,
      PrefetchHooks Function()
    >;

class $LearnerDatabaseManager {
  final _$LearnerDatabase _db;
  $LearnerDatabaseManager(this._db);
  $$LearnerCardsTableTableManager get learnerCards =>
      $$LearnerCardsTableTableManager(_db, _db.learnerCards);
  $$LearnerEventsTableTableManager get learnerEvents =>
      $$LearnerEventsTableTableManager(_db, _db.learnerEvents);
  $$LearnerSessionsTableTableManager get learnerSessions =>
      $$LearnerSessionsTableTableManager(_db, _db.learnerSessions);
  $$ExamSimulationsTableTableManager get examSimulations =>
      $$ExamSimulationsTableTableManager(_db, _db.examSimulations);
  $$ChapterPracticeSessionsTableTableManager get chapterPracticeSessions =>
      $$ChapterPracticeSessionsTableTableManager(
        _db,
        _db.chapterPracticeSessions,
      );
}
