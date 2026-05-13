import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:master_chas/core/app_settings.dart';
import 'package:master_chas/data/storage_helper.dart';
import 'package:master_chas/main.dart';

void main() {
  testWidgets('MasterChasApp builds with Provider', (WidgetTester tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await StorageHelper.init();
    final settings = AppSettings();
    await settings.load();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppSettings>.value(
        value: settings,
        child: const MasterChasApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
