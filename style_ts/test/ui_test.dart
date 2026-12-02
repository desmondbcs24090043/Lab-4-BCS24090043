import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:style_ts/auth_screen.dart';
import 'package:style_ts/aesthetic_screen.dart';
import 'package:style_ts/models.dart';
import 'package:style_ts/theme.dart';
import 'package:style_ts/database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    // UI 測試只會執行一次，這裡覆蓋全域 db 是安全的
    db = await AppDatabase.open(inMemoryDatabasePath);
  });

  testWidgets('8. Auth screen shows error on empty submit', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(AppColors.brand),
      home: AuthScreen(onLogin: (_) {}),
    ));

    // 點擊登入按鈕
    await tester.tap(find.text('Log In'));

    // 使用 runAsync 等待真實的 SQLite 非同步操作完成
    await tester.runAsync(() async {
      await Future.delayed(const Duration(milliseconds: 200));
    });
    
    // 喚醒 UI 進行重新渲染
    await tester.pump();

    // 檢查是否跳出錯誤提示
    expect(find.text('Wrong email or password.'), findsOneWidget);
  });

  testWidgets('9. Auth screen toggle to Sign up', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(AppColors.brand),
      home: AuthScreen(onLogin: (_) {}),
    ));

    await tester.tap(find.text('New here? Sign up'));
    await tester.pumpAndSettle();

    // 驗證按鈕變成 Create Account
    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('10. Aesthetic screen displays list', (tester) async {
    final user = User(1, 'test@test.com', null);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(AppColors.brand),
      home: AestheticScreen(user: user, onSelected: (_) {}),
    ));

    // 驗證有顯示標題和風格
    expect(find.text('What is your vibe?'), findsOneWidget);
    expect(find.text('Grunge'), findsOneWidget);
    expect(find.text('Y2K'), findsOneWidget);
  });

  testWidgets('11. Theme applies correct accent color', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(Colors.red),
      home: const Scaffold(body: Text('Test')),
    ));

    final theme = Theme.of(tester.element(find.text('Test')));
    // 比對 ARGB 色碼
    expect(theme.colorScheme.primary.toARGB32(), Colors.red.toARGB32());
  });
}