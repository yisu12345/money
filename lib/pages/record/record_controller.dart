import 'package:material_ui/material_ui.dart';
import 'package:ledger_app/common/store/entry_store.dart';

class RecordController extends ChangeNotifier {
  RecordController(this.store);
  final EntryStore store;
  bool income = false;
  String category = 'food';
  final amount = TextEditingController();
  final note = TextEditingController();
  bool saving = false;
  bool _disposed = false;

  void select(bool isIncome) {
    income = isIncome;
    category = income ? 'salary' : 'food';
    notifyListeners();
  }

  Future<void> save(String currency, int cents) async {
    if (saving) return;
    saving = true;
    notifyListeners();
    try {
      await store.save(
        cents: income ? cents : -cents,
        category: category,
        currency: currency,
        note: note.text.trim(),
      );
      if (_disposed) return;
      amount.clear();
      note.clear();
    } finally {
      saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    amount.dispose();
    note.dispose();
    super.dispose();
  }
}
