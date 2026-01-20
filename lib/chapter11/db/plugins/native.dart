import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart'; // Pengganti VmDatabase
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../theme_prefs.dart';

MyDatabase constructDb({bool logStatements = false}) {
  // Untuk Mobile (iOS/Android)
  if (Platform.isIOS || Platform.isAndroid) {
    final executor = LazyDatabase(() async {
      final dataDir = await getApplicationDocumentsDirectory();
      final dbFile = File(p.join(dataDir.path, 'db.sqlite'));
      return NativeDatabase(
        dbFile,
        logStatements: logStatements,
      );
    });
    return MyDatabase(executor);
  }
  
  // Untuk Desktop (MacOS/Linux/Windows)
  if (Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
    final executor = LazyDatabase(() async {
      // Pada desktop, sebaiknya simpan di folder dokumen user, bukan folder root aplikasi
      final dataDir = await getApplicationSupportDirectory();
      final dbFile = File(p.join(dataDir.path, 'db.sqlite'));
      return NativeDatabase(
        dbFile,
        logStatements: logStatements,
      );
    });
    return MyDatabase(executor);
  }
  
  // Fallback (Web atau memory)
  // Catatan: Untuk Web yang sebenarnya, Drift memerlukan setup khusus 
  // menggunakan web worker atau WasmDatabase.
  return MyDatabase(
    NativeDatabase.memory(logStatements: logStatements),
  );
}