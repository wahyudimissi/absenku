# Product Requirements Document — Absenku

**Aplikasi Absensi Digital untuk SMK Negeri 1 Jakarta**

| | |
|---|---|
| **Nama Produk** | Absenku |
| **Versi Dokumen** | 1.0 |
| **Tanggal** | 5 Agustus 2026 |
| **Status** | Draft — untuk ditinjau |
| **Instansi** | SMK Negeri 1 Jakarta |
| **Platform** | Aplikasi mobile (Android/iOS), berbasis web app |

---

## 1. Ringkasan Produk

Absenku adalah aplikasi absensi digital yang dirancang untuk membantu SMK Negeri 1 Jakarta mengelola kehadiran guru secara akurat, real-time, dan mudah diaudit. Aplikasi menggantikan proses absensi manual dengan sistem berbasis aplikasi yang mendukung verifikasi kehadiran (selfie/lokasi), pengajuan izin/cuti/lembur, slip gaji digital, serta pelaporan dan komunikasi terpusat antara pihak sekolah (Admin/HRD) dan guru.

### 1.1 Latar Belakang

Proses absensi manual (tanda tangan kertas atau pencatatan non-digital) rawan terhadap kesalahan pencatatan, manipulasi data, dan sulit direkap untuk kebutuhan laporan bulanan maupun pengajuan izin. Sekolah membutuhkan sistem yang memberikan data kehadiran yang akurat, transparan, dan mudah diakses baik oleh guru maupun pihak administrasi (Admin/HRD).

### 1.2 Tujuan

- Menyediakan proses absensi yang cepat, akurat, dan terverifikasi (selfie & lokasi).
- Mempermudah guru dalam mengajukan izin, cuti, dan lembur secara digital.
- Memberikan visibilitas data kehadiran secara real-time kepada Admin/HRD.
- Menyederhanakan proses rekap dan pelaporan kehadiran bulanan.
- Menyediakan kanal komunikasi/notifikasi terpusat dari sekolah ke seluruh guru.

### 1.3 Target Pengguna

- **Guru** — melakukan absen masuk/keluar, mengajukan izin/cuti/lembur, melihat riwayat kehadiran dan slip gaji.
- **Admin/HRD** — memantau kehadiran, menyetujui pengajuan izin, mengelola data guru, membuat laporan, mengirim notifikasi, dan mengelola akun admin lain.

---

## 2. Ruang Lingkup

### 2.1 Dalam Cakupan (In Scope)

- Autentikasi pengguna (login Guru & Admin, lupa sandi, pendaftaran akun guru).
- Absensi masuk/keluar dengan verifikasi selfie dan/atau lokasi (GPS).
- Pengajuan & riwayat izin, cuti, dan lembur oleh guru.
- Slip gaji digital untuk guru.
- Dashboard, laporan kehadiran, dan unduh laporan (.xlsx) untuk Admin.
- Manajemen data guru (tambah, cari, filter, aktif/nonaktifkan, hapus) oleh Admin.
- Manajemen akun Admin/HRD tambahan.
- Notifikasi & pengumuman dari Admin ke guru (aplikasi, email, SMS/WhatsApp).
- Pengaturan profil, termasuk nama instansi yang dapat diedit oleh Admin.

### 2.2 Di Luar Cakupan (Out of Scope) — Versi Ini

- Integrasi payroll/penggajian otomatis (slip gaji saat ini statis/simulasi).
- Integrasi absensi biometrik (fingerprint/face recognition perangkat keras).
- Manajemen jadwal mengajar / kurikulum.
- Aplikasi untuk siswa dan orang tua.
- Multi-sekolah / multi-cabang dalam satu akun instansi.

---

## 3. Peran Pengguna & Hak Akses

| Peran | Hak Akses |
|---|---|
| **Guru** | Absen masuk/keluar, ajukan izin/cuti/lembur, lihat riwayat & slip gaji, terima notifikasi, kelola profil & sandi sendiri. |
| **Admin / HRD** | Memantau seluruh guru, menyetujui/menolak izin, mengelola data guru, membuat & mengunduh laporan, mengirim notifikasi, mengelola akun Admin lain, dan mengubah nama instansi. |

