import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ledger_app/common/values/strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ledger_app/common/services/ads.dart';
import 'package:ledger_app/widgets/legal_links.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage(this.prefs, this.onChanged, {super.key});
  final SharedPreferences prefs;
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.strings;
    final service = ref.watch(ads);
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 40.h),
      children: [
        for (final key in ['lang', 'currency'])
          ListTile(
            title: Text(key == 'lang' ? s.language : s.currency),
            trailing: DropdownButton<String>(
              value: prefs.getString(key) ?? '',
              items: [
                DropdownMenuItem(value: '', child: Text(s.auto)),
                for (final v in key == 'lang' ? ['zh', 'en'] : ['CNY', 'USD'])
                  DropdownMenuItem(
                    value: v,
                    child: Text(
                      v == 'zh'
                          ? '简体中文'
                          : v == 'en'
                          ? 'English'
                          : v,
                    ),
                  ),
              ],
              onChanged: (v) async {
                if (v == '') {
                  await prefs.remove(key);
                } else {
                  await prefs.setString(key, v!);
                }
                if (context.mounted) onChanged();
              },
            ),
          ),
        if (service.privacyRequired)
          ListTile(title: Text(s.adPrivacy), onTap: service.privacy),
        const LegalLinks(),
      ],
    );
  }
}
