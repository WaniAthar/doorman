import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../models/decision.dart';
import '../models/labeled_example.dart';
import '../models/persona.dart';
import '../models/notification_event.dart';

/// SQLite decision log. Opened by both the UI engine and the headless listener engine, so WAL.
class DatabaseService {
  late final Future<Database> _db = _open();

  Future<Database> _open() async => openDatabase(
    '${await getDatabasesPath()}/doorman.db',
    version: 2,
    onConfigure: (db) async {
      await db.rawQuery('PRAGMA journal_mode=WAL');
      await db.rawQuery('PRAGMA busy_timeout=3000');
    },
    onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE decisions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          sbn_key TEXT NOT NULL,
          package TEXT NOT NULL,
          app_name TEXT NOT NULL,
          title TEXT NOT NULL,
          body TEXT NOT NULL,
          category TEXT,
          posted_at INTEGER NOT NULL,
          verdict TEXT NOT NULL,
          confidence REAL,
          probabilities TEXT,
          persona_version INTEGER,
          UNIQUE (sbn_key, title, body) ON CONFLICT IGNORE
        )''');
      await db.execute(
        'CREATE INDEX decisions_posted_at ON decisions (posted_at)',
      );
      await _createV2(db);
    },
    onUpgrade: (db, from, _) async {
      if (from < 2) await _createV2(db);
    },
  );

  static Future<void> _createV2(Database db) async {
    await db.execute('''
      CREATE TABLE labeled_examples (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app_name TEXT NOT NULL,
        text TEXT NOT NULL,
        answer TEXT NOT NULL,
        source TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE personas (
        version INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )''');
  }

  /// Re-running calibration replaces the onboarding answers; corrections stay.
  Future<void> replaceOnboardingExamples(List<LabeledExample> examples) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (await _db).transaction((tx) async {
      await tx.delete('labeled_examples', where: "source = 'onboarding'");
      for (final e in examples) {
        await tx.insert('labeled_examples', {
          'app_name': e.appName,
          'text': e.text,
          'answer': e.answer.name,
          'source': e.source,
          'created_at': now,
        });
      }
    });
  }

  Future<List<LabeledExample>> examples() async => [
    for (final r in await (await _db).query('labeled_examples', orderBy: 'id'))
      LabeledExample(
        appName: r['app_name']! as String,
        text: r['text']! as String,
        answer: SwipeAnswer.values.byName(r['answer']! as String),
        source: r['source']! as String,
      ),
  ];

  Future<Persona> insertPersona(String text) async {
    final version = await (await _db).insert('personas', {
      'text': text,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    return Persona(version: version, text: text);
  }

  Future<Persona?> latestPersona() async {
    final rows = await (await _db).query(
      'personas',
      orderBy: 'version DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Persona(
      version: rows.first['version']! as int,
      text: rows.first['text']! as String,
    );
  }

  Future<void> insertDecision(Decision d) async {
    final e = d.event;
    await (await _db).insert('decisions', {
      'sbn_key': e.key,
      'package': e.packageName,
      'app_name': e.appName,
      'title': e.title,
      'body': e.body,
      'category': e.category,
      'posted_at': e.postedAt.millisecondsSinceEpoch,
      'verdict': d.verdict.name,
      'confidence': d.confidence,
      'probabilities': d.probabilities == null
          ? null
          : jsonEncode(d.probabilities!.map((k, v) => MapEntry(k.name, v))),
      'persona_version': d.personaVersion,
    });
  }

  Future<Map<Verdict, int>> countsSince(DateTime since) async {
    final rows = await (await _db).rawQuery(
      'SELECT verdict, COUNT(*) AS n FROM decisions WHERE posted_at >= ? GROUP BY verdict',
      [since.millisecondsSinceEpoch],
    );
    return {
      for (final r in rows)
        Verdict.values.byName(r['verdict']! as String): r['n']! as int,
    };
  }

  Future<DateTime?> lastPostedAt() async {
    final rows = await (await _db).rawQuery(
      'SELECT MAX(posted_at) AS t FROM decisions',
    );
    final t = rows.first['t'] as int?;
    return t == null ? null : DateTime.fromMillisecondsSinceEpoch(t);
  }

  /// Newest first.
  Future<List<Decision>> decisionsSince(DateTime since) async {
    final rows = await (await _db).query(
      'decisions',
      where: 'posted_at >= ?',
      whereArgs: [since.millisecondsSinceEpoch],
      orderBy: 'posted_at DESC',
    );
    return [
      for (final r in rows)
        Decision(
          id: r['id']! as int,
          verdict: Verdict.values.byName(r['verdict']! as String),
          confidence: r['confidence'] as double?,
          probabilities: r['probabilities'] == null
              ? null
              : {
                  for (final e in (jsonDecode(
                    r['probabilities']! as String,
                  ) as Map).entries)
                    Verdict.values.byName(e.key as String): (e.value as num)
                        .toDouble(),
                },
          personaVersion: r['persona_version'] as int?,
          event: NotificationEvent(
            key: r['sbn_key']! as String,
            packageName: r['package']! as String,
            appName: r['app_name']! as String,
            title: r['title']! as String,
            body: r['body']! as String,
            category: r['category'] as String?,
            postedAt: DateTime.fromMillisecondsSinceEpoch(
              r['posted_at']! as int,
            ),
          ),
        ),
    ];
  }

  Future<void> close() async => (await _db).close();
}