> **Catatan:** Hak akses Admin dapat dikonfigurasi secara granular saat menambah akun Admin baru — Kelola Guru, Laporan, Persetujuan Izin, dan Kelola Admin — sehingga tidak semua Admin memiliki akses penuh.

---

## 4. Alur Pengguna Utama (User Flow)

### 4.1 Alur Guru — Absen Masuk
1. Login → Beranda Guru → Absen.
2. Pilih metode verifikasi (selfie dan/atau lokasi).
3. Sistem mengonfirmasi lokasi & waktu absen.
4. Status absen tersimpan dan tampil di Beranda & Riwayat.

### 4.2 Alur Guru — Pengajuan Izin
1. Beranda/Menu → Ajukan Izin → pilih jenis (Sakit/Izin/Cuti), tanggal, dan alasan.
2. Pengajuan berstatus "Menunggu" hingga direspons Admin.
3. Guru menerima notifikasi saat pengajuan disetujui/ditolak.

### 4.3 Alur Admin — Menyetujui Izin
1. Login sebagai Admin → Beranda → Perlu Persetujuan (atau menu Persetujuan Izin).
2. Admin dapat menyaring daftar berdasarkan status: Semua / Menunggu / Disetujui / Ditolak.
3. Admin menekan Setujui atau Tolak pada pengajuan berstatus Menunggu.

### 4.4 Alur Admin — Mengelola Data Guru
1. Menu Data Guru → cari nama guru dan/atau filter status (Hadir/Terlambat/Alpha/Aktif/Nonaktif).
2. Tambah guru baru melalui tombol "+ Tambah Guru" (Nama, NIP, Email, Jabatan, Kata Sandi Awal).
3. Aktifkan/nonaktifkan akun guru, atau hapus data guru (dengan konfirmasi).

### 4.5 Alur Admin — Mengirim Notifikasi
1. Menu Notifikasi → pilih kategori (Umum/Kebijakan/Acara/Darurat), tulis judul & isi pesan, pilih target penerima.
2. Pilih kanal pengiriman: Notifikasi Aplikasi, Email, dan/atau SMS/WhatsApp (minimal satu kanal wajib aktif).
3. Kirim → notifikasi masuk ke Riwayat Terkirim.

---

## 5. Daftar Fitur — Sisi Guru

| Fitur | Deskripsi | Status |
|---|---|---|
| Login & Registrasi | Login dengan ID Guru/Email & sandi; pendaftaran akun baru; lupa sandi via email. | ✅ Selesai |
| Absen Masuk/Keluar | Absen dengan pilihan metode verifikasi selfie dan/atau lokasi (GPS), dengan jam real-time. | ✅ Selesai |
| Riwayat Kehadiran | Melihat rekap kehadiran harian (tepat waktu, terlambat, sedang bekerja, dll.) | ✅ Selesai |
| Pengajuan Izin/Cuti | Ajukan izin dengan jenis, tanggal, dan alasan; status Menunggu/Disetujui/Ditolak. | ✅ Selesai |
| Pengajuan Lembur | Ajukan lembur dengan tanggal & keterangan, menunggu persetujuan Admin. | ✅ Selesai |
| Slip Gaji Digital | Melihat & mengunduh slip gaji per periode. | ✅ Selesai |
| Notifikasi & Informasi | Menerima pengumuman/informasi dari Admin/HRD. | ✅ Selesai |
| Profil & Ubah Sandi | Melihat data diri dan mengubah kata sandi akun. | ✅ Selesai |

---

## 6. Daftar Fitur — Sisi Admin / HRD

