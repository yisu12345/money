import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ledger_app/common/values/strings.dart';
import 'package:ledger_app/pages/record/record_controller.dart';
import 'package:ledger_app/utils/category_label.dart';
import 'package:ledger_app/utils/money.dart';

class RecordPage extends StatelessWidget {
  const RecordPage(this.controller, this.currency, this.onSaved, {super.key});
  final RecordController controller;
  final String currency;
  final VoidCallback onSaved;
  Future<void> save(BuildContext context) async {
    final cents = parseCents(controller.amount.text);
    if (cents == 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.strings.invalid)));
      return;
    }
    try {
      await controller.save(currency, cents);
      onSaved();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.strings.error)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, child) {
      final income = controller.income;

      final s = context.strings;
      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 40.h),
        children: [
          SegmentedButton(
            segments: [
              ButtonSegment(value: true, label: Text(s.income)),
              ButtonSegment(value: false, label: Text(s.expense)),
            ],
            selected: {income},
            onSelectionChanged: (v) => controller.select(v.first),
          ),
          TextField(
            controller: controller.amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: Theme.of(context).textTheme.headlineMedium,
            decoration: InputDecoration(
              labelText: s.amount,
              prefixText: currency == 'CNY' ? '￥' : r'$',
            ),
          ),
          DropdownButtonFormField(
            key: ValueKey(income),
            initialValue: controller.category,
            decoration: InputDecoration(labelText: s.category),
            items: [
              for (final key in [income ? 'salary' : 'food', 'other'])
                DropdownMenuItem(
                  value: key,
                  child: Text(categoryLabel(context, key)),
                ),
            ],
            onChanged: (v) => controller.category = v!,
          ),
          TextField(
            controller: controller.note,
            decoration: InputDecoration(labelText: s.note),
          ),
          SizedBox(height: 48.h),
          FilledButton(
            onPressed: controller.saving ? null : () => save(context),
            child: Text(s.save),
          ),
        ],
      );
    },
  );
}
