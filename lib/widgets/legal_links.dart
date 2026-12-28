import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ledger_app/common/values/strings.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_app/routes/routes.dart';

class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        title: Text(context.strings.terms),
        trailing: Icon(Icons.chevron_right, size: 40.r),
        onTap: () => context.push(Routes.terms),
      ),
      ListTile(
        title: Text(context.strings.privacy),
        trailing: Icon(Icons.chevron_right, size: 40.r),
        onTap: () => context.push(Routes.privacy),
      ),
    ],
  );
}
