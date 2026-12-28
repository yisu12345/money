import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ledger_app/common/values/strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:ledger_app/common/services/ads.dart';
import 'package:ledger_app/common/store/entry_store.dart';
import 'package:ledger_app/pages/record/record_controller.dart';
import 'package:ledger_app/pages/record/record_page.dart';
import 'package:ledger_app/pages/settings/settings_page.dart';
import 'package:ledger_app/pages/welcome/welcome_page.dart';
import 'package:ledger_app/pages/transactions/transactions_page.dart';

class MainPage extends ConsumerStatefulWidget with SU {
  const MainPage(this.db, this.prefs, this.update, {super.key});
  final Database db;
  final SharedPreferences prefs;
  final VoidCallback update;
  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  int tab = 0;
  late final store = EntryStore(widget.db);
  late final record = RecordController(store);
  late var entries = store.read();
  void refresh() {
    if (mounted) setState(() => entries = store.read());
  }

  void saved() {
    if (mounted) {
      setState(() {
        entries = store.read();
        tab = 0;
      });
    }
  }

  String get currency =>
      widget.prefs.getString('currency') ??
      (WidgetsBinding.instance.platformDispatcher.locale.countryCode == 'CN'
          ? 'CNY'
          : 'USD');
  @override
  void initState() {
    super.initState();
    if (widget.prefs.getBool('accepted_v1') == true) startAds();
  }

  void startAds() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) ref.read(ads).start();
  });
  @override
  void dispose() {
    record.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    if (widget.prefs.getBool('accepted_v1') != true) {
      return WelcomePage(() async {
        await widget.prefs.setBool('accepted_v1', true);
        if (mounted) {
          setState(() {});
          startAds();
        }
      });
    }
    final titles = [s.home, s.tables, s.record, s.reminders, s.settings];
    final icons = [
      Icons.home_outlined,
      Icons.table_chart_outlined,
      Icons.add_circle,
      Icons.notifications_outlined,
      Icons.settings_outlined,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(titles[tab])),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: switch (tab) {
                0 || 1 => TransactionsPage(
                  entries: entries,
                  store: store,
                  currency: currency,
                  summary: tab == 0,
                  onChanged: refresh,
                ),
                2 => RecordPage(record, currency, saved),
                3 => Center(child: Text(s.noReminders)),
                _ => SettingsPage(widget.prefs, () {
                  widget.update();
                  setState(() {});
                }),
              },
            ),
            if (tab < 2)
              LedgerBanner(tab == 0 ? Placement.home : Placement.ledgers),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          for (int i = 0; i < 5; i++)
            NavigationDestination(icon: Icon(icons[i]), label: titles[i]),
        ],
      ),
    );
  }
}
