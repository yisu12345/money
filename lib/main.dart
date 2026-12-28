import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'core/ads/ads.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  final prefs = await SharedPreferences.getInstance();
  final db = await openDatabase(
    '${await getDatabasesPath()}/ledger.db',
    version: 1,
    onCreate: (db, version) => db.execute(
      'CREATE TABLE entries(id INTEGER PRIMARY KEY, cents INTEGER NOT NULL, currency TEXT NOT NULL, category TEXT NOT NULL, note TEXT NOT NULL, created TEXT NOT NULL)',
    ),
  );
  runApp(ProviderScope(child: LedgerApp(prefs, db)));
}

class LedgerApp extends ConsumerStatefulWidget {
  const LedgerApp(this.prefs, this.db, {super.key});
  final SharedPreferences prefs;
  final Database db;
  @override
  ConsumerState<LedgerApp> createState() => _LedgerAppState();
}

class _LedgerAppState extends ConsumerState<LedgerApp> {
  late final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Dashboard(widget.db, widget.prefs, update),
      ),
      GoRoute(
        path: '/legal/:name',
        builder: (context, state) {
          final name = state.pathParameters['name']!;
          final lang = Localizations.localeOf(context).languageCode;
          return Scaffold(
            appBar: AppBar(
              title: Text(
                name == 'terms'
                    ? context.strings.terms
                    : context.strings.privacy,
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
        },
      ),
    ],
  );
  void update() => setState(() {});
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale =
        widget.prefs.getString('lang') ??
        (WidgetsBinding.instance.platformDispatcher.locale.countryCode == 'CN'
            ? 'zh'
            : 'en');
    return ScreenUtilInit(
      designSize: const Size(750, 1624),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: (size, util) => size * util.scaleText.clamp(0.45, 0.6),
      builder: (context, child) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        locale: Locale(locale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
      ),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final base = ThemeData(
      colorSchemeSeed: const Color(0xff125e49),
      brightness: brightness,
      useMaterial3: true,
    );
    // Material typography uses logical pixels. The design draft is at 2×.
    final typography = base.textTheme;
    final text = typography.copyWith(
      displayLarge: typography.displayLarge?.copyWith(fontSize: 114.sp),
      displayMedium: typography.displayMedium?.copyWith(fontSize: 90.sp),
      displaySmall: typography.displaySmall?.copyWith(fontSize: 72.sp),
      headlineLarge: typography.headlineLarge?.copyWith(fontSize: 64.sp),
      headlineMedium: typography.headlineMedium?.copyWith(fontSize: 56.sp),
      headlineSmall: typography.headlineSmall?.copyWith(fontSize: 48.sp),
      titleLarge: typography.titleLarge?.copyWith(fontSize: 44.sp),
      titleMedium: typography.titleMedium?.copyWith(fontSize: 32.sp),
      titleSmall: typography.titleSmall?.copyWith(fontSize: 28.sp),
      bodyLarge: typography.bodyLarge?.copyWith(fontSize: 32.sp),
      bodyMedium: typography.bodyMedium?.copyWith(fontSize: 28.sp),
      bodySmall: typography.bodySmall?.copyWith(fontSize: 24.sp),
      labelLarge: typography.labelLarge?.copyWith(fontSize: 28.sp),
      labelMedium: typography.labelMedium?.copyWith(fontSize: 24.sp),
      labelSmall: typography.labelSmall?.copyWith(fontSize: 22.sp),
    );
    final radius = BorderRadius.circular(24.r);
    final iconSize = 48.r.clamp(20.0, 30.0);
    return base.copyWith(
      textTheme: text,
      iconTheme: base.iconTheme.copyWith(size: iconSize),
      appBarTheme: AppBarTheme(
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge,
        iconTheme: IconThemeData(size: iconSize),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: radius),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(0, 96.h.clamp(48.0, 64.0)),
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: text.bodyLarge,
        contentPadding: EdgeInsets.symmetric(vertical: 24.h),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 160.h.clamp(72.0, 96.0),
        labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
        iconTheme: WidgetStatePropertyAll(IconThemeData(size: iconSize)),
      ),
    );
  }
}

extension Strings on BuildContext {
  AppLocalizations get strings => AppLocalizations.of(this)!;
}