| Fitur | Deskripsi | Status |
|---|---|---|
| Dashboard Admin | Ringkasan statistik kehadiran (Hadir/Terlambat/Izin/Alpha), daftar pengajuan menunggu, dan aktivitas terbaru. | ✅ Selesai |
| Persetujuan Izin/Cuti | Setujui/tolak pengajuan guru; filter daftar berdasarkan status (Semua/Menunggu/Disetujui/Ditolak). | ✅ Selesai |
| Data Guru — Pencarian | Cari guru berdasarkan nama secara langsung (live search). | ✅ Selesai |
| Data Guru — Filter | Saring daftar guru berdasarkan status kehadiran & status akun (Semua/Hadir/Terlambat/Alpha/Aktif/Nonaktif). | ✅ Selesai |
| Data Guru — Tambah Guru | Formulir tambah guru baru (Nama, NIP, Email, Jabatan, Kata Sandi Awal). | ✅ Selesai |
| Data Guru — Kelola Akun | Aktifkan/nonaktifkan akun guru dan hapus data guru (dengan konfirmasi). | ✅ Selesai |
| Laporan Kehadiran | Grafik tingkat kehadiran per periode, statistik kehadiran/keterlambatan/cuti, dan unduh laporan (.xlsx). | ✅ Selesai |
| Kirim Notifikasi | Buat & kirim pengumuman dengan kategori, target penerima, dan pilihan kanal (Aplikasi/Email/SMS-WhatsApp); riwayat terkirim. | ✅ Selesai |
| Kelola Admin | Tambah akun Admin baru dengan hak akses granular; aktifkan/nonaktifkan/hapus akun Admin lain. | ✅ Selesai |
| Profil Admin & Nama Instansi | Melihat data akun Admin dan mengedit nama instansi yang tampil di seluruh aplikasi. | ✅ Selesai |

---

## 7. Kebutuhan Non-Fungsional

**Usability**
- Antarmuka mengikuti pola navigasi bawah (bottom navigation) yang konsisten untuk Guru dan Admin.
- Aksi penting (hapus data, nonaktifkan akun) memerlukan konfirmasi eksplisit.

**Keamanan**
- Autentikasi berbasis akun (ID/Email + kata sandi); dukungan lupa sandi.
- Akun Admin utama tidak dapat dinonaktifkan/dihapus oleh dirinya sendiri untuk mencegah lockout sistem.

**Kinerja**
- Pencarian dan filter data guru memberikan hasil secara langsung (near-instant) tanpa reload halaman penuh.

**Reliabilitas Data**
- Perubahan status kehadiran, izin, dan data guru tersimpan konsisten dan tercermin langsung di dashboard terkait.

---

## 8. Asumsi & Batasan

- Setiap guru memiliki satu akun aktif yang terhubung dengan data kehadiran miliknya sendiri.
- Verifikasi lokasi mengandalkan izin akses GPS pada perangkat guru.
- Pengiriman notifikasi melalui Email/SMS-WhatsApp bergantung pada integrasi pihak ketiga yang akan ditentukan pada tahap teknis berikutnya.
- Nama instansi bersifat dapat dikonfigurasi (tidak hardcode) agar aplikasi dapat digunakan ulang oleh sekolah lain.

---

## 9. Metrik Keberhasilan

- Tingkat adopsi: ≥ 90% guru aktif menggunakan aplikasi untuk absen dalam 1 bulan pertama peluncuran.
- Waktu proses absen rata-rata di bawah 15 detik per guru.
- Waktu respons Admin terhadap pengajuan izin rata-rata di bawah 24 jam.
- Pengurangan kesalahan rekap kehadiran dibanding metode manual sebelumnya.

---

## 10. Lampiran — Daftar Layar Aplikasi

**Sisi Guru**
- Login, Registrasi, Lupa Sandi
- Beranda, Absen, Verifikasi, Konfirmasi Absen, Lokasi
- Pengajuan Izin & Konfirmasi, Pengajuan Lembur & Konfirmasi
- Slip Gaji & Konfirmasi Unduh, Riwayat Kehadiran
- Notifikasi, Profil, Ubah Sandi & Konfirmasi

**Sisi Admin**
- Beranda Admin, Persetujuan Izin, Data Guru, Tambah Guru
- Laporan & Konfirmasi Unduh, Profil Admin
- Kirim Notifikasi & Konfirmasi, Kelola Admin, Tambah Admin
