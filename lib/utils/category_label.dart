import 'package:material_ui/material_ui.dart';
import 'package:ledger_app/common/values/strings.dart';

String categoryLabel(BuildContext context, String key) => switch (key) {
  'salary' => context.strings.salary,
  'food' => context.strings.food,
  _ => context.strings.other,
};
