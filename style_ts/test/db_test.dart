import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:style_ts/database.dart';
import 'package:style_ts/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late AppDatabase testDb;

  setUp(() async {
    // 每次測試前建立一個「記憶體」中的全新資料庫
    testDb = await AppDatabase.open(inMemoryDatabasePath);
    // 注意：不要在這裡寫 db = testDb; 會導致 late final 報錯
  });

  tearDown(() async {
    await testDb.close();
  });

  test('1. Register successfully', () async {
    final user = await testDb.register('test@test.com', '123456');
    expect(user.email, 'test@test.com');
    expect(user.aesthetic, isNull);
  });

  test('2. Register with invalid email throws error', () async {
    expect(
      () => testDb.register('invalid-email', '123456'),
      throwsA(isA<AuthException>()),
    );
  });

  test('3. Register duplicate email throws error', () async {
    await testDb.register('test@test.com', '123456');
    expect(
      () => testDb.register('test@test.com', 'abcdef'),
      throwsA(isA<AuthException>()),
    );
  });

  test('4. Login with correct credentials', () async {
    await testDb.register('test@test.com', '123456');
    final user = await testDb.login('test@test.com', '123456');
    expect(user.email, 'test@test.com');
  });

  test('5. Login with wrong password throws error', () async {
    await testDb.register('test@test.com', '123456');
    expect(
      () => testDb.login('test@test.com', 'wrong'),
      throwsA(isA<AuthException>()),
    );
  });

  test('6. Add and fetch outfit', () async {
    final user = await testDb.register('test@test.com', '123456');
    final image = Uint8List.fromList([1, 2, 3]);
    
    await testDb.addOutfit(
      userId: user.id,
      category: 'Top',
      title: 'My Fit',
      image: image,
    );

    final outfits = await testDb.outfits(user.id);
    expect(outfits.length, 1);
    expect(outfits.first.title, 'My Fit');
    expect(outfits.first.image, image);
  });

  test('7. Delete outfit', () async {
    final user = await testDb.register('test@test.com', '123456');
    final id = await testDb.addOutfit(
      userId: user.id,
      category: 'Top',
      title: 'My Fit',
      image: Uint8List(0),
    );

    await testDb.deleteOutfit(user.id, id);
    final outfits = await testDb.outfits(user.id);
    expect(outfits.isEmpty, true);
  });
}