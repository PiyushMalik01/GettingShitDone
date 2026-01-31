// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TradesTable extends Trades with TableInfo<$TradesTable, Trade> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TradesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tradeDateMeta = const VerificationMeta(
    'tradeDate',
  );
  @override
  late final GeneratedColumn<DateTime> tradeDate = GeneratedColumn<DateTime>(
    'trade_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instrumentMeta = const VerificationMeta(
    'instrument',
  );
  @override
  late final GeneratedColumn<String> instrument = GeneratedColumn<String>(
    'instrument',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _marketMeta = const VerificationMeta('market');
  @override
  late final GeneratedColumn<String> market = GeneratedColumn<String>(
    'market',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryPriceMeta = const VerificationMeta(
    'entryPrice',
  );
  @override
  late final GeneratedColumn<double> entryPrice = GeneratedColumn<double>(
    'entry_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exitPriceMeta = const VerificationMeta(
    'exitPrice',
  );
  @override
  late final GeneratedColumn<double> exitPrice = GeneratedColumn<double>(
    'exit_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stopLossMeta = const VerificationMeta(
    'stopLoss',
  );
  @override
  late final GeneratedColumn<double> stopLoss = GeneratedColumn<double>(
    'stop_loss',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<double> target = GeneratedColumn<double>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pnlMeta = const VerificationMeta('pnl');
  @override
  late final GeneratedColumn<double> pnl = GeneratedColumn<double>(
    'pnl',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rMultipleMeta = const VerificationMeta(
    'rMultiple',
  );
  @override
  late final GeneratedColumn<double> rMultiple = GeneratedColumn<double>(
    'r_multiple',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feesMeta = const VerificationMeta('fees');
  @override
  late final GeneratedColumn<double> fees = GeneratedColumn<double>(
    'fees',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _percentGainMeta = const VerificationMeta(
    'percentGain',
  );
  @override
  late final GeneratedColumn<double> percentGain = GeneratedColumn<double>(
    'percent_gain',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _strategyMeta = const VerificationMeta(
    'strategy',
  );
  @override
  late final GeneratedColumn<String> strategy = GeneratedColumn<String>(
    'strategy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setupMeta = const VerificationMeta('setup');
  @override
  late final GeneratedColumn<String> setup = GeneratedColumn<String>(
    'setup',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeframeMeta = const VerificationMeta(
    'timeframe',
  );
  @override
  late final GeneratedColumn<String> timeframe = GeneratedColumn<String>(
    'timeframe',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionMeta = const VerificationMeta(
    'session',
  );
  @override
  late final GeneratedColumn<String> session = GeneratedColumn<String>(
    'session',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emotionBeforeMeta = const VerificationMeta(
    'emotionBefore',
  );
  @override
  late final GeneratedColumn<int> emotionBefore = GeneratedColumn<int>(
    'emotion_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emotionAfterMeta = const VerificationMeta(
    'emotionAfter',
  );
  @override
  late final GeneratedColumn<int> emotionAfter = GeneratedColumn<int>(
    'emotion_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<int> confidence = GeneratedColumn<int>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mistakesMeta = const VerificationMeta(
    'mistakes',
  );
  @override
  late final GeneratedColumn<String> mistakes = GeneratedColumn<String>(
    'mistakes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _screenshotsMeta = const VerificationMeta(
    'screenshots',
  );
  @override
  late final GeneratedColumn<String> screenshots = GeneratedColumn<String>(
    'screenshots',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isOpenMeta = const VerificationMeta('isOpen');
  @override
  late final GeneratedColumn<bool> isOpen = GeneratedColumn<bool>(
    'is_open',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_open" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncedToCloudMeta = const VerificationMeta(
    'syncedToCloud',
  );
  @override
  late final GeneratedColumn<bool> syncedToCloud = GeneratedColumn<bool>(
    'synced_to_cloud',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced_to_cloud" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tradeDate,
    instrument,
    market,
    direction,
    entryPrice,
    exitPrice,
    stopLoss,
    target,
    quantity,
    pnl,
    rMultiple,
    fees,
    percentGain,
    strategy,
    setup,
    timeframe,
    session,
    emotionBefore,
    emotionAfter,
    confidence,
    mistakes,
    notes,
    screenshots,
    isOpen,
    createdAt,
    updatedAt,
    syncedToCloud,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trades';
  @override
  VerificationContext validateIntegrity(
    Insertable<Trade> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('trade_date')) {
      context.handle(
        _tradeDateMeta,
        tradeDate.isAcceptableOrUnknown(data['trade_date']!, _tradeDateMeta),
      );
    } else if (isInserting) {
      context.missing(_tradeDateMeta);
    }
    if (data.containsKey('instrument')) {
      context.handle(
        _instrumentMeta,
        instrument.isAcceptableOrUnknown(data['instrument']!, _instrumentMeta),
      );
    } else if (isInserting) {
      context.missing(_instrumentMeta);
    }
    if (data.containsKey('market')) {
      context.handle(
        _marketMeta,
        market.isAcceptableOrUnknown(data['market']!, _marketMeta),
      );
    } else if (isInserting) {
      context.missing(_marketMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('entry_price')) {
      context.handle(
        _entryPriceMeta,
        entryPrice.isAcceptableOrUnknown(data['entry_price']!, _entryPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_entryPriceMeta);
    }
    if (data.containsKey('exit_price')) {
      context.handle(
        _exitPriceMeta,
        exitPrice.isAcceptableOrUnknown(data['exit_price']!, _exitPriceMeta),
      );
    }
    if (data.containsKey('stop_loss')) {
      context.handle(
        _stopLossMeta,
        stopLoss.isAcceptableOrUnknown(data['stop_loss']!, _stopLossMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('pnl')) {
      context.handle(
        _pnlMeta,
        pnl.isAcceptableOrUnknown(data['pnl']!, _pnlMeta),
      );
    }
    if (data.containsKey('r_multiple')) {
      context.handle(
        _rMultipleMeta,
        rMultiple.isAcceptableOrUnknown(data['r_multiple']!, _rMultipleMeta),
      );
    }
    if (data.containsKey('fees')) {
      context.handle(
        _feesMeta,
        fees.isAcceptableOrUnknown(data['fees']!, _feesMeta),
      );
    }
    if (data.containsKey('percent_gain')) {
      context.handle(
        _percentGainMeta,
        percentGain.isAcceptableOrUnknown(
          data['percent_gain']!,
          _percentGainMeta,
        ),
      );
    }
    if (data.containsKey('strategy')) {
      context.handle(
        _strategyMeta,
        strategy.isAcceptableOrUnknown(data['strategy']!, _strategyMeta),
      );
    }
    if (data.containsKey('setup')) {
      context.handle(
        _setupMeta,
        setup.isAcceptableOrUnknown(data['setup']!, _setupMeta),
      );
    }
    if (data.containsKey('timeframe')) {
      context.handle(
        _timeframeMeta,
        timeframe.isAcceptableOrUnknown(data['timeframe']!, _timeframeMeta),
      );
    }
    if (data.containsKey('session')) {
      context.handle(
        _sessionMeta,
        session.isAcceptableOrUnknown(data['session']!, _sessionMeta),
      );
    }
    if (data.containsKey('emotion_before')) {
      context.handle(
        _emotionBeforeMeta,
        emotionBefore.isAcceptableOrUnknown(
          data['emotion_before']!,
          _emotionBeforeMeta,
        ),
      );
    }
    if (data.containsKey('emotion_after')) {
      context.handle(
        _emotionAfterMeta,
        emotionAfter.isAcceptableOrUnknown(
          data['emotion_after']!,
          _emotionAfterMeta,
        ),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('mistakes')) {
      context.handle(
        _mistakesMeta,
        mistakes.isAcceptableOrUnknown(data['mistakes']!, _mistakesMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('screenshots')) {
      context.handle(
        _screenshotsMeta,
        screenshots.isAcceptableOrUnknown(
          data['screenshots']!,
          _screenshotsMeta,
        ),
      );
    }
    if (data.containsKey('is_open')) {
      context.handle(
        _isOpenMeta,
        isOpen.isAcceptableOrUnknown(data['is_open']!, _isOpenMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('synced_to_cloud')) {
      context.handle(
        _syncedToCloudMeta,
        syncedToCloud.isAcceptableOrUnknown(
          data['synced_to_cloud']!,
          _syncedToCloudMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Trade map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Trade(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tradeDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}trade_date'],
      )!,
      instrument: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instrument'],
      )!,
      market: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}market'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      entryPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}entry_price'],
      )!,
      exitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}exit_price'],
      ),
      stopLoss: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stop_loss'],
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      pnl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pnl'],
      ),
      rMultiple: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}r_multiple'],
      ),
      fees: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fees'],
      )!,
      percentGain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}percent_gain'],
      ),
      strategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strategy'],
      ),
      setup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setup'],
      ),
      timeframe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timeframe'],
      ),
      session: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session'],
      ),
      emotionBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emotion_before'],
      ),
      emotionAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emotion_after'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}confidence'],
      ),
      mistakes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mistakes'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      screenshots: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}screenshots'],
      ),
      isOpen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_open'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncedToCloud: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced_to_cloud'],
      )!,
    );
  }

  @override
  $TradesTable createAlias(String alias) {
    return $TradesTable(attachedDatabase, alias);
  }
}

