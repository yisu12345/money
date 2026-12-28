import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ledger_app/common/values/strings.dart';
import 'package:flutter/services.dart';

class LegalPage extends StatelessWidget {
  const LegalPage(this.name, {super.key});
  final String name;
  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          name == 'terms' ? context.strings.terms : context.strings.privacy,
        ),
      ),
      body: FutureBuilder(
        future: rootBundle.loadString('docs/legal/${name}_$lang.md'),
        builder: (context, snapshot) => SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 48.w, vertical: 48.h),
          child: Text(snapshot.data ?? ''),
        ),
      ),
    );
  }
}
