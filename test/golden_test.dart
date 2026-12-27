import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tasks_app/app.dart';
import 'package:tasks_app/data/store.dart';

Future<void> loadIconFont() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!await file.exists()) return;
  final loader = FontLoader('MaterialIcons');
  loader.addFont(Future<ByteData>.value(ByteData.sublistView(await file.readAsBytes())));
  await loader.load();
}

Future<void> loadFonts() async {
  final loader = FontLoader('Almarai');
  for (final path in <String>[
    'assets/fonts/Almarai-Regular.ttf',
    'assets/fonts/Almarai-Bold.ttf',
    'assets/fonts/Almarai-ExtraBold.ttf',
  ]) {
    final data = await rootBundle.load(path);
    loader.addFont(Future<ByteData>.value(data));
  }
  await loader.load();
}

void setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(720, 1560);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

Future<TaskStore> freshStore() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return TaskStore.load();
}

void main() {
  setUpAll(() async {
    await loadFonts();
    await loadIconFont();
  });

  testWidgets('today light', (WidgetTester tester) async {
    setPhoneViewport(tester);
    final store = await freshStore();
    await tester.pumpWidget(TasksApp(store: store));
    await tester.pumpAndSettle();
    await expectLater(find.byType(TasksApp), matchesGoldenFile('goldens/today_light.png'));
  });

  testWidgets('task editor light', (WidgetTester tester) async {
    setPhoneViewport(tester);
    final store = await freshStore();
    await tester.pumpWidget(TasksApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسليم مشروع الفلاتر'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(TasksApp), matchesGoldenFile('goldens/task_edit_light.png'));
  });

  testWidgets('lists dark', (WidgetTester tester) async {
    setPhoneViewport(tester);
    final store = await freshStore();
    await store.toggleTheme();
    await tester.pumpWidget(TasksApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('القوائم')),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(TasksApp), matchesGoldenFile('goldens/lists_dark.png'));
  });

  testWidgets('stats dark', (WidgetTester tester) async {
    setPhoneViewport(tester);
    final store = await freshStore();
    await store.toggleTheme();
    await tester.pumpWidget(TasksApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('الإحصائيات')),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(TasksApp), matchesGoldenFile('goldens/stats_dark.png'));
  });
}
