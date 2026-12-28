import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ledger_app/common/services/ads.dart';
import 'package:ledger_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class EmptyDatabase extends Fake implements Database {
  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async => [];
}

class TestAds extends AdService {
  int starts = 0;
  @override
  Future<void> start() async {
    starts++;
  }
}

void main() {
  testWidgets(
    'Welcome gates ad startup and banners only appear on eligible tabs',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(375, 812);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'lang': 'zh'});
      final prefs = await SharedPreferences.getInstance();
      final service = TestAds();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [ads.overrideWith((ref) => service)],
          child: LedgerApp(prefs, EmptyDatabase()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('欢迎您'), findsOneWidget);
      final title = find.text('欢迎您');
      double? titleSize() =>
          Theme.of(tester.element(title)).textTheme.titleLarge?.fontSize;
      expect(titleSize(), 22);
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpAndSettle();
      expect(titleSize(), closeTo(19.8, 0.01));
      expect(service.starts, 0);
      expect(find.byType(LedgerBanner), findsNothing);
      await tester.tap(find.text('同意协议并确认已阅读隐私政策'));
      await tester.pumpAndSettle();
      expect(service.starts, 1);
      expect(
        tester.widget<LedgerBanner>(find.byType(LedgerBanner)).placement,
        Placement.home,
      );
      await tester.tap(find.text('账表'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<LedgerBanner>(find.byType(LedgerBanner)).placement,
        Placement.ledgers,
      );
      for (final tab in ['记账', '提醒', '设置']) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(find.byType(LedgerBanner), findsNothing);
      }
    },
  );
}
