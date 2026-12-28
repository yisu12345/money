import 'package:sqflite/sqflite.dart';

Future<Database> openLedgerDatabase() async {
  return openDatabase(
    '${await getDatabasesPath()}/ledger.db',
    version: 1,
    onCreate: (db, version) => db.execute(
      'CREATE TABLE entries(id INTEGER PRIMARY KEY, cents INTEGER NOT NULL, currency TEXT NOT NULL, category TEXT NOT NULL, note TEXT NOT NULL, created TEXT NOT NULL)',
    ),
  );
}
