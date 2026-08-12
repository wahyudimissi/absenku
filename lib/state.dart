import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'database.dart';
import 'models.dart';

enum Screen {
  login,
  register,
  registerConfirm,
  lupaSandi,
  lupaSandiConfirm,
  empHome,
  empAbsen,
  empVerify,
  empConfirm,
  empLokasi,
  empIzin,
  empIzinConfirm,
  empLembur,
  empLemburConfirm,
  empJadwalMengajar,
  empRiwayat,
  empProfil,
  empUbahSandi,
  empUbahSandiConfirm,
  empNotifikasi,
  adminHome,
  adminIzin,
  adminKaryawan,
  adminTambahGuru,
  adminLaporan,
  adminLaporanUnduhConfirm,
  adminProfil,
  adminNotifikasi,
  adminNotifConfirm,
  adminKelolaAdmin,
  adminTambahAdmin,
  adminJadwal,
  adminTambahJadwal,
  adminEditGuru,
  adminLokasi,
  adminTambahLokasi,
  adminEditLokasi,
  adminLokasiRequest,
  empLokasiRequest,
  empLokasiRequestConfirm,
  empPinLokasi,
  adminRfid,
}

class AppState extends ChangeNotifier {
  Screen screen = Screen.login;
  String role = 'karyawan'; // 'karyawan' | 'admin'
  String loginRole = 'karyawan';
  String? loginError;
  String? sandiError;
  String currentAdminEmail = '';
  Employee? currentGuru;

  String absenMasuk = '';
  String absenKeluar = '';
  String verifyMethod = 'selfie';
  bool darkMode = false;
  Uint8List? selfiePhoto;

  String izinJenis = 'Sakit';
  LeaveRequest? lastIzin;
  OvertimeRequest? lastLembur;
  AppNotification? lastNotif;

  String notifKategori = 'Umum';
  String notifFilter = 'Semua';
  int? expandedNotif;

  String laporanPeriode = 'Agustus 2026';
  bool showPeriodePicker = false;

  bool kirimEmail = true;
  bool kirimSms = false;
  bool kirimAplikasi = true;

  String instansiNama = 'SMK Negeri 1 Jakarta';
  String instansiAlamat = '';
  double? instansiLat;
  double? instansiLng;
  int instansiRadius = 100;
  bool editInstansi = false;

  /// Logo sekolah/instansi yang diunggah admin (bytes gambar).
  Uint8List? logoSekolah;

  void setLogoSekolah(Uint8List? bytes) {
    logoSekolah = bytes;
    notifyListeners();
  }

  void setEditInstansi(bool v) {
    editInstansi = v;
    notifyListeners();
  }

  String izinFilter = 'Semua';
  String karyawanSearch = '';
  String karyawanFilter = 'Semua';

  List<Employee> employees = List.of(mockEmployees);
  List<HistoryItem> history = List.of(mockHistory);
  List<AppNotification> notifications = List.of(mockNotifications);
  List<OvertimeRequest> overtimeRequests = List.of(mockOvertime);
  List<LeaveRequest> leaveRequests = List.of(mockLeaves);
  List<AdminUser> adminUsers = List.of(mockAdmins);
  List<TeachingSchedule> schedules = List.of(mockSchedule);
  List<GuruRegistration> pendingRegistrations = [];
  List<AbsenLocation> locations = [];
  List<LocationRequest> locationRequests = [];
  int? editingLocationIndex;
  String jadwalFilter = 'Semua';
  String jadwalHari = 'Senin';

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await AbsenkuDB.seedIfEmpty();
    employees = await AbsenkuDB.getEmployees();
    history = await AbsenkuDB.getAttendance();
    leaveRequests = await AbsenkuDB.getLeaves();
    overtimeRequests = await AbsenkuDB.getOvertimes();
    notifications = await AbsenkuDB.getNotifications();
    adminUsers = await AbsenkuDB.getAdmins();
    schedules = await AbsenkuDB.getSchedules();
    locations = await AbsenkuDB.getLocations();
    locationRequests = await AbsenkuDB.getLocationRequests();

    // Load instansi from persistent storage
    final instansi = await AbsenkuDB.getInstansi();
    instansiNama = instansi['nama'] as String;
    instansiAlamat = instansi['alamat'] as String;
    instansiLat = instansi['lat'] as double?;
    instansiLng = instansi['lng'] as double?;
    instansiRadius = instansi['radius'] as int;