class Trade extends DataClass implements Insertable<Trade> {
  final int id;
  final DateTime tradeDate;
  final String instrument;
  final String market;
  final String direction;
  final double entryPrice;
  final double? exitPrice;
  final double? stopLoss;
  final double? target;
  final double quantity;
  final double? pnl;
  final double? rMultiple;
  final double fees;
  final double? percentGain;
  final String? strategy;
  final String? setup;
  final String? timeframe;
  final String? session;
  final int? emotionBefore;
  final int? emotionAfter;
  final int? confidence;
  final String? mistakes;
  final String? notes;
  final String? screenshots;
  final bool isOpen;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool syncedToCloud;
  const Trade({
    required this.id,
    required this.tradeDate,
    required this.instrument,
    required this.market,
    required this.direction,
    required this.entryPrice,
    this.exitPrice,
    this.stopLoss,
    this.target,
    required this.quantity,
    this.pnl,
    this.rMultiple,
    required this.fees,
    this.percentGain,
    this.strategy,
    this.setup,
    this.timeframe,
    this.session,
    this.emotionBefore,
    this.emotionAfter,
    this.confidence,
    this.mistakes,
    this.notes,
    this.screenshots,
    required this.isOpen,
    required this.createdAt,
    required this.updatedAt,
    required this.syncedToCloud,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['trade_date'] = Variable<DateTime>(tradeDate);
    map['instrument'] = Variable<String>(instrument);
    map['market'] = Variable<String>(market);
    map['direction'] = Variable<String>(direction);
    map['entry_price'] = Variable<double>(entryPrice);
    if (!nullToAbsent || exitPrice != null) {
      map['exit_price'] = Variable<double>(exitPrice);
    }
    if (!nullToAbsent || stopLoss != null) {
      map['stop_loss'] = Variable<double>(stopLoss);
    }
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<double>(target);
    }
    map['quantity'] = Variable<double>(quantity);
    if (!nullToAbsent || pnl != null) {
      map['pnl'] = Variable<double>(pnl);
    }
    if (!nullToAbsent || rMultiple != null) {
      map['r_multiple'] = Variable<double>(rMultiple);
    }
    map['fees'] = Variable<double>(fees);
    if (!nullToAbsent || percentGain != null) {
      map['percent_gain'] = Variable<double>(percentGain);
    }
    if (!nullToAbsent || strategy != null) {
      map['strategy'] = Variable<String>(strategy);
    }
    if (!nullToAbsent || setup != null) {
      map['setup'] = Variable<String>(setup);
    }
    if (!nullToAbsent || timeframe != null) {
      map['timeframe'] = Variable<String>(timeframe);
    }
    if (!nullToAbsent || session != null) {
      map['session'] = Variable<String>(session);
    }
    if (!nullToAbsent || emotionBefore != null) {
      map['emotion_before'] = Variable<int>(emotionBefore);
    }
    if (!nullToAbsent || emotionAfter != null) {
      map['emotion_after'] = Variable<int>(emotionAfter);
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<int>(confidence);
    }
    if (!nullToAbsent || mistakes != null) {
      map['mistakes'] = Variable<String>(mistakes);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || screenshots != null) {
      map['screenshots'] = Variable<String>(screenshots);
    }
    map['is_open'] = Variable<bool>(isOpen);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['synced_to_cloud'] = Variable<bool>(syncedToCloud);
    return map;
  }

