import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:ledger_app/common/init/main_init.dart';
import 'package:ledger_app/common/style/theme_style.dart';
import 'package:ledger_app/routes/pages.dart';
import 'package:ledger_app/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  final prefs = await SharedPreferences.getInstance();
  final db = await openLedgerDatabase();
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
  late final router = createRouter(widget.db, widget.prefs, update);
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
        theme: ledgerTheme(Brightness.light),
        darkTheme: ledgerTheme(Brightness.dark),
      ),
    );
  }
}
