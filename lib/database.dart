import 'dart:typed_data';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'models.dart';

/// Database helper untuk Absenku.
/// SQLite lokal, semua data absensi tersimpan permanen di device.
class AbsenkuDB {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  static Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      p.join(dbPath, 'absenku.db'),
      version: 7,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE employees(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            pos TEXT NOT NULL,
            status TEXT NOT NULL,
            time TEXT NOT NULL,
            color TEXT NOT NULL,
            active INTEGER NOT NULL DEFAULT 1,
            email TEXT NOT NULL DEFAULT '',
            sandi TEXT NOT NULL DEFAULT '',
            nip TEXT NOT NULL DEFAULT '',
            telp TEXT NOT NULL DEFAULT '',
            join_date TEXT NOT NULL DEFAULT '',
            rfid_card TEXT NOT NULL DEFAULT ''
          )
        ''');
        await db.execute('''
          CREATE TABLE attendance(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            tgl TEXT NOT NULL,
            masuk TEXT NOT NULL,
            keluar TEXT NOT NULL,
            status TEXT NOT NULL,
            color TEXT NOT NULL,
            verify_method TEXT NOT NULL,
            photo BLOB
          )
        ''');
        await db.execute('''
          CREATE TABLE leave_requests(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            jenis TEXT NOT NULL,
            mulai TEXT NOT NULL,
            selesai TEXT NOT NULL,
            alasan TEXT NOT NULL,
            status TEXT NOT NULL,
            diajukan TEXT NOT NULL,
            lampiran BLOB
          )
        ''');
        await db.execute('''
          CREATE TABLE overtime_requests(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            tgl TEXT NOT NULL,
            mulai TEXT NOT NULL,
            selesai TEXT NOT NULL,
            keterangan TEXT NOT NULL,
            jam REAL NOT NULL,
            status TEXT NOT NULL,
            diajukan TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE notifications(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kategori TEXT NOT NULL,
            judul TEXT NOT NULL,
            isi TEXT NOT NULL,
            target TEXT NOT NULL,
            waktu TEXT NOT NULL,
            dibaca INTEGER NOT NULL DEFAULT 0,
            dari TEXT NOT NULL,
            kanal TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE admin_users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            akses TEXT NOT NULL,
            sandi TEXT NOT NULL DEFAULT '',
            active INTEGER NOT NULL DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE TABLE teaching_schedule(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            guru TEXT NOT NULL,
            hari TEXT NOT NULL,
            jam TEXT NOT NULL,
            kelas TEXT NOT NULL,
            mapel TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE locations(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            alamat TEXT NOT NULL DEFAULT '',
            lat REAL NOT NULL,
            lng REAL NOT NULL,
            radius INTEGER NOT NULL DEFAULT 100,
            tipe TEXT NOT NULL DEFAULT 'sekolah',
            aktif INTEGER NOT NULL DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE TABLE location_requests(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            guru TEXT NOT NULL,
            nama TEXT NOT NULL,
            alamat TEXT NOT NULL DEFAULT '',
            lat REAL NOT NULL,
            lng REAL NOT NULL,
            radius INTEGER NOT NULL DEFAULT 100,
            tipe TEXT NOT NULL DEFAULT 'dinas_luar',
            alasan TEXT NOT NULL DEFAULT '',
            status TEXT NOT NULL DEFAULT 'Menunggu',
            diajukan TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS teaching_schedule(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              guru TEXT NOT NULL,
              hari TEXT NOT NULL,
              jam TEXT NOT NULL,
              kelas TEXT NOT NULL,
              mapel TEXT NOT NULL
            )
          ''');
        }
        if (oldV < 3) {
          await db.execute(
            'ALTER TABLE admin_users ADD COLUMN sandi TEXT NOT NULL DEFAULT ""',
          );
        }
        if (oldV < 4) {
          await db.execute(
            'ALTER TABLE employees ADD COLUMN email TEXT NOT NULL DEFAULT ""',
          );
          await db.execute(
            'ALTER TABLE employees ADD COLUMN sandi TEXT NOT NULL DEFAULT ""',
          );
          await db.execute(
            'ALTER TABLE employees ADD COLUMN nip TEXT NOT NULL DEFAULT ""',
          );
          await db.execute(
            'ALTER TABLE employees ADD COLUMN telp TEXT NOT NULL DEFAULT ""',
          );
          await db.execute(
            'ALTER TABLE employees ADD COLUMN join_date TEXT NOT NULL DEFAULT ""',
          );
        }
        if (oldV < 5) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS locations(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nama TEXT NOT NULL,
              alamat TEXT NOT NULL DEFAULT '',
              lat REAL NOT NULL,
              lng REAL NOT NULL,
              radius INTEGER NOT NULL DEFAULT 100,
              tipe TEXT NOT NULL DEFAULT 'sekolah',
              aktif INTEGER NOT NULL DEFAULT 1
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS location_requests(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              guru TEXT NOT NULL,
              nama TEXT NOT NULL,
              alamat TEXT NOT NULL DEFAULT '',
              lat REAL NOT NULL,
              lng REAL NOT NULL,
              radius INTEGER NOT NULL DEFAULT 100,
              tipe TEXT NOT NULL DEFAULT 'dinas_luar',
              alasan TEXT NOT NULL DEFAULT '',
              status TEXT NOT NULL DEFAULT 'Menunggu',
              diajukan TEXT NOT NULL
            )
          ''');
        }
        if (oldV < 6) {
          await db.execute(
            'ALTER TABLE leave_requests ADD COLUMN lampiran BLOB',
          );
        }
        if (oldV < 7) {
          await db.execute(
            'ALTER TABLE employees ADD COLUMN rfid_card TEXT NOT NULL DEFAULT ""',
          );
        }
      },
    );
  }

