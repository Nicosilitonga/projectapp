import 'package:drift/drift.dart';
import '../themes.dart';

part 'theme_prefs.g.dart';

/// ---------------- TABLE ----------------
class ThemePrefs extends Table {
  // Gunakan id tetap jika hanya ingin satu theme setting
  IntColumn get id => integer().clientDefault(() => 0)();
  IntColumn get themeId => integer()();
  TextColumn get themeName => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// --------------- DATABASE ---------------
@DriftDatabase(tables: [ThemePrefs])
class MyDatabase extends _$MyDatabase {
  MyDatabase(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          // Insert default theme saat pertama kali DB dibuat
          await into(themePrefs).insert(
            ThemePrefsCompanion.insert(
              id: const Value(0),
              themeId: AppThemes.light.index,
              themeName: _enumToString(AppThemes.light),
            ),
          );
        },
        beforeOpen: (details) async {
          // Optional: cek jika tabel kosong
          final count = await count().getSingle();
          if (count == 0) {
            await into(themePrefs).insert(
              ThemePrefsCompanion.insert(
                id: const Value(0),
                themeId: AppThemes.light.index,
                themeName: _enumToString(AppThemes.light),
              ),
            );
          }
        },
      );

  // Helper untuk konversi enum ke string
  static String _enumToString(AppThemes theme) {
    return theme.toString().split('.').last;
  }

  static AppThemes _stringToEnum(String themeName) {
    return AppThemes.values.firstWhere(
      (e) => e.toString().split('.').last == themeName,
      orElse: () => AppThemes.light,
    );
  }

  // ---------------- CRUD -----------------

  /// Update theme aktif (hanya ada satu setting)
  Future<void> setActiveTheme(AppThemes theme) async {
    await into(themePrefs).insert(
      ThemePrefsCompanion.insert(
        id: const Value(0),
        themeId: theme.index,
        themeName: _enumToString(theme),
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  /// Ambil theme aktif
  Future<AppThemes?> getActiveTheme() async {
    final themePref = await select(themePrefs).getSingleOrNull();
    if (themePref != null) {
      return _stringToEnum(themePref.themeName);
    }
    return null;
  }

  /// Ambil theme ID aktif
  Future<int?> getActiveThemeId() async {
    final themePref = await select(themePrefs).getSingleOrNull();
    return themePref?.themeId;
  }

  /// Cek apakah theme aktif
  Stream<AppThemes?> watchActiveTheme() {
    return select(themePrefs).watchSingleOrNull().map((themePref) {
      return themePref != null ? _stringToEnum(themePref.themeName) : null;
    });
  }

  /// Reset ke default
  Future<void> resetToDefault() async {
    await setActiveTheme(AppThemes.light);
  }
}