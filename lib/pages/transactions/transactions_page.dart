import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ledger_app/common/values/strings.dart';
import 'package:intl/intl.dart';
import 'package:ledger_app/utils/money.dart';
import 'package:ledger_app/utils/category_label.dart';
import 'package:ledger_app/common/store/entry_store.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({
    required this.entries,
    required this.store,
    required this.currency,
    required this.summary,
    required this.onChanged,
    super.key,
  });
  final Future<List<Map<String, Object?>>> entries;
  final EntryStore store;
  final String currency;
  final bool summary;
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return FutureBuilder(
      future: entries,
      builder: (context, snap) {
        if (snap.hasError) return Text(s.error);
        if (!snap.hasData) {
          return Center(
            child: SizedBox.square(
              dimension: 64.r,
              child: const CircularProgressIndicator(),
            ),
          );
        }
        final rows = snap.data!;
        final now = DateTime.now();
        final month = rows.where((r) {
          final date = DateTime.parse(r['created'] as String);
          return date.year == now.year &&
              date.month == now.month &&
              r['currency'] == currency;
        });
        int total(bool positive) => month
            .map((r) => r['cents'] as int)
            .where((v) => positive ? v > 0 : v < 0)
            .fold(0, (a, b) => a + b);
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 40.h),
          children: [
            if (summary) ...[
              Text(DateFormat.yMMMM(s.localeName).format(now)),
              SizedBox(height: 32.h),
              Text(s.net),
              Text(
                money(total(true) + total(false), currency),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Row(
                children: [
                  for (final positive in [true, false])
                    Expanded(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(positive ? s.income : s.expense),
                        subtitle: Text(money(total(positive).abs(), currency)),
                      ),
                    ),
                ],
              ),
              const Divider(),
              Text(s.recent, style: Theme.of(context).textTheme.titleMedium),
            ],
            if (rows.isEmpty) Text(s.empty),
            for (final r in rows)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(categoryLabel(context, r['category'] as String)),
                subtitle: Text(
                  '${(r['created'] as String).substring(0, 10)}  ${r['note']}',
                ),
                trailing: Text(
                  money(r['cents'] as int, r['currency'] as String),
                ),
                onTap: () => remove(context, r),
              ),
          ],
        );
      },
    );
  }

  Future<void> remove(BuildContext context, Map<String, Object?> row) async {
    final s = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.delete),
        content: Text(money(row['cents'] as int, row['currency'] as String)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await store.remove(row['id']);
      onChanged();
    }
  }
}