  // ===== Employees =====
  static Future<int> insertEmployee(Employee e) async {
    final d = await db;
    return d.insert('employees', {
      'name': e.name,
      'pos': e.pos,
      'status': e.status,
      'time': e.time,
      'color': e.color,
      'active': e.active ? 1 : 0,
      'email': e.email,
      'sandi': e.sandi,
      'nip': e.nip,
      'telp': e.telp,
      'join_date': e.joinDate,
      'rfid_card': e.rfidCard,
    });
  }

  static Future<List<Employee>> getEmployees() async {
    final d = await db;
    final rows = await d.query('employees', orderBy: 'id');
    return rows
        .map(
          (r) => Employee(
            name: r['name'] as String,
            pos: r['pos'] as String,
            status: r['status'] as String,
            time: r['time'] as String,
            color: r['color'] as String,
            active: (r['active'] as int) == 1,
            email: (r['email'] as String?) ?? '',
            sandi: (r['sandi'] as String?) ?? '',
            nip: (r['nip'] as String?) ?? '',
            telp: (r['telp'] as String?) ?? '',
            joinDate: (r['join_date'] as String?) ?? '',
            rfidCard: (r['rfid_card'] as String?) ?? '',
          ),
        )
        .toList();
  }

  static Future<void> updateEmployeeStatus(
    String name,
    String status,
    String time,
    String color,
  ) async {
    final d = await db;
    await d.update(
      'employees',
      {'status': status, 'time': time, 'color': color},
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  static Future<void> toggleEmployeeActive(String name, bool active) async {
    final d = await db;
    await d.update(
      'employees',
      {'active': active ? 1 : 0},
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  static Future<void> updateEmployee(String oldName, Employee e) async {
    final d = await db;
    await d.update(
      'employees',
      {
        'name': e.name,
        'pos': e.pos,
        'status': e.status,
        'time': e.time,
        'color': e.color,
        'active': e.active ? 1 : 0,
        'email': e.email,
        'sandi': e.sandi,
        'nip': e.nip,
        'telp': e.telp,
        'join_date': e.joinDate,
      },
      where: 'name = ?',
      whereArgs: [oldName],
    );
  }

  static Future<void> deleteEmployee(String name) async {
    final d = await db;
    await d.delete('employees', where: 'name = ?', whereArgs: [name]);
  }

  // ===== Attendance (riwayat absensi) =====
  static Future<int> insertAttendance({
    required String name,
    required String tgl,
    required String masuk,
    required String keluar,
    required String status,
    required String color,
    required String verifyMethod,
    Uint8List? photo,
  }) async {
    final d = await db;
    return d.insert('attendance', {
      'name': name,
      'tgl': tgl,
      'masuk': masuk,
      'keluar': keluar,
      'status': status,
      'color': color,
      'verify_method': verifyMethod,
      'photo': photo,
    });
  }

  static Future<List<HistoryItem>> getAttendance({String? name}) async {
    final d = await db;
    final rows = await d.query(
      'attendance',
      where: name != null ? 'name = ?' : null,
      whereArgs: name != null ? [name] : null,
      orderBy: 'id DESC',
    );
    return rows
        .map(
          (r) => HistoryItem(
            r['name'] as String,
            r['tgl'] as String,
            r['masuk'] as String,
            r['keluar'] as String,
            r['status'] as String,
            r['color'] as String,
          ),
        )
        .toList();
  }

  static Future<Uint8List?> getAttendancePhoto(int id) async {
    final d = await db;
    final rows = await d.query(
      'attendance',
      columns: ['photo'],
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) return null;
    final p = rows.first['photo'];
    return p == null ? null : Uint8List.fromList(p as List<int>);
  }

  /// Ambil absen hari ini untuk guru tertentu.
  /// Return (masuk, keluar) atau null jika belum ada.
  static Future<({String masuk, String keluar})?> getTodayAttendance(
    String name,
    String tgl,
  ) async {
    final d = await db;
    final rows = await d.query(
      'attendance',
      where: 'name = ? AND tgl = ?',
      whereArgs: [name, tgl],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return (
      masuk: rows.first['masuk'] as String,
      keluar: rows.first['keluar'] as String,
    );
  }

  /// Ambil semua absen untuk tanggal tertentu.
  static Future<List<Map<String, Object?>>> getAttendanceByDate(
    String tgl,
  ) async {
    final d = await db;
    return d.query(
      'attendance',
      where: 'tgl = ?',
      whereArgs: [tgl],
      orderBy: 'id DESC',
    );
  }

  // ===== Leave Requests =====
  static Future<int> insertLeave(LeaveRequest r) async {
    final d = await db;
    return d.insert('leave_requests', {
      'name': r.name,
      'jenis': r.jenis,
      'mulai': r.mulai,
      'selesai': r.selesai,
      'alasan': r.alasan,
      'status': r.status,
      'diajukan': r.diajukan,
      'lampiran': r.lampiran,
    });
  }

  static Future<List<LeaveRequest>> getLeaves() async {
    final d = await db;
    final rows = await d.query('leave_requests', orderBy: 'id DESC');
    return rows
        .map(
          (r) => LeaveRequest(
            id: r['id'] as int,
            name: r['name'] as String,
            jenis: r['jenis'] as String,
            mulai: r['mulai'] as String,
            selesai: r['selesai'] as String,
            alasan: r['alasan'] as String,
            status: r['status'] as String,
            diajukan: r['diajukan'] as String,
            lampiran: r['lampiran'] as Uint8List?,
          ),
        )
        .toList();
  }

  static Future<void> updateLeaveStatus(int id, String status) async {
    final d = await db;
    await d.update(
      'leave_requests',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===== Overtime Requests =====
  static Future<int> insertOvertime(OvertimeRequest r) async {
    final d = await db;
    return d.insert('overtime_requests', {
      'name': r.name,
      'tgl': r.tgl,
      'mulai': r.mulai,
      'selesai': r.selesai,
      'keterangan': r.keterangan,
      'jam': r.jam,
      'status': r.status,
      'diajukan': r.diajukan,
    });
  }

  static Future<List<OvertimeRequest>> getOvertimes() async {
    final d = await db;
    final rows = await d.query('overtime_requests', orderBy: 'id DESC');
    return rows
        .map(
          (r) => OvertimeRequest(
            id: r['id'] as int,
            name: r['name'] as String,
            tgl: r['tgl'] as String,
            mulai: r['mulai'] as String,
            selesai: r['selesai'] as String,
            keterangan: r['keterangan'] as String,
            jam: (r['jam'] as num).toDouble(),
            status: r['status'] as String,
            diajukan: r['diajukan'] as String,
          ),
        )
        .toList();
  }

  static Future<void> updateOvertimeStatus(int id, String status) async {
    final d = await db;
    await d.update(
      'overtime_requests',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===== Notifications =====
  static Future<int> insertNotification(AppNotification n) async {
    final d = await db;
    return d.insert('notifications', {
      'kategori': n.kategori,
      'judul': n.judul,
      'isi': n.isi,
      'target': n.target,
      'waktu': n.waktu,
      'dibaca': n.dibaca ? 1 : 0,
      'dari': n.dari,
      'kanal': n.kanal?.join(','),
    });
  }

  static Future<List<AppNotification>> getNotifications() async {
    final d = await db;
    final rows = await d.query('notifications', orderBy: 'id DESC');
    return rows
        .map(
          (r) => AppNotification(
            id: r['id'] as int,
            kategori: r['kategori'] as String,
            judul: r['judul'] as String,
            isi: r['isi'] as String,
            target: r['target'] as String,
            waktu: r['waktu'] as String,
            dibaca: (r['dibaca'] as int) == 1,
            dari: r['dari'] as String,
            kanal: (r['kanal'] as String?)
                ?.split(',')
                .where((s) => s.isNotEmpty)
                .toList(),
          ),
        )
        .toList();
  }

  static Future<void> markNotifRead(int id) async {
    final d = await db;
    await d.update(
      'notifications',
      {'dibaca': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> clearNotifications() async {
    final d = await db;
    await d.delete('notifications');
  }

  // ===== Admin Users =====
  static Future<int> insertAdmin(AdminUser a) async {
    final d = await db;
    return d.insert('admin_users', {
      'name': a.name,
      'email': a.email,
      'akses': a.akses,
      'sandi': a.sandi,
      'active': a.active ? 1 : 0,
    });
  }

  static Future<List<AdminUser>> getAdmins() async {
    final d = await db;
    final rows = await d.query('admin_users', orderBy: 'id');
    return rows
        .map(
          (r) => AdminUser(
            id: r['id'] as int,
            name: r['name'] as String,
            email: r['email'] as String,
            akses: r['akses'] as String,
            sandi: (r['sandi'] as String?) ?? '',
            active: (r['active'] as int) == 1,
          ),
        )
        .toList();
  }

  static Future<void> toggleAdminActive(int id, bool active) async {
    final d = await db;
    await d.update(
      'admin_users',
      {'active': active ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> deleteAdmin(int id) async {
    final d = await db;
    await d.delete('admin_users', where: 'id = ?', whereArgs: [id]);
  }

  // ===== Teaching Schedule =====
  static Future<int> insertSchedule(TeachingSchedule s) async {
    final d = await db;
    return d.insert('teaching_schedule', {
      'guru': s.guru,
      'hari': s.hari,
      'jam': s.jam,
      'kelas': s.kelas,
      'mapel': s.mapel,
    });
  }

  static Future<List<TeachingSchedule>> getSchedules({String? guru}) async {
    final d = await db;
    final rows = await d.query(
      'teaching_schedule',
      where: guru != null ? 'guru = ?' : null,
      whereArgs: guru != null ? [guru] : null,
      orderBy: 'id',
    );
    return rows
        .map(
          (r) => TeachingSchedule(
            id: r['id'] as int,
            guru: r['guru'] as String,
            hari: r['hari'] as String,
            jam: r['jam'] as String,
            kelas: r['kelas'] as String,
            mapel: r['mapel'] as String,
          ),
        )
        .toList();
  }

  static Future<void> updateSchedule(TeachingSchedule s) async {
    final d = await db;
    await d.update(
      'teaching_schedule',
      {
        'guru': s.guru,
        'hari': s.hari,
        'jam': s.jam,
        'kelas': s.kelas,
        'mapel': s.mapel,
      },
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  static Future<void> deleteSchedule(int id) async {
    final d = await db;
    await d.delete('teaching_schedule', where: 'id = ?', whereArgs: [id]);
  }

  // ===== Locations (geofence) =====
  static Future<int> insertLocation(AbsenLocation loc) async {
    final d = await db;
    return d.insert('locations', {
      'nama': loc.nama,
      'alamat': loc.alamat,
      'lat': loc.lat,
      'lng': loc.lng,
      'radius': loc.radius,
      'tipe': loc.tipe,
      'aktif': loc.aktif ? 1 : 0,
    });
  }

  static Future<List<AbsenLocation>> getLocations() async {
    final d = await db;
    final rows = await d.query('locations', orderBy: 'id');
    return rows
        .map(
          (r) => AbsenLocation(
            id: r['id'] as int,
            nama: r['nama'] as String,
            alamat: (r['alamat'] as String?) ?? '',
            lat: (r['lat'] as num).toDouble(),
            lng: (r['lng'] as num).toDouble(),
            radius: r['radius'] as int,
            tipe: (r['tipe'] as String?) ?? 'sekolah',
            aktif: (r['aktif'] as int) == 1,
          ),
        )
        .toList();
  }

  static Future<void> updateLocation(AbsenLocation loc) async {
    final d = await db;
    await d.update(
      'locations',
      {
        'nama': loc.nama,
        'alamat': loc.alamat,
        'lat': loc.lat,
        'lng': loc.lng,
        'radius': loc.radius,
        'tipe': loc.tipe,
        'aktif': loc.aktif ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [loc.id],
    );
  }

  static Future<void> deleteLocation(int id) async {
    final d = await db;
    await d.delete('locations', where: 'id = ?', whereArgs: [id]);
  }

  // ===== Location Requests (dinas luar / custom) =====
  static Future<int> insertLocationRequest(LocationRequest req) async {
    final d = await db;
    return d.insert('location_requests', {
      'guru': req.guru,
      'nama': req.nama,
      'alamat': req.alamat,
      'lat': req.lat,
      'lng': req.lng,
      'radius': req.radius,
      'tipe': req.tipe,
      'alasan': req.alasan,
      'status': req.status,
      'diajukan': req.diajukan,
    });
  }

  static Future<List<LocationRequest>> getLocationRequests() async {
    final d = await db;
    final rows = await d.query('location_requests', orderBy: 'id DESC');
    return rows
        .map(
          (r) => LocationRequest(
            id: r['id'] as int,
            guru: r['guru'] as String,
            nama: r['nama'] as String,
            alamat: (r['alamat'] as String?) ?? '',
            lat: (r['lat'] as num).toDouble(),
            lng: (r['lng'] as num).toDouble(),
            radius: r['radius'] as int,
            tipe: (r['tipe'] as String?) ?? 'dinas_luar',
            alasan: (r['alasan'] as String?) ?? '',
            status: r['status'] as String,
            diajukan: r['diajukan'] as String,
          ),
        )
        .toList();
  }

  static Future<void> updateLocationRequestStatus(int id, String status) async {
    final d = await db;
    await d.update(
      'location_requests',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===== Instansi (persist via SharedPreferences) =====
  static Future<Map<String, dynamic>> getInstansi() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'nama': prefs.getString('instansi_nama') ?? 'SMK Negeri 1 Jakarta',
      'alamat': prefs.getString('instansi_alamat') ?? '',
      'lat': prefs.getDouble('instansi_lat'),
      'lng': prefs.getDouble('instansi_lng'),
      'radius': prefs.getInt('instansi_radius') ?? 100,
    };
  }

  static Future<void> saveInstansi({
    required String nama,
    required String alamat,
    required double lat,
    required double lng,
    required int radius,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('instansi_nama', nama);
    await prefs.setString('instansi_alamat', alamat);
    await prefs.setDouble('instansi_lat', lat);
    await prefs.setDouble('instansi_lng', lng);
    await prefs.setInt('instansi_radius', radius);
  }

  // ===== Seed mock data (only once per install) =====
  static Future<void> seedIfEmpty() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('db_seeded') == true) return;

    for (final e in mockEmployees) {
      await insertEmployee(e);
    }
    for (final r in mockLeaves) {
      await insertLeave(r);
    }
    for (final r in mockOvertime) {
      await insertOvertime(r);
    }
    for (final n in mockNotifications) {
      await insertNotification(n);
    }
    for (final a in mockAdmins) {
      await insertAdmin(a);
    }
    for (final s in mockSchedule) {
      await insertSchedule(s);
    }

    await prefs.setBool('db_seeded', true);
  }
}