    notifyListeners();
  }

  void setJadwalFilter(String f) {
    jadwalFilter = f;
    notifyListeners();
  }

  void setJadwalHari(String h) {
    jadwalHari = h;
    notifyListeners();
  }

  List<TeachingSchedule> get filteredSchedules {
    var list = schedules;
    if (jadwalFilter != 'Semua') {
      list = list.where((s) => s.guru == jadwalFilter).toList();
    }
    return list.where((s) => s.hari == jadwalHari).toList();
  }

  Future<void> submitJadwal({
    required String guru,
    required String hari,
    required String jam,
    required String kelas,
    required String mapel,
  }) async {
    final s = TeachingSchedule(
      guru: guru,
      hari: hari,
      jam: jam,
      kelas: kelas,
      mapel: mapel,
    );
    await AbsenkuDB.insertSchedule(s);
    schedules = await AbsenkuDB.getSchedules();
    notifyListeners();
  }

  Future<void> updateJadwal(TeachingSchedule s) async {
    await AbsenkuDB.updateSchedule(s);
    schedules = await AbsenkuDB.getSchedules();
    notifyListeners();
  }

  Future<void> deleteJadwal(int id) async {
    await AbsenkuDB.deleteSchedule(id);
    schedules = schedules.where((s) => s.id != id).toList();
    notifyListeners();
  }

  void go(Screen s) {
    screen = s;
    notifyListeners();
  }

  void setRole(String r) {
    loginRole = r;
    loginError = null;
    notifyListeners();
  }

  Future<void> doLogin(String email, String sandi) async {
    if (loginRole == 'karyawan') {
      final guru = employees.cast<Employee?>().firstWhere(
        (e) => e?.email == email.trim(),
        orElse: () => null,
      );
      if (guru == null) {
        loginError = 'Email guru tidak ditemukan.';
        notifyListeners();
        return;
      }
      if (!guru.active) {
        loginError =
            'Akun Anda nonaktif. Silakan hubungi Admin/HRD untuk mengaktifkan kembali.';
        notifyListeners();
        return;
      }
      if (guru.sandi != sandi) {
        loginError = 'Email atau kata sandi salah.';
        notifyListeners();
        return;
      }
      currentGuru = guru;
      // Load status absen hari ini dari DB
      final todayStr = _todayStr();
      final today = await AbsenkuDB.getTodayAttendance(guru.name, todayStr);
      if (today != null) {
        absenMasuk = today.masuk == '-' || today.masuk.isEmpty
            ? ''
            : today.masuk;
        absenKeluar = today.keluar == '-' || today.keluar.isEmpty
            ? ''
            : today.keluar;
      } else {
        absenMasuk = '';
        absenKeluar = '';
      }
      await AbsenkuDB.clearNotifications();
      notifications = [];
    } else {
      final admin = adminUsers.cast<AdminUser?>().firstWhere(
        (a) => a?.email == email,
        orElse: () => null,
      );
      if (admin == null) {
        loginError = 'Email admin tidak ditemukan.';
        notifyListeners();
        return;
      }
      if (!admin.active) {
        loginError = 'Akun admin nonaktif. Hubungi superadmin.';
        notifyListeners();
        return;
      }
      if (admin.sandi != sandi) {
        loginError = 'Email atau kata sandi salah.';
        notifyListeners();
        return;
      }
      currentAdminEmail = email;
    }
    loginError = null;
    role = loginRole;
    go(role == 'admin' ? Screen.adminHome : Screen.empHome);
  }

  void doLogout() {
    loginError = null;
    currentGuru = null;
    absenMasuk = '';
    absenKeluar = '';
    selfiePhoto = null;
    go(Screen.login);
  }

  void punchIn() {
    final now = DateTime.now();
    final t =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    if (absenMasuk.isEmpty) {
      absenMasuk = t;
    } else if (absenKeluar.isEmpty) {
      absenKeluar = t;
    }
  }

  void setVerifyMethod(String m) {
    verifyMethod = m;
    notifyListeners();
  }

  void toggleDark() {
    darkMode = !darkMode;
    notifyListeners();
  }

  Future<void> confirmVerify() async {
    if (verifyMethod == 'selfie') {
      final picker = ImagePicker();
      final x = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );
      if (x == null) return; // user batal
      selfiePhoto = await x.readAsBytes();
      notifyListeners();
    } else if (verifyMethod == 'finger') {
      final auth = LocalAuthentication();
      bool ok = false;
      try {
        final canCheck = await auth.canCheckBiometrics;
        final isDeviceSupported = await auth.isDeviceSupported();
        if (!canCheck || !isDeviceSupported) {
          loginError =
              'Biometrik tidak tersedia. Daftarkan sidik jari di pengaturan perangkat.';
          notifyListeners();
          return;
        }
        ok = await auth.authenticate(
          localizedReason: 'Tempelkan jari untuk verifikasi absen',
          biometricOnly: true,
        );
      } on PlatformException catch (_) {
        ok = false;
      }
      if (!ok) {
        loginError = 'Verifikasi sidik jari gagal atau dibatalkan.';
        notifyListeners();
        return;
      }
    }
    // qr: handled by scanner widget before calling this

    // Geofence check: pastikan guru dalam radius lokasi absen
    if (hasActiveLokasi) {
      final pos = await getCurrentPosition();
      if (pos == null) {
        loginError =
            'Tidak dapat mengakses GPS. Aktifkan lokasi dan beri izin.';
        notifyListeners();
        return;
      }
      final dalamRadius = cekDalamRadius(pos.lat, pos.lng);
      if (dalamRadius == null) {
        final allRadii = <int>[
          if (instansiLat != null && instansiLng != null) instansiRadius,
          ...locations.where((l) => l.aktif).map((l) => l.radius),
        ];
        final minR = allRadii.reduce((a, b) => a < b ? a : b);
        loginError =
            'Anda berada di luar radius absen (batas ${minR}m dari titik lokasi). Pergilah ke lokasi sekolah/dinas yang terdaftar.';
        notifyListeners();
        return;
      }
    }

    punchIn();
    // Simpan ke database
    final now = DateTime.now();
    final tgl =
        '${_hari(now.weekday)}, ${now.day} ${_bulan(now.month)} ${now.year}';
    final isMasuk = absenKeluar.isEmpty;
    final jam = isMasuk ? absenMasuk : absenKeluar;
    final status = isMasuk
        ? (now.hour > 8 ? 'Terlambat' : 'Tepat Waktu')
        : 'Pulang';
    final color = status == 'Terlambat' ? 'warning' : 'success';
    final guruName = currentGuru?.name ?? '';
    await AbsenkuDB.insertAttendance(
      name: guruName,
      tgl: tgl,
      masuk: absenMasuk,
      keluar: absenKeluar,
      status: status,
      color: color,
      verifyMethod: verifyMethod,
      photo: selfiePhoto,
    );
    history = await AbsenkuDB.getAttendance();
    await AbsenkuDB.updateEmployeeStatus(guruName, status, jam, color);
    employees = await AbsenkuDB.getEmployees();
    go(Screen.empConfirm);
  }

  String methodLabel(String m) {
    return {
      'selfie': 'Selfie + GPS',
      'qr': 'QR Code',
      'finger': 'Fingerprint',
    }[m]!;
  }

  /// Absen via RFID card — dipanggil dari halaman admin (mesin external).
  /// UID kartu dicocokkan ke guru, lalu catat absen masuk/keluar.
  String? rfidMessage;
  String? rfidLastError;

  Future<void> absenRfid(String uid) async {
    rfidMessage = null;
    rfidLastError = null;
    final guru = employees.where((e) => e.rfidCard == uid).toList();
    if (guru.isEmpty) {
      rfidLastError = 'Kartu RFID "$uid" tidak terdaftar ke guru mana pun.';
      notifyListeners();
      return;
    }
    final e = guru.first;
    if (!e.active) {
      rfidLastError = 'Akun ${e.name} nonaktif. Tidak dapat absen.';
      notifyListeners();
      return;
    }
    // Geofence check: pastikan perangkat dalam radius lokasi absen
    if (hasActiveLokasi) {
      final pos = await getCurrentPosition();
      if (pos == null) {
        rfidLastError =
            'Tidak dapat mengakses GPS. Aktifkan lokasi dan beri izin.';
        notifyListeners();
        return;
      }
      final dalamRadius = cekDalamRadius(pos.lat, pos.lng);
      if (dalamRadius == null) {
        final allRadii = <int>[
          if (instansiLat != null && instansiLng != null) instansiRadius,
          ...locations.where((l) => l.aktif).map((l) => l.radius),
        ];
        final minR = allRadii.reduce((a, b) => a < b ? a : b);
        rfidLastError =
            'Anda berada di luar radius absen (batas ${minR}m dari titik lokasi). Pergilah ke lokasi sekolah/dinas yang terdaftar.';
        notifyListeners();
        return;
      }
    }

    final now = DateTime.now();
    final tgl =
        '${_hari(now.weekday)}, ${now.day} ${_bulan(now.month)} ${now.year}';
    final jam =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final isMasuk = e.time == '-' || e.time.isEmpty;
    final masukJam = isMasuk ? jam : e.time; // preserve jam masuk asli
    final status = isMasuk
        ? (now.hour > 8 ? 'Terlambat' : 'Tepat Waktu')
        : 'Pulang';
    final color = status == 'Terlambat' ? 'warning' : 'success';
    if (isMasuk) {
      e.status = status;
      e.time = jam;
      e.color = color;
    } else {
      e.status = 'Pulang';
      e.time = '${e.time} / $jam';
      e.color = 'success';
    }
    await AbsenkuDB.updateEmployeeStatus(e.name, status, jam, color);
    await AbsenkuDB.insertAttendance(
      name: e.name,
      tgl: tgl,
      masuk: masukJam,
      keluar: isMasuk ? '-' : jam,
      status: status,
      color: color,
      verifyMethod: 'rfid',
      photo: null,
    );
    history = await AbsenkuDB.getAttendance();
    employees = await AbsenkuDB.getEmployees();
    // Sinkronkan currentGuru & absenMasuk/absenKeluar jika guru yang
    // di-RFID sedang login, agar home screen-nya langsung update.
    if (currentGuru?.name == e.name) {
      currentGuru = employees.firstWhere((g) => g.name == e.name);
      if (isMasuk) {
        absenMasuk = jam;
      } else {
        absenKeluar = jam;
      }
    }
    rfidMessage =
        '${e.name} — absen ${isMasuk ? "masuk" : "keluar"} $jam ($status)';
    notifyListeners();
  }

  void setIzinJenis(String j) {
    izinJenis = j;
    notifyListeners();
  }

  Future<void> submitIzin(
    String mulai,
    String selesai,
    String alasan, {
    Uint8List? lampiran,
  }) async {
    final req = LeaveRequest(
      id: DateTime.now().millisecondsSinceEpoch,
      name: currentGuru?.name ?? '',
      jenis: izinJenis,
      mulai: mulai.isEmpty ? '5 Agu 2026' : mulai,
      selesai: selesai.isEmpty ? mulai : selesai,
      alasan: alasan.isEmpty ? '(tidak diisi)' : alasan,
      status: 'Menunggu',
      diajukan: 'Baru saja',
      lampiran: lampiran,
    );
    leaveRequests.insert(0, req);
    lastIzin = req;
    await AbsenkuDB.insertLeave(req);
    go(Screen.empIzinConfirm);
  }

  void approveLeave(int id, String status) {
    final r = leaveRequests.firstWhere((r) => r.id == id);
    r.status = status;
    AbsenkuDB.updateLeaveStatus(id, status);
    notifyListeners();
  }

  Future<void> submitLembur(
    String tgl,
    String mulai,
    String selesai,
    String keterangan,
  ) async {
    final jam = hitungJamLembur(mulai, selesai);
    final req = OvertimeRequest(
      id: DateTime.now().millisecondsSinceEpoch,
      name: currentGuru?.name ?? '',
      tgl: tgl.isEmpty ? '2026-08-05' : tgl,
      mulai: mulai.isEmpty ? '17:00' : mulai,
      selesai: selesai.isEmpty ? '18:00' : selesai,
      keterangan: keterangan.isEmpty ? '(tidak diisi)' : keterangan,
      jam: jam,
      status: 'Menunggu',
      diajukan: 'Baru saja',
    );
    overtimeRequests.insert(0, req);
    lastLembur = req;
    await AbsenkuDB.insertOvertime(req);
    go(Screen.empLemburConfirm);
  }

  String totalJamLembur(String status) {
    final guruName = currentGuru?.name ?? '';
    final sum = overtimeRequests
        .where((r) => r.name == guruName && r.status == status)
        .fold(0.0, (s, r) => s + r.jam);
    return sum.toStringAsFixed(1);
  }

  void submitUbahSandi(String lama, String baru, String konfirmasi) {
    if (lama.isEmpty || baru.isEmpty || konfirmasi.isEmpty) {
      sandiError = 'Semua kolom wajib diisi.';
      notifyListeners();
      return;
    }
    if (baru.length < 8) {
      sandiError = 'Kata sandi baru minimal 8 karakter.';
      notifyListeners();
      return;
    }
    if (baru != konfirmasi) {
      sandiError = 'Konfirmasi kata sandi baru tidak cocok.';
      notifyListeners();
      return;
    }
    sandiError = null;
    go(Screen.empUbahSandiConfirm);
  }

  void setNotifKategori(String k) {
    notifKategori = k;
    notifyListeners();
  }

  void setNotifFilter(String f) {
    notifFilter = f;
    notifyListeners();
  }

  void toggleKirimChannel(String ch) {
    if (ch == 'aplikasi') {
      kirimAplikasi = !kirimAplikasi;
    }
    if (ch == 'email') {
      kirimEmail = !kirimEmail;
    }
    if (ch == 'sms') {
      kirimSms = !kirimSms;
    }
    notifyListeners();
  }

  void toggleNotifRead(int id) {
    final n = notifications.firstWhere((n) => n.id == id);
    n.dibaca = true;
    expandedNotif = expandedNotif == id ? null : id;
    AbsenkuDB.markNotifRead(id);
    notifyListeners();
  }

  Future<void> submitNotif(String judul, String isi, String target) async {
    if (!kirimAplikasi && !kirimEmail && !kirimSms) {
      return;
    }
    final kanal = <String>[];
    if (kirimAplikasi) {
      kanal.add('Aplikasi');
    }
    if (kirimEmail) {
      kanal.add('Email');
    }
    if (kirimSms) {
      kanal.add('SMS/WhatsApp');
    }
    final notif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      kategori: notifKategori,
      judul: judul.isEmpty ? '(tanpa judul)' : judul,
      isi: isi.isEmpty ? '(tidak ada isi)' : isi,
      target: target.isEmpty ? 'Semua Guru' : target,
      waktu: 'Baru saja',
      dibaca: false,
      dari: 'Admin',
      kanal: kanal,
    );
    notifications.insert(0, notif);
    lastNotif = notif;
    await AbsenkuDB.insertNotification(notif);
    go(Screen.adminNotifConfirm);
  }

  void toggleAdminActive(int i) {
    adminUsers[i].active = !adminUsers[i].active;
    AbsenkuDB.toggleAdminActive(adminUsers[i].id, adminUsers[i].active);
    notifyListeners();
  }

  void deleteAdmin(int i) {
    AbsenkuDB.deleteAdmin(adminUsers[i].id);
    adminUsers.removeAt(i);
    notifyListeners();
  }

  void submitAdmin(
    String nama,
    String email,
    String sandi,
    List<String> akses,
  ) {
    final a = AdminUser(
      id: DateTime.now().millisecondsSinceEpoch,
      name: nama.isEmpty ? '(tanpa nama)' : nama,
      email: email.isEmpty ? '-' : email,
      akses: akses.isEmpty ? 'Kelola Guru' : akses.join(', '),
      sandi: sandi,
      active: true,
    );
    adminUsers.insert(0, a);
    AbsenkuDB.insertAdmin(a);
    go(Screen.adminKelolaAdmin);
  }

  void submitKaryawan(
    String nama,
    String jabatan,
    String email,
    String sandi, {
    String nip = '',
    String telp = '',
    String rfidCard = '',
  }) {
    final e = Employee(
      name: nama,
      pos: jabatan.isEmpty ? '-' : jabatan,
      status: 'Alpha',
      time: '-',
      color: 'danger',
      active: true,
      email: email,
      sandi: sandi,
      nip: nip,
      telp: telp,
      rfidCard: rfidCard,
      joinDate:
          '${DateTime.now().day} ${_bulan(DateTime.now().month)} ${DateTime.now().year}',
    );
    employees.add(e);
    AbsenkuDB.insertEmployee(e);
    karyawanFilter = 'Semua';
    karyawanSearch = '';
    go(Screen.adminKaryawan);
  }

  /// Guru mendaftar → data masuk pendingRegistrations + notifikasi ke admin.
  void submitRegister({
    required String nama,
    required String nip,
    required String email,
    required String telp,
    required String jabatan,
    required String sandi,
  }) {
    final reg = GuruRegistration(
      id: DateTime.now().millisecondsSinceEpoch,
      nama: nama,
      nip: nip,
      email: email,
      telp: telp,
      jabatan: jabatan,
      sandi: sandi,
      status: 'pending',
    );
    pendingRegistrations.add(reg);

    final notif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      kategori: 'Pendaftaran',
      judul: 'Pendaftaran Guru Baru',
      isi:
          '$nama (${email.isEmpty ? nip : email}) mendaftar sebagai guru. Perlu persetujuan untuk aktivasi akun.',
      target: 'Admin',
      waktu: 'Baru saja',
      dibaca: false,
      dari: 'Sistem',
    );
    notifications.insert(0, notif);
    AbsenkuDB.insertNotification(notif);

    notifyListeners();
    go(Screen.registerConfirm);
  }

  /// Admin menyetujui pendaftaran → guru aktif, bisa login.
  void approveRegistration(int i) {
    final reg = pendingRegistrations[i];
    final e = Employee(
      name: reg.nama,
      pos: reg.jabatan.isEmpty ? '-' : reg.jabatan,
      status: 'Alpha',
      time: '-',
      color: 'muted',
      active: true,
      email: reg.email,
      sandi: reg.sandi,
      nip: reg.nip,
      telp: reg.telp,
      joinDate:
          '${DateTime.now().day} ${_bulan(DateTime.now().month)} ${DateTime.now().year}',
    );
    employees.add(e);
    AbsenkuDB.insertEmployee(e);
    reg.status = 'approved';
    pendingRegistrations.removeAt(i);
    notifyListeners();
  }

  /// Admin menolak pendaftaran.
  void rejectRegistration(int i) {
    pendingRegistrations[i].status = 'rejected';
    pendingRegistrations.removeAt(i);
    notifyListeners();
  }

  void togglePeriodePicker() {
    showPeriodePicker = !showPeriodePicker;
    notifyListeners();
  }

  void terapkanPeriode(String p) {
    laporanPeriode = p;
    showPeriodePicker = false;
    notifyListeners();
  }

  void toggleEmployeeActive(int i) {
    employees[i].active = !employees[i].active;
    AbsenkuDB.toggleEmployeeActive(employees[i].name, employees[i].active);
    notifyListeners();
  }

  void deleteEmployee(int i) {
    final name = employees[i].name;
    AbsenkuDB.deleteEmployee(name);
    employees.removeAt(i);
    notifyListeners();
  }

  int? editingEmployeeIndex;

  void startEditEmployee(int i) {
    editingEmployeeIndex = i;
    go(Screen.adminEditGuru);
  }

  Future<void> submitEditKaryawan(
    String nama,
    String jabatan,
    String email,
    String sandi,
  ) async {
    if (editingEmployeeIndex == null) return;
    final old = employees[editingEmployeeIndex!];
    final e = Employee(
      name: nama,
      pos: jabatan.isEmpty ? '-' : jabatan,
      status: old.status,
      time: old.time,
      color: old.color,
      active: old.active,
      email: email,
      sandi: sandi,
      nip: old.nip,
      telp: old.telp,
      joinDate: old.joinDate,
    );
    await AbsenkuDB.updateEmployee(old.name, e);
    employees[editingEmployeeIndex!] = e;
    editingEmployeeIndex = null;
    go(Screen.adminKaryawan);
  }

  void setIzinFilter(String f) {
    izinFilter = f;
    notifyListeners();
  }

  void setKaryawanFilter(String f) {
    karyawanFilter = f;
    notifyListeners();
  }

  void setKaryawanSearch(String v) {
    karyawanSearch = v;
    notifyListeners();
  }

  void simpanInstansi(String v) {
    if (v.isNotEmpty) {
      instansiNama = v;
      AbsenkuDB.saveInstansi(
        nama: v,
        alamat: instansiAlamat,
        lat: instansiLat ?? -6.2088,
        lng: instansiLng ?? 106.8456,
        radius: instansiRadius,
      );
    }
    editInstansi = false;
    notifyListeners();
  }

  void simpanInstansiLengkap({
    required String nama,
    required String alamat,
    required double lat,
    required double lng,
    required int radius,
  }) {
    instansiNama = nama.isEmpty ? instansiNama : nama;
    instansiAlamat = alamat;
    instansiLat = lat;
    instansiLng = lng;
    instansiRadius = radius;
    editInstansi = false;
    AbsenkuDB.saveInstansi(
      nama: instansiNama,
      alamat: instansiAlamat,
      lat: lat,
      lng: lng,
      radius: radius,
    );
    notifyListeners();
  }

  void batalEditInstansi() {
    editInstansi = false;
    notifyListeners();
  }

  int get unreadNotif => notifications.where((n) => !n.dibaca).length;

  /// Statistik absen hari ini: hadir, terlambat, izin, alpha.
  ({int hadir, int terlambat, int izin, int alpha}) get todayStats {
    final todayStr = _todayStr();
    final todayNames = <String>{};
    var hadir = 0;
    var terlambat = 0;
    for (final h in history) {
      if (h.tgl == todayStr) {
        todayNames.add(h.name);
        if (h.status == 'Terlambat') {
          terlambat++;
        } else if (h.status == 'Tepat Waktu' || h.status == 'Hadir') {
          hadir++;
        }
      }
    }
    // Izin: guru yang punya leave request hari ini
    final izinNames = <String>{};
    for (final r in leaveRequests) {
      if (r.status == 'Disetujui' && !todayNames.contains(r.name)) {
        izinNames.add(r.name);
      }
    }
    final totalGuru = employees.where((e) => e.active).length;
    final alpha = totalGuru - todayNames.length - izinNames.length;
    return (
      hadir: hadir,
      terlambat: terlambat,
      izin: izinNames.length,
      alpha: alpha < 0 ? 0 : alpha,
    );
  }

  // ===== Location (geofence) management =====

  /// Cari alamat → koordinat via geocoding.
  Future<({double lat, double lng, String address})?> geocodeAddress(
    String alamat,
  ) async {
    try {
      final results = await Geocoding().locationFromAddress(alamat);
      if (results.isEmpty) return null;
      final f = results.first;
      return (lat: f.latitude, lng: f.longitude, address: alamat);
    } catch (_) {
      return null;
    }
  }

  /// Ambil koordinat GPS device saat ini.
  Future<({double lat, double lng, double accuracy})?>
  getCurrentPosition() async {
    try {
      final service = await Geolocator.isLocationServiceEnabled();
      if (!service) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return null;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (lat: pos.latitude, lng: pos.longitude, accuracy: pos.accuracy);
    } catch (_) {
      return null;
    }
  }

  /// Reverse geocode: koordinat → alamat.
  Future<String> reverseGeocode(double lat, double lng) async {
    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return '';
      final p = placemarks.first;
      final parts = [
        p.street,
        p.subLocality,
        p.locality,
        p.administrativeArea,
      ].where((s) => s != null && s.isNotEmpty);
      return parts.join(', ');
    } catch (_) {
      return '';
    }
  }

  /// Jarak meter antara 2 titik (Haversine).
  double jarakMeter(double lat1, double lng1, double lat2, double lng2) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
  }

  /// Apakah ada lokasi absen aktif (instansi atau lokasi tambahan).
  bool get hasActiveLokasi =>
      locations.where((l) => l.aktif).isNotEmpty ||
      (instansiLat != null && instansiLng != null);

  /// Cek apakah posisi guru berada dalam radius lokasi manapun yang aktif.
  /// Return lokasi yang cocok, atau null jika di luar semua radius.
  AbsenLocation? cekDalamRadius(double lat, double lng) {
    // Cek lokasi instansi (lokasi utama sekolah)
    if (instansiLat != null && instansiLng != null) {
      final d = jarakMeter(lat, lng, instansiLat!, instansiLng!);
      if (d <= instansiRadius) {
        return AbsenLocation(
          nama: instansiNama,
          lat: instansiLat!,
          lng: instansiLng!,
          radius: instansiRadius,
          tipe: 'sekolah',
        );
      }
    }
    // Cek lokasi absen tambahan
    for (final loc in locations.where((l) => l.aktif)) {
      final d = jarakMeter(lat, lng, loc.lat, loc.lng);
      if (d <= loc.radius) return loc;
    }
    return null;
  }

  /// Admin: tambah lokasi absen baru.
  Future<void> submitLokasi(
    String nama,
    String alamat,
    double lat,
    double lng, {
    int radius = 100,
    String tipe = 'sekolah',
  }) async {
    final loc = AbsenLocation(
      nama: nama,
      alamat: alamat,
      lat: lat,
      lng: lng,
      radius: radius,
      tipe: tipe,
      aktif: true,
    );
    await AbsenkuDB.insertLocation(loc);
    locations = await AbsenkuDB.getLocations();
    go(Screen.adminLokasi);
  }

  /// Admin: edit lokasi.
  void startEditLokasi(int i) {
    editingLocationIndex = i;
    go(Screen.adminEditLokasi);
  }

  Future<void> submitEditLokasi(
    String nama,
    String alamat,
    double lat,
    double lng, {
    int radius = 100,
    String tipe = 'sekolah',
  }) async {
    if (editingLocationIndex == null) return;
    final old = locations[editingLocationIndex!];
    final loc = AbsenLocation(
      id: old.id,
      nama: nama,
      alamat: alamat,
      lat: lat,
      lng: lng,
      radius: radius,
      tipe: tipe,
      aktif: old.aktif,
    );
    await AbsenkuDB.updateLocation(loc);
    locations = await AbsenkuDB.getLocations();
    editingLocationIndex = null;
    go(Screen.adminLokasi);
  }

  void toggleLokasiActive(int i) {
    locations[i].aktif = !locations[i].aktif;
    AbsenkuDB.updateLocation(locations[i]);
    notifyListeners();
  }

  void deleteLokasi(int i) {
    AbsenkuDB.deleteLocation(locations[i].id!);
    locations.removeAt(i);
    notifyListeners();
  }

  /// Guru: pin lokasi absen sendiri (tanpa approval admin).
  /// Guru: tandai lokasi sendiri → masuk pengajuan, admin tentukan radius.
  Future<void> submitLokasiSendiri(
    String nama,
    String alamat,
    double lat,
    double lng, {
    String tipe = 'custom',
  }) async {
    final req = LocationRequest(
      id: DateTime.now().millisecondsSinceEpoch,
      guru: currentGuru?.name ?? '',
      nama: nama,
      alamat: alamat,
      lat: lat,
      lng: lng,
      radius: 100,
      tipe: tipe,
      alasan: 'Tandai lokasi sendiri',
      status: 'Menunggu',
      diajukan: 'Baru saja',
    );
    locationRequests.insert(0, req);
    await AbsenkuDB.insertLocationRequest(req);

    final notif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      kategori: 'Lokasi',
      judul: 'Pengajuan Tandai Lokasi Baru',
      isi:
          '${req.guru} menandai lokasi "${req.nama}". Perlu persetujuan & penentuan radius oleh admin.',
      target: 'Admin',
      waktu: 'Baru saja',
      dibaca: false,
      dari: 'Sistem',
    );
    notifications.insert(0, notif);
    await AbsenkuDB.insertNotification(notif);

    go(Screen.empLokasiRequestConfirm);
  }

  /// Guru: ajukan lokasi dinas luar / custom → butuh persetujuan admin.
  Future<void> submitLokasiRequest(
    String nama,
    String alamat,
    double lat,
    double lng, {
    int radius = 100,
    String tipe = 'dinas_luar',
    String alasan = '',
  }) async {
    final req = LocationRequest(
      id: DateTime.now().millisecondsSinceEpoch,
      guru: currentGuru?.name ?? '',
      nama: nama,
      alamat: alamat,
      lat: lat,
      lng: lng,
      radius: radius,
      tipe: tipe,
      alasan: alasan.isEmpty ? '(tidak diisi)' : alasan,
      status: 'Menunggu',
      diajukan: 'Baru saja',
    );
    locationRequests.insert(0, req);
    await AbsenkuDB.insertLocationRequest(req);

    // Notifikasi ke admin
    final notif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      kategori: 'Lokasi',
      judul: 'Pengajuan Lokasi Absen Baru',
      isi:
          '${req.guru} mengajukan lokasi "${req.nama}" (${req.tipe == 'dinas_luar' ? 'Dinas Luar' : 'Lokasi Custom'}). Perlu persetujuan untuk aktivasi.',
      target: 'Admin',
      waktu: 'Baru saja',
      dibaca: false,
      dari: 'Sistem',
    );
    notifications.insert(0, notif);
    await AbsenkuDB.insertNotification(notif);

    go(Screen.empLokasiRequestConfirm);
  }

  /// Admin: setujui pengajuan lokasi → jadi lokasi aktif.
  Future<void> approveLokasiRequest(int i, {int radius = 100}) async {
    final req = locationRequests[i];
    final loc = AbsenLocation(
      nama: req.nama,
      alamat: req.alamat,
      lat: req.lat,
      lng: req.lng,
      radius: radius,
      tipe: req.tipe,
      aktif: true,
    );
    await AbsenkuDB.insertLocation(loc);
    await AbsenkuDB.updateLocationRequestStatus(req.id, 'Disetujui');
    req.status = 'Disetujui';
    locations = await AbsenkuDB.getLocations();
    notifyListeners();
  }

  /// Admin: tolak pengajuan lokasi.
  Future<void> rejectLokasiRequest(int i) async {
    await AbsenkuDB.updateLocationRequestStatus(
      locationRequests[i].id,
      'Ditolak',
    );
    locationRequests[i].status = 'Ditolak';
    notifyListeners();
  }

  String _todayStr() {
    final now = DateTime.now();
    return '${_hari(now.weekday)}, ${now.day} ${_bulan(now.month)} ${now.year}';
  }

  static String _hari(int w) {
    const d = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return d[w - 1];
  }

  static String _bulan(int m) {
    const b = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return b[m - 1];
  }
}
