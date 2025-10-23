import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get firebaseUid => text().unique()();
  TextColumn get email => text().unique()();
  TextColumn get displayName => text().withDefault(const Constant(''))();
  TextColumn get photoURL => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
  TextColumn get gender => text().withDefault(const Constant(''))();
  TextColumn get phoneNumber => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get city => text().withDefault(const Constant(''))();
  TextColumn get state => text().withDefault(const Constant(''))();
  TextColumn get zipCode => text().withDefault(const Constant(''))();
  TextColumn get country => text().withDefault(const Constant(''))();
  TextColumn get role => text().withDefault(const Constant('buyer'))();
}

@DriftDatabase(tables: [Users])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<int> insertUser(UsersCompanion user) => into(users).insert(user);
  Future<List<User>> getAllUsers() => select(users).get();

  Future<User?> getUserByUid(String currentUid) {
    return (select(users)..where((tbl) => tbl.firebaseUid.equals(currentUid)))
        .getSingleOrNull();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'ecommerce.sqlite'));
    print('SQLite DB path: ${file.path}');

    // This creates the file if it doesn't exist
    final db = NativeDatabase(file);

    return db;
  });
}

