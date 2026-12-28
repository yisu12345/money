import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_app/routes/routes.dart';
import 'package:ledger_app/pages/main/main_page.dart';
import 'package:ledger_app/pages/legal/legal_page.dart';

GoRouter createRouter(
  Database db,
  SharedPreferences prefs,
  void Function() update,
) => GoRouter(
  initialLocation: Routes.main,
  routes: [
    GoRoute(
      path: Routes.main,
      builder: (context, state) => MainPage(db, prefs, update),
    ),
    GoRoute(
      path: Routes.legal,
      builder: (context, state) => LegalPage(state.pathParameters['name']!),
    ),
  ],
);
