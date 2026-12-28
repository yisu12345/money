import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ledger_app/common/values/strings.dart';
import 'package:ledger_app/widgets/legal_links.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage(this.onAccept, {super.key});
  final Future<void> Function() onAccept;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.welcome)),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 48.w, vertical: 48.h),
        children: [
          const LegalLinks(),
          FilledButton(onPressed: onAccept, child: Text(s.agree)),
        ],
      ),
    );
  }
}