class Dashboard extends ConsumerStatefulWidget with SU {
  const Dashboard(this.db, this.prefs, this.update, {super.key});
  final Database db;
  final SharedPreferences prefs;
  final VoidCallback update;
  @override
  ConsumerState<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<Dashboard> {
  int tab = 0;
  bool income = false;
  String category = 'food';
  final amount = TextEditingController();
  final note = TextEditingController();
  bool saving = false;
  late Future<List<Map<String, Object?>>> entries = read();
  Future<List<Map<String, Object?>>> read() =>
      widget.db.query('entries', orderBy: 'created DESC,id DESC');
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
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final value = amount.text.trim().replaceAll(',', '.');
    final parts = value.split('.');
    final cents = RegExp(r'^\d{1,12}(\.\d{1,2})?$').hasMatch(value)
        ? int.parse(parts.first) * 100 +
              int.parse((parts.length == 2 ? parts.last : '').padRight(2, '0'))
        : 0;
    if (cents == 0) {
      message(context.strings.invalid);
      return;
    }
    setState(() => saving = true);
    try {
      await widget.db.insert('entries', {
        'cents': income ? cents : -cents,
        'category': category,
        'currency': currency,
        'note': note.text.trim(),
        'created': DateTime.now().toIso8601String(),
      });
      if (mounted) {
        setState(() {
          amount.clear();
          note.clear();
          entries = read();
          tab = 0;
        });
      }
    } catch (_) {
      if (mounted) message(context.strings.error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  String money(int cents, String code) => NumberFormat.currency(
    locale: 'en_US',
    symbol: code == 'CNY' ? '￥' : r'$',
    decimalDigits: 2,
  ).format(cents / 100);
  String label(String key) => switch (key) {
    'salary' => context.strings.salary,
    'food' => context.strings.food,
    _ => context.strings.other,
  };
  Widget legal() => Column(
    children: [
      ListTile(
        title: Text(context.strings.terms),
        trailing: Icon(Icons.chevron_right, size: 40.r),
        onTap: () => context.push('/legal/terms'),
      ),
      ListTile(
        title: Text(context.strings.privacy),
        trailing: Icon(Icons.chevron_right, size: 40.r),
        onTap: () => context.push('/legal/privacy'),
      ),
    ],
  );
  Widget overview(bool summary) {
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
                title: Text(label(r['category'] as String)),
                subtitle: Text(
                  '${(r['created'] as String).substring(0, 10)}  ${r['note']}',
                ),
                trailing: Text(
                  money(r['cents'] as int, r['currency'] as String),
                ),
                onTap: () => remove(r),
              ),
          ],
        );
      },
    );
  }

  Future<void> remove(Map<String, Object?> row) async {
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
      await widget.db.delete('entries', where: 'id=?', whereArgs: [row['id']]);
      if (mounted) setState(() => entries = read());
    }
  }

  Widget record() {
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
          onSelectionChanged: (v) => setState(() {
            income = v.first;
            category = income ? 'salary' : 'food';
          }),
        ),
        TextField(
          controller: amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: Theme.of(context).textTheme.headlineMedium,
          decoration: InputDecoration(
            labelText: s.amount,
            prefixText: currency == 'CNY' ? '￥' : r'$',
          ),
        ),
        DropdownButtonFormField(
          key: ValueKey(income),
          initialValue: category,
          decoration: InputDecoration(labelText: s.category),
          items: [
            for (final key in [income ? 'salary' : 'food', 'other'])
              DropdownMenuItem(value: key, child: Text(label(key))),
          ],
          onChanged: (v) => category = v!,
        ),
        TextField(
          controller: note,
          decoration: InputDecoration(labelText: s.note),
        ),
        SizedBox(height: 48.h),
        FilledButton(onPressed: saving ? null : save, child: Text(s.save)),
      ],
    );
  }

  Widget settings() {
    final s = context.strings;
    final service = ref.watch(ads);
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 40.h),
      children: [
        for (final key in ['lang', 'currency'])
          ListTile(
            title: Text(key == 'lang' ? s.language : s.currency),
            trailing: DropdownButton<String>(
              value: widget.prefs.getString(key) ?? '',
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
                  await widget.prefs.remove(key);
                } else {
                  await widget.prefs.setString(key, v!);
                }
                widget.update();
                if (mounted) setState(() {});
              },
            ),
          ),
        if (service.privacyRequired)
          ListTile(title: Text(s.adPrivacy), onTap: service.privacy),
        legal(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    if (widget.prefs.getBool('accepted_v1') != true) {
      return Scaffold(
        appBar: AppBar(title: Text(s.welcome)),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 48.w, vertical: 48.h),
          children: [
            legal(),
            FilledButton(
              onPressed: () async {
                await widget.prefs.setBool('accepted_v1', true);
                if (mounted) {
                  setState(() {});
                  startAds();
                }
              },
              child: Text(s.agree),
            ),
          ],
        ),
      );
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
                0 => overview(true),
                1 => overview(false),
                2 => record(),
                3 => Center(child: Text(s.noReminders)),
                _ => settings(),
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
