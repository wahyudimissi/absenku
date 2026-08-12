import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'theme.dart';

// ===== Models =====
class GuruRegistration {
  final int id;
  final String nama;
  final String nip;
  final String email;
  final String telp;
  final String jabatan;
  final String sandi;
  String status; // pending | approved | rejected
  GuruRegistration({
    required this.id,
    required this.nama,
    required this.nip,
    required this.email,
    required this.telp,
    required this.jabatan,
    required this.sandi,
    required this.status,
  });
}

class Employee {
  final String name;
  final String pos;
  String status;
  String time;
  String color; // success|warning|danger|muted
  bool active;
  String email;
  String sandi;
  String nip;
  String telp;
  String joinDate;
  String rfidCard;
  Employee({
    required this.name,
    required this.pos,
    required this.status,
    required this.time,
    required this.color,
    required this.active,
    this.email = '',
    this.sandi = '',
    this.nip = '',
    this.telp = '',
    this.joinDate = '',
    this.rfidCard = '',
  });
}

class HistoryItem {
  final String name;
  final String tgl;
  final String masuk;
  final String keluar;
  final String status;
  final String color;
  HistoryItem(
    this.name,
    this.tgl,
    this.masuk,
    this.keluar,
    this.status,
    this.color,
  );
}

class AppNotification {
  final int id;
  final String kategori;
  final String judul;
  final String isi;
  final String target;
  final String waktu;
  bool dibaca;
  final String dari;
  List<String>? kanal;
  AppNotification({
    required this.id,
    required this.kategori,
    required this.judul,
    required this.isi,
    required this.target,
    required this.waktu,
    required this.dibaca,
    required this.dari,
    this.kanal,
  });
}

class OvertimeRequest {
  final int id;
  final String name;
  final String tgl;
  final String mulai;
  final String selesai;
  final String keterangan;
  final double jam;
  String status;
  final String diajukan;
  OvertimeRequest({
    required this.id,
    required this.name,
    required this.tgl,
    required this.mulai,
    required this.selesai,
    required this.keterangan,
    required this.jam,
    required this.status,
    required this.diajukan,
  });
}

class LeaveRequest {
  final int id;
  final String name;
  final String jenis;
  final String mulai;
  final String selesai;
  final String alasan;
  String status;
  final String diajukan;
  final Uint8List? lampiran;
  LeaveRequest({
    required this.id,
    required this.name,
    required this.jenis,
    required this.mulai,
    required this.selesai,
    required this.alasan,
    required this.status,
    required this.diajukan,
    this.lampiran,
  });
}

class AdminUser {
  final int id;
  String name;
  String email;
  String akses;
  String sandi;
  bool active;
  AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.akses,
    required this.sandi,
    required this.active,
  });
}

class LaporanData {
  final List<int> chart;
  final String hadir;
  final String telat;
  final String cuti;
  LaporanData(this.chart, this.hadir, this.telat, this.cuti);
}

class TeachingSchedule {
  final int? id;
  final String guru;
  final String hari;
  final String jam;
  final String kelas;
  final String mapel;
  TeachingSchedule({
    this.id,
    required this.guru,
    required this.hari,
    required this.jam,
    required this.kelas,
    required this.mapel,
  });
}

final List<TeachingSchedule> mockSchedule = [];

// ===== Location (geofence) =====
class AbsenLocation {
  final int? id;
  final String nama;
  final String alamat;
  final double lat;
  final double lng;
  final int radius; // meter
  final String tipe; // 'sekolah' | 'dinas_luar' | 'custom'
  bool aktif;
  AbsenLocation({
    this.id,
    required this.nama,
    this.alamat = '',
    required this.lat,
    required this.lng,
    this.radius = 100,
    this.tipe = 'sekolah',
    this.aktif = true,
  });
}

class LocationRequest {
  final int id;
  final String guru;
  final String nama;
  final String alamat;
  final double lat;
  final double lng;
  final int radius;
  final String tipe; // 'dinas_luar' | 'custom'
  final String alasan;
  String status; // 'Menunggu' | 'Disetujui' | 'Ditolak'
  final String diajukan;
  LocationRequest({
    required this.id,
    required this.guru,
    required this.nama,
    this.alamat = '',
    required this.lat,
    required this.lng,
    this.radius = 100,
    this.tipe = 'dinas_luar',
    this.alasan = '',
    required this.status,
    required this.diajukan,
  });
}