  TradesCompanion toCompanion(bool nullToAbsent) {
    return TradesCompanion(
      id: Value(id),
      tradeDate: Value(tradeDate),
      instrument: Value(instrument),
      market: Value(market),
      direction: Value(direction),
      entryPrice: Value(entryPrice),
      exitPrice: exitPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(exitPrice),
      stopLoss: stopLoss == null && nullToAbsent
          ? const Value.absent()
          : Value(stopLoss),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      quantity: Value(quantity),
      pnl: pnl == null && nullToAbsent ? const Value.absent() : Value(pnl),
      rMultiple: rMultiple == null && nullToAbsent
          ? const Value.absent()
          : Value(rMultiple),
      fees: Value(fees),
      percentGain: percentGain == null && nullToAbsent
          ? const Value.absent()
          : Value(percentGain),
      strategy: strategy == null && nullToAbsent
          ? const Value.absent()
          : Value(strategy),
      setup: setup == null && nullToAbsent
          ? const Value.absent()
          : Value(setup),
      timeframe: timeframe == null && nullToAbsent
          ? const Value.absent()
          : Value(timeframe),
      session: session == null && nullToAbsent
          ? const Value.absent()
          : Value(session),
      emotionBefore: emotionBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(emotionBefore),
      emotionAfter: emotionAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(emotionAfter),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      mistakes: mistakes == null && nullToAbsent
          ? const Value.absent()
          : Value(mistakes),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      screenshots: screenshots == null && nullToAbsent
          ? const Value.absent()
          : Value(screenshots),
      isOpen: Value(isOpen),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedToCloud: Value(syncedToCloud),
    );
  }

