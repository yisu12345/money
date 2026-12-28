import 'package:sqflite/sqflite.dart';

class EntryStore {
  const EntryStore(this.db);
  final Database db;
  Future<List<Map<String, Object?>>> read() =>
      db.query('entries', orderBy: 'created DESC,id DESC');
  Future<void> remove(Object? id) async {
    await db.delete('entries', where: 'id=?', whereArgs: [id]);
  }

  Future<void> save({
    required int cents,
    required String category,
    required String currency,
    required String note,
  }) async {
    await db.insert('entries', {
      'cents': cents,
      'category': category,
      'currency': currency,
      'note': note,
      'created': DateTime.now().toIso8601String(),
    });
  }
}