// ===== Mock data =====
final List<Employee> mockEmployees = [];

final List<HistoryItem> mockHistory = [];

final List<AppNotification> mockNotifications = [
  AppNotification(
    id: 1,
    kategori: 'Kebijakan',
    judul: 'Perubahan Jam Masuk Mulai 10 Agustus',
    isi:
        'Mulai 10 Agustus 2026, jam masuk kerja berubah menjadi 07:30 WIB untuk seluruh cabang. Mohon menyesuaikan jadwal keberangkatan masing-masing.',
    target: 'Semua Guru',
    waktu: 'Kemarin, 16:20',
    dibaca: false,
    dari: 'Admin',
  ),
  AppNotification(
    id: 2,
    kategori: 'Acara',
    judul: 'Rapat Evaluasi Bulanan',
    isi:
        'Rapat evaluasi kinerja bulan Juli akan dilaksanakan Jumat, 7 Agustus 2026 pukul 09:00 di Ruang Rapat Lt.3. Kehadiran seluruh guru wajib.',
    target: 'Semua Guru',
    waktu: '2 hari lalu',
    dibaca: true,
    dari: 'Admin',
  ),
  AppNotification(
    id: 3,
    kategori: 'Darurat',
    judul: 'Pemadaman Listrik Terjadwal',
    isi:
        'PLN akan melakukan pemadaman listrik di area Kantor Pusat pada Sabtu, 8 Agustus 2026 pukul 08:00–14:00. Absensi akan menggunakan metode manual sementara.',
    target: 'Semua Guru',
    waktu: '3 hari lalu',
    dibaca: false,
    dari: 'Admin',
  ),
  AppNotification(
    id: 4,
    kategori: 'Umum',
    judul: 'Jadwal Mengajar Hari Ini Diperbarui',
    isi:
        'Jadwal mengajar untuk hari ini sudah dapat dilihat melalui menu Jadwal Mengajar pada aplikasi.',
    target: 'Semua Guru',
    waktu: '5 hari lalu',
    dibaca: true,
    dari: 'Admin',
  ),
];

final List<OvertimeRequest> mockOvertime = [];

final List<LeaveRequest> mockLeaves = [];

final List<AdminUser> mockAdmins = [
  AdminUser(
    id: 1,
    name: 'Administrator',
    email: 'admin',
    akses: 'Kelola Guru, Laporan, Kelola Admin',
    sandi: 'admin123',
    active: true,
  ),
];

final Map<String, LaporanData> laporanData = {
  'Agustus 2026': LaporanData([0, 0, 0, 0, 0, 0, 0], '0%', '0%', '0'),
  'Juli 2026': LaporanData([0, 0, 0, 0, 0, 0, 0], '0%', '0%', '0'),
  'Juni 2026': LaporanData([0, 0, 0, 0, 0, 0, 0], '0%', '0%', '0'),
  'Mei 2026': LaporanData([0, 0, 0, 0, 0, 0, 0], '0%', '0%', '0'),
};

// ===== Helpers =====
Color badgeColor(BuildContext ctx, String color) {
  switch (color) {
    case 'success':
      return ctx.success;
    case 'warning':
      return ctx.warning;
    case 'danger':
      return ctx.danger;
    default:
      return ctx.muted;
  }
}

Color badgeBg(BuildContext ctx, String color) {
  switch (color) {
    case 'success':
      return ctx.successSoft;
    case 'warning':
      return ctx.warningSoft;
    case 'danger':
      return ctx.dangerSoft;
    default:
      return ctx.primarySoft;
  }
}

String leaveBadgeColor(String status) {
  return {
        'Menunggu': 'warning',
        'Disetujui': 'success',
        'Ditolak': 'danger',
      }[status] ??
      'muted';
}

String notifBadgeColor(String k) {
  return {
        'Umum': 'muted',
        'Kebijakan': 'warning',
        'Acara': 'success',
        'Darurat': 'danger',
      }[k] ??
      'muted';
}

double hitungJamLembur(String mulai, String selesai) {
  final p1 = mulai.split(':').map(int.parse).toList();
  final p2 = selesai.split(':').map(int.parse).toList();
  int diff = (p2[0] * 60 + p2[1]) - (p1[0] * 60 + p1[1]);
  if (diff < 0) {
    diff += 24 * 60;
  }
  return (diff / 60 * 10).round() / 10;
}