  factory Trade.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Trade(
      id: serializer.fromJson<int>(json['id']),
      tradeDate: serializer.fromJson<DateTime>(json['tradeDate']),
      instrument: serializer.fromJson<String>(json['instrument']),
      market: serializer.fromJson<String>(json['market']),
      direction: serializer.fromJson<String>(json['direction']),
      entryPrice: serializer.fromJson<double>(json['entryPrice']),
      exitPrice: serializer.fromJson<double?>(json['exitPrice']),
      stopLoss: serializer.fromJson<double?>(json['stopLoss']),
      target: serializer.fromJson<double?>(json['target']),
      quantity: serializer.fromJson<double>(json['quantity']),
      pnl: serializer.fromJson<double?>(json['pnl']),
      rMultiple: serializer.fromJson<double?>(json['rMultiple']),
      fees: serializer.fromJson<double>(json['fees']),
      percentGain: serializer.fromJson<double?>(json['percentGain']),
      strategy: serializer.fromJson<String?>(json['strategy']),
      setup: serializer.fromJson<String?>(json['setup']),
      timeframe: serializer.fromJson<String?>(json['timeframe']),
      session: serializer.fromJson<String?>(json['session']),
      emotionBefore: serializer.fromJson<int?>(json['emotionBefore']),
      emotionAfter: serializer.fromJson<int?>(json['emotionAfter']),
      confidence: serializer.fromJson<int?>(json['confidence']),
      mistakes: serializer.fromJson<String?>(json['mistakes']),
      notes: serializer.fromJson<String?>(json['notes']),
      screenshots: serializer.fromJson<String?>(json['screenshots']),
      isOpen: serializer.fromJson<bool>(json['isOpen']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncedToCloud: serializer.fromJson<bool>(json['syncedToCloud']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tradeDate': serializer.toJson<DateTime>(tradeDate),
      'instrument': serializer.toJson<String>(instrument),
      'market': serializer.toJson<String>(market),
      'direction': serializer.toJson<String>(direction),
      'entryPrice': serializer.toJson<double>(entryPrice),
      'exitPrice': serializer.toJson<double?>(exitPrice),
      'stopLoss': serializer.toJson<double?>(stopLoss),
      'target': serializer.toJson<double?>(target),
      'quantity': serializer.toJson<double>(quantity),
      'pnl': serializer.toJson<double?>(pnl),
      'rMultiple': serializer.toJson<double?>(rMultiple),
      'fees': serializer.toJson<double>(fees),
      'percentGain': serializer.toJson<double?>(percentGain),
      'strategy': serializer.toJson<String?>(strategy),
      'setup': serializer.toJson<String?>(setup),
      'timeframe': serializer.toJson<String?>(timeframe),
      'session': serializer.toJson<String?>(session),
      'emotionBefore': serializer.toJson<int?>(emotionBefore),
      'emotionAfter': serializer.toJson<int?>(emotionAfter),
      'confidence': serializer.toJson<int?>(confidence),
      'mistakes': serializer.toJson<String?>(mistakes),
      'notes': serializer.toJson<String?>(notes),
      'screenshots': serializer.toJson<String?>(screenshots),
      'isOpen': serializer.toJson<bool>(isOpen),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncedToCloud': serializer.toJson<bool>(syncedToCloud),
    };
  }

  Trade copyWith({
    int? id,
    DateTime? tradeDate,
    String? instrument,
    String? market,
    String? direction,
    double? entryPrice,
    Value<double?> exitPrice = const Value.absent(),
    Value<double?> stopLoss = const Value.absent(),
    Value<double?> target = const Value.absent(),
    double? quantity,
    Value<double?> pnl = const Value.absent(),
    Value<double?> rMultiple = const Value.absent(),
    double? fees,
    Value<double?> percentGain = const Value.absent(),
    Value<String?> strategy = const Value.absent(),
    Value<String?> setup = const Value.absent(),
    Value<String?> timeframe = const Value.absent(),
    Value<String?> session = const Value.absent(),
    Value<int?> emotionBefore = const Value.absent(),
    Value<int?> emotionAfter = const Value.absent(),
    Value<int?> confidence = const Value.absent(),
    Value<String?> mistakes = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> screenshots = const Value.absent(),
    bool? isOpen,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? syncedToCloud,
  }) => Trade(
    id: id ?? this.id,
    tradeDate: tradeDate ?? this.tradeDate,
    instrument: instrument ?? this.instrument,
    market: market ?? this.market,
    direction: direction ?? this.direction,
    entryPrice: entryPrice ?? this.entryPrice,
    exitPrice: exitPrice.present ? exitPrice.value : this.exitPrice,
    stopLoss: stopLoss.present ? stopLoss.value : this.stopLoss,
    target: target.present ? target.value : this.target,
    quantity: quantity ?? this.quantity,
    pnl: pnl.present ? pnl.value : this.pnl,
    rMultiple: rMultiple.present ? rMultiple.value : this.rMultiple,
    fees: fees ?? this.fees,
    percentGain: percentGain.present ? percentGain.value : this.percentGain,
    strategy: strategy.present ? strategy.value : this.strategy,
    setup: setup.present ? setup.value : this.setup,
    timeframe: timeframe.present ? timeframe.value : this.timeframe,
    session: session.present ? session.value : this.session,
    emotionBefore: emotionBefore.present
        ? emotionBefore.value
        : this.emotionBefore,
    emotionAfter: emotionAfter.present ? emotionAfter.value : this.emotionAfter,
    confidence: confidence.present ? confidence.value : this.confidence,
    mistakes: mistakes.present ? mistakes.value : this.mistakes,
    notes: notes.present ? notes.value : this.notes,
    screenshots: screenshots.present ? screenshots.value : this.screenshots,
    isOpen: isOpen ?? this.isOpen,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncedToCloud: syncedToCloud ?? this.syncedToCloud,
  );
  Trade copyWithCompanion(TradesCompanion data) {
    return Trade(
      id: data.id.present ? data.id.value : this.id,
      tradeDate: data.tradeDate.present ? data.tradeDate.value : this.tradeDate,
      instrument: data.instrument.present
          ? data.instrument.value
          : this.instrument,
      market: data.market.present ? data.market.value : this.market,
      direction: data.direction.present ? data.direction.value : this.direction,
      entryPrice: data.entryPrice.present
          ? data.entryPrice.value
          : this.entryPrice,
      exitPrice: data.exitPrice.present ? data.exitPrice.value : this.exitPrice,
      stopLoss: data.stopLoss.present ? data.stopLoss.value : this.stopLoss,
      target: data.target.present ? data.target.value : this.target,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      pnl: data.pnl.present ? data.pnl.value : this.pnl,
      rMultiple: data.rMultiple.present ? data.rMultiple.value : this.rMultiple,
      fees: data.fees.present ? data.fees.value : this.fees,
      percentGain: data.percentGain.present
          ? data.percentGain.value
          : this.percentGain,
      strategy: data.strategy.present ? data.strategy.value : this.strategy,
      setup: data.setup.present ? data.setup.value : this.setup,
      timeframe: data.timeframe.present ? data.timeframe.value : this.timeframe,
      session: data.session.present ? data.session.value : this.session,
      emotionBefore: data.emotionBefore.present
          ? data.emotionBefore.value
          : this.emotionBefore,
      emotionAfter: data.emotionAfter.present
          ? data.emotionAfter.value
          : this.emotionAfter,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      mistakes: data.mistakes.present ? data.mistakes.value : this.mistakes,
      notes: data.notes.present ? data.notes.value : this.notes,
      screenshots: data.screenshots.present
          ? data.screenshots.value
          : this.screenshots,
      isOpen: data.isOpen.present ? data.isOpen.value : this.isOpen,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedToCloud: data.syncedToCloud.present
          ? data.syncedToCloud.value
          : this.syncedToCloud,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Trade(')
          ..write('id: $id, ')
          ..write('tradeDate: $tradeDate, ')
          ..write('instrument: $instrument, ')
          ..write('market: $market, ')
          ..write('direction: $direction, ')
          ..write('entryPrice: $entryPrice, ')
          ..write('exitPrice: $exitPrice, ')
          ..write('stopLoss: $stopLoss, ')
          ..write('target: $target, ')
          ..write('quantity: $quantity, ')
          ..write('pnl: $pnl, ')
          ..write('rMultiple: $rMultiple, ')
          ..write('fees: $fees, ')
          ..write('percentGain: $percentGain, ')
          ..write('strategy: $strategy, ')
          ..write('setup: $setup, ')
          ..write('timeframe: $timeframe, ')
          ..write('session: $session, ')
          ..write('emotionBefore: $emotionBefore, ')
          ..write('emotionAfter: $emotionAfter, ')
          ..write('confidence: $confidence, ')
          ..write('mistakes: $mistakes, ')
          ..write('notes: $notes, ')
          ..write('screenshots: $screenshots, ')
          ..write('isOpen: $isOpen, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedToCloud: $syncedToCloud')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    tradeDate,
    instrument,
    market,
    direction,
    entryPrice,
    exitPrice,
    stopLoss,
    target,
    quantity,
    pnl,
    rMultiple,
    fees,
    percentGain,
    strategy,
    setup,
    timeframe,
    session,
    emotionBefore,
    emotionAfter,
    confidence,
    mistakes,
    notes,
    screenshots,
    isOpen,
    createdAt,
    updatedAt,
    syncedToCloud,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Trade &&
          other.id == this.id &&
          other.tradeDate == this.tradeDate &&
          other.instrument == this.instrument &&
          other.market == this.market &&
          other.direction == this.direction &&
          other.entryPrice == this.entryPrice &&
          other.exitPrice == this.exitPrice &&
          other.stopLoss == this.stopLoss &&
          other.target == this.target &&
          other.quantity == this.quantity &&
          other.pnl == this.pnl &&
          other.rMultiple == this.rMultiple &&
          other.fees == this.fees &&
          other.percentGain == this.percentGain &&
          other.strategy == this.strategy &&
          other.setup == this.setup &&
          other.timeframe == this.timeframe &&
          other.session == this.session &&
          other.emotionBefore == this.emotionBefore &&
          other.emotionAfter == this.emotionAfter &&
          other.confidence == this.confidence &&
          other.mistakes == this.mistakes &&
          other.notes == this.notes &&
          other.screenshots == this.screenshots &&
          other.isOpen == this.isOpen &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedToCloud == this.syncedToCloud);
}

class TradesCompanion extends UpdateCompanion<Trade> {
  final Value<int> id;
  final Value<DateTime> tradeDate;
  final Value<String> instrument;
  final Value<String> market;
  final Value<String> direction;
  final Value<double> entryPrice;
  final Value<double?> exitPrice;
  final Value<double?> stopLoss;
  final Value<double?> target;
  final Value<double> quantity;
  final Value<double?> pnl;
  final Value<double?> rMultiple;
  final Value<double> fees;
  final Value<double?> percentGain;
  final Value<String?> strategy;
  final Value<String?> setup;
  final Value<String?> timeframe;
  final Value<String?> session;
  final Value<int?> emotionBefore;
  final Value<int?> emotionAfter;
  final Value<int?> confidence;
  final Value<String?> mistakes;
  final Value<String?> notes;
  final Value<String?> screenshots;
  final Value<bool> isOpen;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> syncedToCloud;
  const TradesCompanion({
    this.id = const Value.absent(),
    this.tradeDate = const Value.absent(),
    this.instrument = const Value.absent(),
    this.market = const Value.absent(),
    this.direction = const Value.absent(),
    this.entryPrice = const Value.absent(),
    this.exitPrice = const Value.absent(),
    this.stopLoss = const Value.absent(),
    this.target = const Value.absent(),
    this.quantity = const Value.absent(),
    this.pnl = const Value.absent(),
    this.rMultiple = const Value.absent(),
    this.fees = const Value.absent(),
    this.percentGain = const Value.absent(),
    this.strategy = const Value.absent(),
    this.setup = const Value.absent(),
    this.timeframe = const Value.absent(),
    this.session = const Value.absent(),
    this.emotionBefore = const Value.absent(),
    this.emotionAfter = const Value.absent(),
    this.confidence = const Value.absent(),
    this.mistakes = const Value.absent(),
    this.notes = const Value.absent(),
    this.screenshots = const Value.absent(),
    this.isOpen = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedToCloud = const Value.absent(),
  });
  TradesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime tradeDate,
    required String instrument,
    required String market,
    required String direction,
    required double entryPrice,
    this.exitPrice = const Value.absent(),
    this.stopLoss = const Value.absent(),
    this.target = const Value.absent(),
    required double quantity,
    this.pnl = const Value.absent(),
    this.rMultiple = const Value.absent(),
    this.fees = const Value.absent(),
    this.percentGain = const Value.absent(),
    this.strategy = const Value.absent(),
    this.setup = const Value.absent(),
    this.timeframe = const Value.absent(),
    this.session = const Value.absent(),
    this.emotionBefore = const Value.absent(),
    this.emotionAfter = const Value.absent(),
    this.confidence = const Value.absent(),
    this.mistakes = const Value.absent(),
    this.notes = const Value.absent(),
    this.screenshots = const Value.absent(),
    this.isOpen = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedToCloud = const Value.absent(),
  }) : tradeDate = Value(tradeDate),
       instrument = Value(instrument),
       market = Value(market),
       direction = Value(direction),
       entryPrice = Value(entryPrice),
       quantity = Value(quantity);
  static Insertable<Trade> custom({
    Expression<int>? id,
    Expression<DateTime>? tradeDate,
    Expression<String>? instrument,
    Expression<String>? market,
    Expression<String>? direction,
    Expression<double>? entryPrice,
    Expression<double>? exitPrice,
    Expression<double>? stopLoss,
    Expression<double>? target,
    Expression<double>? quantity,
    Expression<double>? pnl,
    Expression<double>? rMultiple,
    Expression<double>? fees,
    Expression<double>? percentGain,
    Expression<String>? strategy,
    Expression<String>? setup,
    Expression<String>? timeframe,
    Expression<String>? session,
    Expression<int>? emotionBefore,
    Expression<int>? emotionAfter,
    Expression<int>? confidence,
    Expression<String>? mistakes,
    Expression<String>? notes,
    Expression<String>? screenshots,
    Expression<bool>? isOpen,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? syncedToCloud,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tradeDate != null) 'trade_date': tradeDate,
      if (instrument != null) 'instrument': instrument,
      if (market != null) 'market': market,
      if (direction != null) 'direction': direction,
      if (entryPrice != null) 'entry_price': entryPrice,
      if (exitPrice != null) 'exit_price': exitPrice,
      if (stopLoss != null) 'stop_loss': stopLoss,
      if (target != null) 'target': target,
      if (quantity != null) 'quantity': quantity,
      if (pnl != null) 'pnl': pnl,
      if (rMultiple != null) 'r_multiple': rMultiple,
      if (fees != null) 'fees': fees,
      if (percentGain != null) 'percent_gain': percentGain,
      if (strategy != null) 'strategy': strategy,
      if (setup != null) 'setup': setup,
      if (timeframe != null) 'timeframe': timeframe,
      if (session != null) 'session': session,
      if (emotionBefore != null) 'emotion_before': emotionBefore,
      if (emotionAfter != null) 'emotion_after': emotionAfter,
      if (confidence != null) 'confidence': confidence,
      if (mistakes != null) 'mistakes': mistakes,
      if (notes != null) 'notes': notes,
      if (screenshots != null) 'screenshots': screenshots,
      if (isOpen != null) 'is_open': isOpen,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedToCloud != null) 'synced_to_cloud': syncedToCloud,
    });
  }

  TradesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? tradeDate,
    Value<String>? instrument,
    Value<String>? market,
    Value<String>? direction,
    Value<double>? entryPrice,
    Value<double?>? exitPrice,
    Value<double?>? stopLoss,
    Value<double?>? target,
    Value<double>? quantity,
    Value<double?>? pnl,
    Value<double?>? rMultiple,
    Value<double>? fees,
    Value<double?>? percentGain,
    Value<String?>? strategy,
    Value<String?>? setup,
    Value<String?>? timeframe,
    Value<String?>? session,
    Value<int?>? emotionBefore,
    Value<int?>? emotionAfter,
    Value<int?>? confidence,
    Value<String?>? mistakes,
    Value<String?>? notes,
    Value<String?>? screenshots,
    Value<bool>? isOpen,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? syncedToCloud,
  }) {
    return TradesCompanion(
      id: id ?? this.id,
      tradeDate: tradeDate ?? this.tradeDate,
      instrument: instrument ?? this.instrument,
      market: market ?? this.market,
      direction: direction ?? this.direction,
      entryPrice: entryPrice ?? this.entryPrice,
      exitPrice: exitPrice ?? this.exitPrice,
      stopLoss: stopLoss ?? this.stopLoss,
      target: target ?? this.target,
      quantity: quantity ?? this.quantity,
      pnl: pnl ?? this.pnl,
      rMultiple: rMultiple ?? this.rMultiple,
      fees: fees ?? this.fees,
      percentGain: percentGain ?? this.percentGain,
      strategy: strategy ?? this.strategy,
      setup: setup ?? this.setup,
      timeframe: timeframe ?? this.timeframe,
      session: session ?? this.session,
      emotionBefore: emotionBefore ?? this.emotionBefore,
      emotionAfter: emotionAfter ?? this.emotionAfter,
      confidence: confidence ?? this.confidence,
      mistakes: mistakes ?? this.mistakes,
      notes: notes ?? this.notes,
      screenshots: screenshots ?? this.screenshots,
      isOpen: isOpen ?? this.isOpen,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedToCloud: syncedToCloud ?? this.syncedToCloud,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tradeDate.present) {
      map['trade_date'] = Variable<DateTime>(tradeDate.value);
    }
    if (instrument.present) {
      map['instrument'] = Variable<String>(instrument.value);
    }
    if (market.present) {
      map['market'] = Variable<String>(market.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (entryPrice.present) {
      map['entry_price'] = Variable<double>(entryPrice.value);
    }
    if (exitPrice.present) {
      map['exit_price'] = Variable<double>(exitPrice.value);
    }
    if (stopLoss.present) {
      map['stop_loss'] = Variable<double>(stopLoss.value);
    }
    if (target.present) {
      map['target'] = Variable<double>(target.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (pnl.present) {
      map['pnl'] = Variable<double>(pnl.value);
    }
    if (rMultiple.present) {
      map['r_multiple'] = Variable<double>(rMultiple.value);
    }
    if (fees.present) {
      map['fees'] = Variable<double>(fees.value);
    }
    if (percentGain.present) {
      map['percent_gain'] = Variable<double>(percentGain.value);
    }
    if (strategy.present) {
      map['strategy'] = Variable<String>(strategy.value);
    }
    if (setup.present) {
      map['setup'] = Variable<String>(setup.value);
    }
    if (timeframe.present) {
      map['timeframe'] = Variable<String>(timeframe.value);
    }
    if (session.present) {
      map['session'] = Variable<String>(session.value);
    }
    if (emotionBefore.present) {
      map['emotion_before'] = Variable<int>(emotionBefore.value);
    }
    if (emotionAfter.present) {
      map['emotion_after'] = Variable<int>(emotionAfter.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<int>(confidence.value);
    }
    if (mistakes.present) {
      map['mistakes'] = Variable<String>(mistakes.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (screenshots.present) {
      map['screenshots'] = Variable<String>(screenshots.value);
    }
    if (isOpen.present) {
      map['is_open'] = Variable<bool>(isOpen.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncedToCloud.present) {
      map['synced_to_cloud'] = Variable<bool>(syncedToCloud.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TradesCompanion(')
          ..write('id: $id, ')
          ..write('tradeDate: $tradeDate, ')
          ..write('instrument: $instrument, ')
          ..write('market: $market, ')
          ..write('direction: $direction, ')
          ..write('entryPrice: $entryPrice, ')
          ..write('exitPrice: $exitPrice, ')
          ..write('stopLoss: $stopLoss, ')
          ..write('target: $target, ')
          ..write('quantity: $quantity, ')
          ..write('pnl: $pnl, ')
          ..write('rMultiple: $rMultiple, ')
          ..write('fees: $fees, ')
          ..write('percentGain: $percentGain, ')
          ..write('strategy: $strategy, ')
          ..write('setup: $setup, ')
          ..write('timeframe: $timeframe, ')
          ..write('session: $session, ')
          ..write('emotionBefore: $emotionBefore, ')
          ..write('emotionAfter: $emotionAfter, ')
          ..write('confidence: $confidence, ')
          ..write('mistakes: $mistakes, ')
          ..write('notes: $notes, ')
          ..write('screenshots: $screenshots, ')
          ..write('isOpen: $isOpen, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedToCloud: $syncedToCloud')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final int id;
  final String key;
  final String value;
  final DateTime updatedAt;
  const Setting({
    required this.id,
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      id: serializer.fromJson<int>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Setting copyWith({
    int? id,
    String? key,
    String? value,
    DateTime? updatedAt,
  }) => Setting(
    id: id ?? this.id,
    key: key ?? this.key,
    value: value ?? this.value,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.id == this.id &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<int> id;
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    required String key,
    required String value,
    this.updatedAt = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<int>? id,
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TradesTable trades = $TradesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [trades, settings];
}

typedef $$TradesTableCreateCompanionBuilder =
    TradesCompanion Function({
      Value<int> id,
      required DateTime tradeDate,
      required String instrument,
      required String market,
      required String direction,
      required double entryPrice,
      Value<double?> exitPrice,
      Value<double?> stopLoss,
      Value<double?> target,
      required double quantity,
      Value<double?> pnl,
      Value<double?> rMultiple,
      Value<double> fees,
      Value<double?> percentGain,
      Value<String?> strategy,
      Value<String?> setup,
      Value<String?> timeframe,
      Value<String?> session,
      Value<int?> emotionBefore,
      Value<int?> emotionAfter,
      Value<int?> confidence,
      Value<String?> mistakes,
      Value<String?> notes,
      Value<String?> screenshots,
      Value<bool> isOpen,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> syncedToCloud,
    });
typedef $$TradesTableUpdateCompanionBuilder =
    TradesCompanion Function({
      Value<int> id,
      Value<DateTime> tradeDate,
      Value<String> instrument,
      Value<String> market,
      Value<String> direction,
      Value<double> entryPrice,
      Value<double?> exitPrice,
      Value<double?> stopLoss,
      Value<double?> target,
      Value<double> quantity,
      Value<double?> pnl,
      Value<double?> rMultiple,
      Value<double> fees,
      Value<double?> percentGain,
      Value<String?> strategy,
      Value<String?> setup,
      Value<String?> timeframe,
      Value<String?> session,
      Value<int?> emotionBefore,
      Value<int?> emotionAfter,
      Value<int?> confidence,
      Value<String?> mistakes,
      Value<String?> notes,
      Value<String?> screenshots,
      Value<bool> isOpen,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> syncedToCloud,
    });

class $$TradesTableFilterComposer
    extends Composer<_$AppDatabase, $TradesTable> {
  $$TradesTableFilterComposer({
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

  ColumnFilters<DateTime> get tradeDate => $composableBuilder(
    column: $table.tradeDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instrument => $composableBuilder(
    column: $table.instrument,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get entryPrice => $composableBuilder(
    column: $table.entryPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get exitPrice => $composableBuilder(
    column: $table.exitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stopLoss => $composableBuilder(
    column: $table.stopLoss,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pnl => $composableBuilder(
    column: $table.pnl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rMultiple => $composableBuilder(
    column: $table.rMultiple,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fees => $composableBuilder(
    column: $table.fees,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get percentGain => $composableBuilder(
    column: $table.percentGain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strategy => $composableBuilder(
    column: $table.strategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setup => $composableBuilder(
    column: $table.setup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeframe => $composableBuilder(
    column: $table.timeframe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get session => $composableBuilder(
    column: $table.session,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get emotionBefore => $composableBuilder(
    column: $table.emotionBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get emotionAfter => $composableBuilder(
    column: $table.emotionAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mistakes => $composableBuilder(
    column: $table.mistakes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get screenshots => $composableBuilder(
    column: $table.screenshots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOpen => $composableBuilder(
    column: $table.isOpen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncedToCloud => $composableBuilder(
    column: $table.syncedToCloud,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TradesTableOrderingComposer
    extends Composer<_$AppDatabase, $TradesTable> {
  $$TradesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get tradeDate => $composableBuilder(
    column: $table.tradeDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instrument => $composableBuilder(
    column: $table.instrument,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get entryPrice => $composableBuilder(
    column: $table.entryPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get exitPrice => $composableBuilder(
    column: $table.exitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stopLoss => $composableBuilder(
    column: $table.stopLoss,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pnl => $composableBuilder(
    column: $table.pnl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rMultiple => $composableBuilder(
    column: $table.rMultiple,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fees => $composableBuilder(
    column: $table.fees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get percentGain => $composableBuilder(
    column: $table.percentGain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strategy => $composableBuilder(
    column: $table.strategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setup => $composableBuilder(
    column: $table.setup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeframe => $composableBuilder(
    column: $table.timeframe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get session => $composableBuilder(
    column: $table.session,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get emotionBefore => $composableBuilder(
    column: $table.emotionBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get emotionAfter => $composableBuilder(
    column: $table.emotionAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mistakes => $composableBuilder(
    column: $table.mistakes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get screenshots => $composableBuilder(
    column: $table.screenshots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOpen => $composableBuilder(
    column: $table.isOpen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncedToCloud => $composableBuilder(
    column: $table.syncedToCloud,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TradesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TradesTable> {
  $$TradesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get tradeDate =>
      $composableBuilder(column: $table.tradeDate, builder: (column) => column);

  GeneratedColumn<String> get instrument => $composableBuilder(
    column: $table.instrument,
    builder: (column) => column,
  );

  GeneratedColumn<String> get market =>
      $composableBuilder(column: $table.market, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<double> get entryPrice => $composableBuilder(
    column: $table.entryPrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get exitPrice =>
      $composableBuilder(column: $table.exitPrice, builder: (column) => column);

  GeneratedColumn<double> get stopLoss =>
      $composableBuilder(column: $table.stopLoss, builder: (column) => column);

  GeneratedColumn<double> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get pnl =>
      $composableBuilder(column: $table.pnl, builder: (column) => column);

  GeneratedColumn<double> get rMultiple =>
      $composableBuilder(column: $table.rMultiple, builder: (column) => column);

  GeneratedColumn<double> get fees =>
      $composableBuilder(column: $table.fees, builder: (column) => column);

  GeneratedColumn<double> get percentGain => $composableBuilder(
    column: $table.percentGain,
    builder: (column) => column,
  );

  GeneratedColumn<String> get strategy =>
      $composableBuilder(column: $table.strategy, builder: (column) => column);

  GeneratedColumn<String> get setup =>
      $composableBuilder(column: $table.setup, builder: (column) => column);

  GeneratedColumn<String> get timeframe =>
      $composableBuilder(column: $table.timeframe, builder: (column) => column);

  GeneratedColumn<String> get session =>
      $composableBuilder(column: $table.session, builder: (column) => column);

  GeneratedColumn<int> get emotionBefore => $composableBuilder(
    column: $table.emotionBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get emotionAfter => $composableBuilder(
    column: $table.emotionAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mistakes =>
      $composableBuilder(column: $table.mistakes, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get screenshots => $composableBuilder(
    column: $table.screenshots,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOpen =>
      $composableBuilder(column: $table.isOpen, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get syncedToCloud => $composableBuilder(
    column: $table.syncedToCloud,
    builder: (column) => column,
  );
}

class $$TradesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TradesTable,
          Trade,
          $$TradesTableFilterComposer,
          $$TradesTableOrderingComposer,
          $$TradesTableAnnotationComposer,
          $$TradesTableCreateCompanionBuilder,
          $$TradesTableUpdateCompanionBuilder,
          (Trade, BaseReferences<_$AppDatabase, $TradesTable, Trade>),
          Trade,
          PrefetchHooks Function()
        > {
  $$TradesTableTableManager(_$AppDatabase db, $TradesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TradesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TradesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TradesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> tradeDate = const Value.absent(),
                Value<String> instrument = const Value.absent(),
                Value<String> market = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<double> entryPrice = const Value.absent(),
                Value<double?> exitPrice = const Value.absent(),
                Value<double?> stopLoss = const Value.absent(),
                Value<double?> target = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double?> pnl = const Value.absent(),
                Value<double?> rMultiple = const Value.absent(),
                Value<double> fees = const Value.absent(),
                Value<double?> percentGain = const Value.absent(),
                Value<String?> strategy = const Value.absent(),
                Value<String?> setup = const Value.absent(),
                Value<String?> timeframe = const Value.absent(),
                Value<String?> session = const Value.absent(),
                Value<int?> emotionBefore = const Value.absent(),
                Value<int?> emotionAfter = const Value.absent(),
                Value<int?> confidence = const Value.absent(),
                Value<String?> mistakes = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> screenshots = const Value.absent(),
                Value<bool> isOpen = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> syncedToCloud = const Value.absent(),
              }) => TradesCompanion(
                id: id,
                tradeDate: tradeDate,
                instrument: instrument,
                market: market,
                direction: direction,
                entryPrice: entryPrice,
                exitPrice: exitPrice,
                stopLoss: stopLoss,
                target: target,
                quantity: quantity,
                pnl: pnl,
                rMultiple: rMultiple,
                fees: fees,
                percentGain: percentGain,
                strategy: strategy,
                setup: setup,
                timeframe: timeframe,
                session: session,
                emotionBefore: emotionBefore,
                emotionAfter: emotionAfter,
                confidence: confidence,
                mistakes: mistakes,
                notes: notes,
                screenshots: screenshots,
                isOpen: isOpen,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncedToCloud: syncedToCloud,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime tradeDate,
                required String instrument,
                required String market,
                required String direction,
                required double entryPrice,
                Value<double?> exitPrice = const Value.absent(),
                Value<double?> stopLoss = const Value.absent(),
                Value<double?> target = const Value.absent(),
                required double quantity,
                Value<double?> pnl = const Value.absent(),
                Value<double?> rMultiple = const Value.absent(),
                Value<double> fees = const Value.absent(),
                Value<double?> percentGain = const Value.absent(),
                Value<String?> strategy = const Value.absent(),
                Value<String?> setup = const Value.absent(),
                Value<String?> timeframe = const Value.absent(),
                Value<String?> session = const Value.absent(),
                Value<int?> emotionBefore = const Value.absent(),
                Value<int?> emotionAfter = const Value.absent(),
                Value<int?> confidence = const Value.absent(),
                Value<String?> mistakes = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> screenshots = const Value.absent(),
                Value<bool> isOpen = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> syncedToCloud = const Value.absent(),
              }) => TradesCompanion.insert(
                id: id,
                tradeDate: tradeDate,
                instrument: instrument,
                market: market,
                direction: direction,
                entryPrice: entryPrice,
                exitPrice: exitPrice,
                stopLoss: stopLoss,
                target: target,
                quantity: quantity,
                pnl: pnl,
                rMultiple: rMultiple,
                fees: fees,
                percentGain: percentGain,
                strategy: strategy,
                setup: setup,
                timeframe: timeframe,
                session: session,
                emotionBefore: emotionBefore,
                emotionAfter: emotionAfter,
                confidence: confidence,
                mistakes: mistakes,
                notes: notes,
                screenshots: screenshots,
                isOpen: isOpen,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncedToCloud: syncedToCloud,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TradesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TradesTable,
      Trade,
      $$TradesTableFilterComposer,
      $$TradesTableOrderingComposer,
      $$TradesTableAnnotationComposer,
      $$TradesTableCreateCompanionBuilder,
      $$TradesTableUpdateCompanionBuilder,
      (Trade, BaseReferences<_$AppDatabase, $TradesTable, Trade>),
      Trade,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      required String key,
      required String value,
      Value<DateTime> updatedAt,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                key: key,
                value: value,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String key,
                required String value,
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SettingsCompanion.insert(
                id: id,
                key: key,
                value: value,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TradesTableTableManager get trades =>
      $$TradesTableTableManager(_db, _db.trades);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
