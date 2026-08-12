import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'state.dart';
import 'models.dart';
import 'widgets.dart';

// ===== Login =====
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _sandiCtrl = TextEditingController();
  @override
  void dispose() {
    _emailCtrl.dispose();
    _sandiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.accent, AppColors.accentDark],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.5),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: s.logoSekolah != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.memory(
                          s.logoSekolah!,
                          fit: BoxFit.cover,
                          width: 64,
                          height: 64,
                        ),
                      )
                    : const Icon(
                        Icons.access_time,
                        color: Colors.white,
                        size: 30,
                      ),
              ),
              const SizedBox(height: 14),
              Text(
                'Absenku',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Absensi cepat, laporan akurat',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(child: _roleTab(context, s, 'karyawan', 'Guru')),
                    Expanded(child: _roleTab(context, s, 'admin', 'Admin')),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Email'),
                  TextField(controller: _emailCtrl),
                ],
              ),
              const SizedBox(height: 14),
              PasswordField(
                label: 'Kata Sandi',
                hint: '',
                controller: _sandiCtrl,
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: true,
                        onChanged: (_) {},
                        activeColor: AppColors.accent,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      Text(
                        'Ingat saya',
                        style: TextStyle(fontSize: 12, color: context.muted),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => s.go(Screen.lupaSandi),
                    child: Text(
                      'Lupa sandi?',
                      style: TextStyle(
                        color: context.accentDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              if (s.loginError != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.dangerSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.danger),
                  ),
                  child: Center(
                    child: Text(
                      s.loginError!,
                      style: TextStyle(
                        color: context.danger,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              AppButton(
                'Masuk sebagai ${s.loginRole == 'admin' ? 'Admin' : 'Guru'}',
                variant: 'accent',
                onPressed: () => s.doLogin(_emailCtrl.text, _sandiCtrl.text),
              ),
              if (s.loginRole == 'karyawan') ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Guru baru? ',
                      style: TextStyle(fontSize: 12, color: context.muted),
                    ),
                    GestureDetector(
                      onTap: () => s.go(Screen.register),
                      child: Text(
                        'Daftar di sini',
                        style: TextStyle(
                          color: context.accentDark,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Versi 2.4 · ${s.instansiNama}',
                style: TextStyle(fontSize: 11, color: context.muted),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _roleTab(BuildContext context, AppState s, String role, String label) {
    final active = s.loginRole == role;
    return GestureDetector(
      onTap: () => s.setRole(role),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? context.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: active ? context.primary : context.muted,
          ),
        ),
      ),
    );
  }
}

// ===== Register =====
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _namaCtrl = TextEditingController();
  final _nipCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telpCtrl = TextEditingController();
  final _jabatanCtrl = TextEditingController();
  final _sandiCtrl = TextEditingController();
  final _konfirmasiCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nipCtrl.dispose();
    _emailCtrl.dispose();
    _telpCtrl.dispose();
    _jabatanCtrl.dispose();
    _sandiCtrl.dispose();
    _konfirmasiCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final nama = _namaCtrl.text.trim();
    final nip = _nipCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final telp = _telpCtrl.text.trim();
    final jabatan = _jabatanCtrl.text.trim();
    final sandi = _sandiCtrl.text;
    final konfirmasi = _konfirmasiCtrl.text;

    if (nama.isEmpty || nip.isEmpty || email.isEmpty || sandi.isEmpty) {
      setState(() => _error = 'Nama, NIP, Email, dan Kata Sandi wajib diisi.');
      return;
    }
    if (sandi != konfirmasi) {
      setState(() => _error = 'Konfirmasi kata sandi tidak cocok.');
      return;
    }
    setState(() => _error = null);
    context.read<AppState>().submitRegister(
      nama: nama,
      nip: nip,
      email: email,
      telp: telp,
      jabatan: jabatan,
      sandi: sandi,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Text(
                  'Daftar Data Guru',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: context.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lengkapi data diri untuk membuat akun',
                  style: TextStyle(fontSize: 12, color: context.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _field('Nama Lengkap', _namaCtrl),
          _field('NIP / No. Induk Guru', _nipCtrl),
          _field('Email', _emailCtrl),
          _field('No. Telepon', _telpCtrl),
          FieldLabel('Nama Sekolah'),
          const SizedBox(height: 6),
          Text(
            context.read<AppState>().instansiNama,
            style: TextStyle(fontSize: 13, color: context.muted),
          ),
          const SizedBox(height: 14),
          _field('Jabatan', _jabatanCtrl),
          PasswordField(label: 'Kata Sandi', controller: _sandiCtrl),
          PasswordField(
            label: 'Konfirmasi Kata Sandi',
            controller: _konfirmasiCtrl,
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.dangerSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.danger),
              ),
              child: Center(
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: context.danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          AppButton(
            'Daftar & Kirim ke Admin',
            variant: 'accent',
            onPressed: _submit,
          ),
          const SizedBox(height: 10),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sudah punya akun? ',
                  style: TextStyle(fontSize: 12, color: context.muted),
                ),
                GestureDetector(
                  onTap: () => context.read<AppState>().go(Screen.login),
                  child: Text(
                    'Masuk',
                    style: TextStyle(
                      color: context.accentDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          const SizedBox(height: 6),
          TextField(controller: ctrl),
        ],
      ),
    );
  }
}

// ===== Register Confirm =====
class RegisterConfirmScreen extends StatelessWidget {
  const RegisterConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.mark_email_read_outlined,
                  size: 56,
                  color: context.accent,
                ),
                const SizedBox(height: 14),
                Text(
                  'Pendaftaran Terkirim',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: context.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Data Anda telah dikirim ke Admin untuk persetujuan. Anda akan dapat login setelah Admin menyetujui pendaftaran Anda.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: context.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AppButton(
            'Kembali ke Login',
            variant: 'accent',
            onPressed: () => context.read<AppState>().go(Screen.login),
          ),
        ],
      ),
    );
  }
}

// ===== Lupa Sandi =====
class LupaSandiScreen extends StatelessWidget {
  const LupaSandiScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Text(
                  'Lupa Kata Sandi',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: context.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Masukkan email Anda, kami akan kirim tautan reset',
                  style: TextStyle(fontSize: 12, color: context.muted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const FieldLabel('Email'),
          const SizedBox(height: 6),
          const TextField(
            decoration: InputDecoration(hintText: 'nama@perusahaan.id'),
          ),
          const SizedBox(height: 14),
          AppButton(
            'Kirim Tautan Reset',
            variant: 'accent',
            onPressed: () =>
                context.read<AppState>().go(Screen.lupaSandiConfirm),
          ),
          const SizedBox(height: 10),
          AppButton(
            'Kembali ke Masuk',
            variant: 'ghost',
            onPressed: () => context.read<AppState>().go(Screen.login),
          ),
        ],
      ),
    );
  }
}

// ===== Lupa Sandi Confirm =====
class LupaSandiConfirmScreen extends StatelessWidget {
  const LupaSandiConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return ConfirmScreen(
      icon: Icons.check,
      iconColor: context.success,
      iconBg: context.successSoft,
      title: 'Tautan Terkirim',
      subtitle: 'Cek email Anda untuk instruksi reset kata sandi',
      onDone: () => s.go(Screen.login),
      btnLabel: 'Kembali ke Masuk',
    );
  }
}

// ===== Employee Home =====
class EmpHomeScreen extends StatelessWidget {
  const EmpHomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Avatar(
                        'SR',
                        size: 42,
                        radius: 12,
                        bg: AppColors.primary,
                        fg: Colors.white,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat pagi,',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.muted,
                            ),
                          ),
                          Text(
                            s.currentGuru?.name ?? 'Guru',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: context.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => s.go(Screen.empNotifikasi),
                    child: Stack(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: context.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: context.border),
                          ),
                          child: Icon(
                            AppIcons.bell,
                            color: context.primary,
                            size: 20,
                          ),
                        ),
                        if (s.unreadNotif > 0)
                          Positioned(
                            top: -4,
                            right: -4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.danger,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${s.unreadNotif}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [context.primary, const Color(0xFF2A3B63)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rabu, 5 Agustus 2026',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const _LiveClock(
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            s.absenKeluar.isNotEmpty
                                ? 'Selesai Kerja'
                                : s.absenMasuk.isNotEmpty
                                ? 'Sedang Bekerja'
                                : 'Belum Absen',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'JAM MASUK',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              s.absenMasuk.isEmpty ? '—' : s.absenMasuk,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'JAM KELUAR',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              s.absenKeluar.isEmpty ? '—' : s.absenKeluar,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 38,
                          child: ElevatedButton(
                            onPressed: () => s.go(Screen.empAbsen),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Absen →',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SectionTitle('Menu Cepat'),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.0,
                children: [
                  _quickMenu(
                    context,
                    AppIcons.list,
                    'Riwayat',
                    () => s.go(Screen.empRiwayat),
                  ),
                  _quickMenu(
                    context,
                    AppIcons.list,
                    'Jadwal Mengajar',
                    () => s.go(Screen.empJadwalMengajar),
                  ),
                  _quickMenu(
                    context,
                    AppIcons.clock,
                    'Lembur',
                    () => s.go(Screen.empLembur),
                  ),
                  _quickMenu(
                    context,
                    AppIcons.user,
                    'Izin/Cuti',
                    () => s.go(Screen.empIzin),
                  ),
                  _quickMenu(
                    context,
                    AppIcons.loc,
                    'Lokasi Kantor',
                    () => s.go(Screen.empLokasi),
                  ),
                  _quickMenu(
                    context,
                    AppIcons.bell,
                    'Pengumuman',
                    () => s.go(Screen.empNotifikasi),
                    badge: s.unreadNotif,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const SectionTitle('Ringkasan Bulan Ini'),
              const SizedBox(height: 10),
              Row(
                children: [
                  const StatPill('0', 'Hadir', 'success'),
                  const SizedBox(width: 10),
                  const StatPill('0', 'Terlambat', 'warning'),
                  const SizedBox(width: 10),
                  const StatPill('0', 'Izin', 'muted'),
                  const SizedBox(width: 10),
                  const StatPill('0', 'Alpha', 'danger'),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _quickMenu(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    int? badge,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Stack(
          children: [
            if (badge != null && badge > 0)
              Positioned(
                top: 0,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.danger,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$badge',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: context.accentDark, size: 22),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: context.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveClock extends StatefulWidget {
  final TextStyle style;
  const _LiveClock({required this.style});
  @override
  State<_LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<_LiveClock> {
  String _time = '';
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _update();
  }

  void _update() {
    if (!mounted) {
      return;
    }
    final now = TimeOfDay.now();
    setState(() {
      _time =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    });
    _timer = Timer(const Duration(seconds: 15), _update);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(_time, style: widget.style);
}

// ===== Employee Absen =====
class EmpAbsenScreen extends StatelessWidget {
  const EmpAbsenScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            children: [
              Text(
                'Absen Kehadiran',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih metode verifikasi',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _methodChip(context, s, 'selfie', 'Selfie+GPS', AppIcons.cam),
                  const SizedBox(width: 8),
                  _methodChip(context, s, 'qr', 'QR Code', AppIcons.qr),
                  const SizedBox(width: 8),
                  _methodChip(
                    context,
                    s,
                    'finger',
                    'Fingerprint',
                    AppIcons.finger,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    Container(
                      height: 150,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                        color: context.primarySoft,
                      ),
                      child: Center(
                        child: Icon(
                          {
                            'selfie': AppIcons.cam,
                            'qr': AppIcons.qr,
                            'finger': AppIcons.finger,
                          }[s.verifyMethod],
                          color: context.muted,
                          size: 40,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(AppIcons.loc, color: context.muted, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'Kantor Pusat — dalam radius 50m',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 180,
                height: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: SweepGradient(
                          colors: [context.accent, context.accentSoft],
                          stops: [s.absenMasuk.isNotEmpty ? 0.6 : 0.0, 1.0],
                        ),
                      ),
                    ),
                    Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        color: context.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _LiveClock(
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: context.primary,
                            ),
                          ),
                          Text(
                            'Rabu, 5 Agu',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                s.absenMasuk.isEmpty
                    ? 'Lanjut Absen Masuk'
                    : s.absenKeluar.isEmpty
                    ? 'Lanjut Absen Keluar'
                    : 'Absensi Hari Ini Selesai',
                variant: 'accent',
                maxWidth: 240,
                onPressed: (s.absenMasuk.isNotEmpty && s.absenKeluar.isNotEmpty)
                    ? null
                    : () => s.go(Screen.empVerify),
              ),
              const SizedBox(height: 10),
              Text(
                'Masuk: ${s.absenMasuk.isEmpty ? '—' : s.absenMasuk}  ·  Keluar: ${s.absenKeluar.isEmpty ? '—' : s.absenKeluar}',
                style: TextStyle(fontSize: 11, color: context.muted),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _methodChip(
    BuildContext context,
    AppState s,
    String id,
    String label,
    IconData icon,
  ) {
    final active = s.verifyMethod == id;
    return Expanded(
      child: GestureDetector(
        onTap: () => s.setVerifyMethod(id),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? context.accentSoft : context.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? context.accent : context.border,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: active ? context.accentDark : context.muted,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: active ? context.accentDark : context.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== Employee Verify =====
class EmpVerifyScreen extends StatefulWidget {
  const EmpVerifyScreen({super.key});
  @override
  State<EmpVerifyScreen> createState() => _EmpVerifyScreenState();
}

class _EmpVerifyScreenState extends State<EmpVerifyScreen> {
  MobileScannerController? _qrController;
  bool _qrDetected = false;

  @override
  void dispose() {
    _qrController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final hint = {
          'selfie': 'Posisikan wajah Anda di dalam bingkai',
          'qr': 'Arahkan kamera ke QR kantor',
          'finger': 'Tempelkan jari pada sensor',
        }[s.verifyMethod]!;
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            children: [
              Text(
                'Verifikasi · ${s.methodLabel(s.verifyMethod)}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                hint,
                style: TextStyle(fontSize: 12, color: context.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              // Live preview area
              SizedBox(
                width: 200,
                height: 200,
                child: _buildPreview(context, s),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.loc, color: context.muted, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Lokasi terverifikasi · Kantor Pusat',
                    style: TextStyle(fontSize: 12, color: context.muted),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (s.verifyMethod != 'qr')
                AppButton(
                  'Verifikasi Sekarang',
                  variant: 'accent',
                  maxWidth: 240,
                  onPressed: () async {
                    await s.confirmVerify();
                    if (!context.mounted) return;
                    if (s.loginError != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.loginError!),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                ),
              if (s.verifyMethod == 'qr' && _qrDetected)
                Text(
                  'QR Terdeteksi! Memverifikasi...',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const SizedBox(height: 10),
              AppButton(
                'Batal',
                variant: 'ghost',
                maxWidth: 240,
                onPressed: () => s.go(Screen.empAbsen),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreview(BuildContext context, AppState s) {
    if (s.verifyMethod == 'qr') {
      _qrController ??= MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
      return ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _qrController!,
              onDetect: (capture) {
                if (capture.barcodes.isNotEmpty && !_qrDetected) {
                  setState(() => _qrDetected = true);
                  _qrController?.stop();
                  s.confirmVerify();
                }
              },
            ),
            // Overlay frame
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: context.accent, width: 3),
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            Center(
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: context.accent.withValues(alpha: 0.6),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }
    // selfie / finger: show icon placeholder
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(
          s.verifyMethod == 'selfie' ? 100 : 24,
        ),
        color: context.primarySoft,
        border: Border.all(color: context.accent, width: 3),
      ),
      child: Icon(
        {'selfie': AppIcons.cam, 'finger': AppIcons.finger}[s.verifyMethod]!,
        size: 64,
        color: context.accentDark,
      ),
    );
  }
}

// ===== Employee Confirm =====
class EmpConfirmScreen extends StatelessWidget {
  const EmpConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return ConfirmScreen(
      icon: Icons.check,
      iconColor: context.success,
      iconBg: context.successSoft,
      title: 'Absen Berhasil',
      subtitle: 'Terverifikasi via ${s.methodLabel(s.verifyMethod)}',
      rows: [
        ProfileRow(
          'Waktu',
          s.absenKeluar.isNotEmpty ? s.absenKeluar : s.absenMasuk,
        ),
        ProfileRow(
          'Jenis',
          s.absenKeluar.isNotEmpty ? 'Absen Keluar' : 'Absen Masuk',
        ),
        const ProfileRow('Lokasi', 'Kantor Pusat (dalam radius)'),
      ],
      onDone: () => s.go(Screen.empHome),
      extra: s.selfiePhoto != null
          ? Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  s.selfiePhoto!,
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
            )
          : null,
    );
  }
}

// ===== Employee Lokasi =====
class EmpLokasiScreen extends StatelessWidget {
  const EmpLokasiScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final myRequests = s.locationRequests
            .where((r) => r.guru == (s.currentGuru?.name ?? ''))
            .toList();
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Lokasi Absen',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: context.primary,
                    ),
                  ),
                  AppButton(
                    'Ajukan Lokasi',
                    variant: 'accent',
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    maxWidth: 140,
                    onPressed: () => s.go(Screen.empLokasiRequest),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Titik absen (geofencing) · Lokasi & radius ditentukan admin',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 14),
              if (s.locations.isEmpty)
                AppCard(
                  child: Text(
                    'Belum ada lokasi absen terdaftar. Hubungi admin untuk menambahkan lokasi sekolah, atau ajukan lokasi dinas luar.',
                    style: TextStyle(fontSize: 12, color: context.muted),
                  ),
                )
              else
                ...s.locations.map((loc) {
                  final tipeLabel = switch (loc.tipe) {
                    'dinas_luar' => 'Dinas Luar',
                    'custom' => 'Custom',
                    _ => 'Sekolah',
                  };
                  final tipeColor = switch (loc.tipe) {
                    'dinas_luar' => 'warning',
                    'custom' => 'muted',
                    _ => 'success',
                  };
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: badgeBg(context, tipeColor),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              AppIcons.loc,
                              size: 18,
                              color: badgeColor(context, tipeColor),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      loc.nama,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    AppBadge(tipeLabel, tipeColor),
                                    if (!loc.aktif) ...[
                                      const SizedBox(width: 4),
                                      AppBadge('Nonaktif', 'danger'),
                                    ],
                                  ],
                                ),
                                Text(
                                  loc.alamat.isEmpty
                                      ? '${loc.lat.toStringAsFixed(5)}, ${loc.lng.toStringAsFixed(5)}'
                                      : loc.alamat,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: context.muted,
                                  ),
                                ),
                                Text(
                                  'Radius ${loc.radius}m',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: context.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              // My requests
              if (myRequests.isNotEmpty) ...[
                const SizedBox(height: 16),
                SectionTitle('Pengajuan Lokasi Saya'),
                const SizedBox(height: 10),
                ...myRequests.map((r) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                AppIcons.loc,
                                size: 16,
                                color: context.muted,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  r.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              AppBadge(r.status, leaveBadgeColor(r.status)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${r.tipe == 'dinas_luar' ? 'Dinas Luar' : 'Custom'} · Radius ${r.radius}m',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.muted,
                            ),
                          ),
                          if (r.alasan != '(tidak diisi)')
                            Text(
                              'Alasan: ${r.alasan}',
                              style: TextStyle(
                                fontSize: 11,
                                color: context.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status GPS Anda saat ini',
                      style: TextStyle(fontSize: 11, color: context.muted),
                    ),
                    const SizedBox(height: 8),
                    FutureBuilder<({double lat, double lng, double accuracy})?>(
                      future: s.getCurrentPosition(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return Row(
                            children: [
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: context.muted,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Mengambil lokasi...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.muted,
                                ),
                              ),
                            ],
                          );
                        }
                        if (snap.data == null) {
                          return Row(
                            children: [
                              Icon(
                                AppIcons.loc,
                                color: context.danger,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'GPS tidak aktif / izin ditolak',
                                style: TextStyle(
                                  color: context.danger,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          );
                        }
                        final pos = snap.data!;
                        final dalamRadius = s.cekDalamRadius(pos.lat, pos.lng);
                        return Row(
                          children: [
                            Icon(
                              AppIcons.loc,
                              color: dalamRadius != null
                                  ? context.success
                                  : context.warning,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                dalamRadius != null
                                    ? 'Dalam radius "${dalamRadius.nama}" (±${pos.accuracy.toStringAsFixed(0)}m)'
                                    : 'Di luar radius absen (±${pos.accuracy.toStringAsFixed(0)}m)',
                                style: TextStyle(
                                  color: dalamRadius != null
                                      ? context.success
                                      : context.warning,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Absen hanya berhasil jika Anda berada dalam radius salah satu titik lokasi yang aktif. Untuk lokasi dinas luar atau custom, ajukan izin ke admin terlebih dahulu.',
                style: TextStyle(fontSize: 10.5, color: context.muted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ===== Employee Izin =====
class EmpIzinScreen extends StatefulWidget {
  const EmpIzinScreen({super.key});
  @override
  State<EmpIzinScreen> createState() => _EmpIzinScreenState();
}

class _EmpIzinScreenState extends State<EmpIzinScreen> {
  final _mulaiCtrl = TextEditingController(text: '2026-08-05');
  final _selesaiCtrl = TextEditingController(text: '2026-08-05');
  final _alasanCtrl = TextEditingController();
  Uint8List? _lampiran;

  @override
  void dispose() {
    _mulaiCtrl.dispose();
    _selesaiCtrl.dispose();
    _alasanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFoto() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      imageQuality: 80,
    );
    if (x != null) {
      final bytes = await x.readAsBytes();
      setState(() => _lampiran = bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ajukan Izin / Cuti',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 14),
              const FieldLabel('Jenis Pengajuan'),
              const SizedBox(height: 6),
              Row(
                children: ['Sakit', 'Izin', 'Cuti'].map((j) {
                  final active = s.izinJenis == j;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ElevatedButton(
                        onPressed: () => s.setIzinJenis(j),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: active
                              ? context.accent
                              : context.primarySoft,
                          foregroundColor: active
                              ? Colors.white
                              : context.primary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          j,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const FieldLabel('Tanggal Mulai'),
              const SizedBox(height: 6),
              TextField(
                decoration: InputDecoration(hintText: '2026-08-05'),
                controller: _mulaiCtrl,
              ),
              const SizedBox(height: 14),
              const FieldLabel('Tanggal Selesai'),
              const SizedBox(height: 6),
              TextField(
                decoration: InputDecoration(hintText: '2026-08-05'),
                controller: _selesaiCtrl,
              ),
              const SizedBox(height: 14),
              const FieldLabel('Alasan'),
              const SizedBox(height: 6),
              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Jelaskan alasan pengajuan...',
                ),
                controller: _alasanCtrl,
              ),
              const SizedBox(height: 14),
              const FieldLabel('Lampiran Bukti (opsional)'),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickFoto,
                child: AppCard(
                  border: Border.all(
                    color: context.border,
                    style: BorderStyle.solid,
                  ),
                  child: _lampiran != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            _lampiran!,
                            width: double.infinity,
                            height: 160,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Center(
                          child: Column(
                            children: [
                              Icon(AppIcons.cam, color: context.muted),
                              const SizedBox(height: 6),
                              Text(
                                'Tap untuk foto bukti',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              if (_lampiran != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        'Ganti Foto',
                        variant: 'ghost',
                        icon: const Icon(Icons.camera_alt, size: 16),
                        onPressed: _pickFoto,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppButton(
                        'Hapus',
                        variant: 'ghost',
                        icon: const Icon(Icons.delete_outline, size: 16),
                        onPressed: () => setState(() => _lampiran = null),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              AppButton(
                'Ajukan Sekarang',
                variant: 'accent',
                onPressed: () => s.submitIzin(
                  _mulaiCtrl.text,
                  _selesaiCtrl.text,
                  _alasanCtrl.text,
                  lampiran: _lampiran,
                ),
              ),
              const SizedBox(height: 18),
              const SectionTitle('Riwayat Pengajuan Saya'),
              const SizedBox(height: 10),
              ...s.leaveRequests
                  .where((r) => r.name == (s.currentGuru?.name ?? ''))
                  .map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${r.jenis} · ${r.mulai}${r.mulai != r.selesai ? ' – ${r.selesai}' : ''}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    r.alasan,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: context.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            AppBadge(r.status, leaveBadgeColor(r.status)),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

// ===== Employee Izin Confirm =====
class EmpIzinConfirmScreen extends StatelessWidget {
  const EmpIzinConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return ConfirmScreen(
      icon: AppIcons.clock,
      iconColor: const Color(0xFF9A6A00),
      iconBg: AppColors.warningSoft,
      title: 'Pengajuan Terkirim',
      subtitle: 'Menunggu persetujuan Admin/HRD',
      rows: [
        ProfileRow('Jenis', s.lastIzin?.jenis ?? '—'),
        ProfileRow(
          'Tanggal',
          '${s.lastIzin?.mulai ?? '—'}${s.lastIzin != null && s.lastIzin!.mulai != s.lastIzin!.selesai ? ' – ${s.lastIzin!.selesai}' : ''}',
        ),
        ProfileRow('Alasan', s.lastIzin?.alasan ?? '—'),
      ],
      onDone: () => s.go(Screen.empHome),
    );
  }
}

// ===== Employee Lembur =====
class EmpLemburScreen extends StatelessWidget {
  const EmpLemburScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengajuan Lembur',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 14),
              const FieldLabel('Tanggal'),
              const SizedBox(height: 6),
              TextField(
                decoration: InputDecoration(hintText: '2026-08-05'),
                controller: TextEditingController(text: '2026-08-05'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Jam Mulai'),
                        const SizedBox(height: 6),
                        TextField(
                          decoration: InputDecoration(hintText: '17:00'),
                          controller: TextEditingController(text: '17:00'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Jam Selesai'),
                        const SizedBox(height: 6),
                        TextField(
                          decoration: InputDecoration(hintText: '18:00'),
                          controller: TextEditingController(text: '18:00'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const FieldLabel('Keterangan'),
              const SizedBox(height: 6),
              const TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Jelaskan kegiatan lembur...',
                ),
              ),
              const SizedBox(height: 18),
              AppButton(
                'Ajukan Lembur',
                variant: 'accent',
                onPressed: () =>
                    s.submitLembur('2026-08-05', '17:00', '18:00', ''),
              ),
              const SizedBox(height: 18),
              const SectionTitle('Ringkasan Bulan Ini'),
              const SizedBox(height: 10),
              Row(
                children: [
                  StatPill(
                    '${s.totalJamLembur('Disetujui')} jam',
                    'Disetujui',
                    'success',
                  ),
                  const SizedBox(width: 10),
                  StatPill(
                    '${s.totalJamLembur('Menunggu')} jam',
                    'Menunggu',
                    'warning',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const SectionTitle('Riwayat Pengajuan Saya'),
              const SizedBox(height: 10),
              ...s.overtimeRequests
                  .where((r) => r.name == (s.currentGuru?.name ?? ''))
                  .map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${r.tgl} · ${r.mulai}–${r.selesai}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    r.keterangan,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: context.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${r.jam} jam',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: context.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            AppBadge(r.status, leaveBadgeColor(r.status)),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

// ===== Employee Lembur Confirm =====
class EmpLemburConfirmScreen extends StatelessWidget {
  const EmpLemburConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return ConfirmScreen(
      icon: AppIcons.clock,
      iconColor: const Color(0xFF9A6A00),
      iconBg: AppColors.warningSoft,
      title: 'Pengajuan Lembur Terkirim',
      subtitle: 'Menunggu persetujuan Admin/HRD',
      rows: [
        ProfileRow('Tanggal', s.lastLembur?.tgl ?? '—'),
        ProfileRow(
          'Jam',
          '${s.lastLembur?.mulai ?? '—'} – ${s.lastLembur?.selesai ?? '—'}',
        ),
        ProfileRow('Durasi', '${s.lastLembur?.jam ?? '—'} jam'),
      ],
      onDone: () => s.go(Screen.empHome),
    );
  }
}

// ===== Employee Jadwal Mengajar =====
class EmpJadwalMengajarScreen extends StatelessWidget {
  const EmpJadwalMengajarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final guruName = s.currentGuru?.name ?? '';
        final jadwal = s.schedules
            .where((j) => j.guru == guruName && j.hari == 'Senin')
            .toList();
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jadwal Mengajar',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              Text(
                'Senin, 6 Agustus 2026',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 14),
              // Header row
              AppCard(
                color: context.primarySoft,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    _headerCell(context, 'No', 34),
                    _headerCell(context, 'Jam', 96),
                    _headerCell(context, 'Kelas', 80),
                    Expanded(child: _headerCell(context, 'Mata Pelajaran', 0)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (jadwal.isEmpty)
                Text(
                  'Belum ada jadwal mengajar.',
                  style: TextStyle(fontSize: 12, color: context.muted),
                )
              else
                ...jadwal.asMap().entries.map((e) {
                  final j = e.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          _dataCell('${e.key + 1}', 34, bold: true),
                          _dataCell(j.jam, 96),
                          _dataCell(j.kelas, 80),
                          Expanded(child: _dataCell(j.mapel, 0)),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _headerCell(BuildContext context, String text, double width) {
    final w = Text(
      text,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        color: context.primary,
      ),
    );
    return width == 0 ? w : SizedBox(width: width, child: w);
  }

  Widget _dataCell(String text, double width, {bool bold = false}) {
    final w = Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
      ),
    );
    return width == 0 ? w : SizedBox(width: width, child: w);
  }
}

// ===== Employee Riwayat =====
class EmpRiwayatScreen extends StatelessWidget {
  const EmpRiwayatScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Riwayat Absensi',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: context.primary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(isDense: true),
                  initialValue: 'Agustus 2026',
                  items: ['Agustus 2026', 'Juli 2026']
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (_) {},
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(isDense: true),
                  initialValue: 'Semua Status',
                  items: ['Semua Status']
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...s.history.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h.tgl,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Masuk ${h.masuk} · Keluar ${h.keluar}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: context.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppBadge(h.status, h.color),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Employee Profil =====
class EmpProfilScreen extends StatelessWidget {
  const EmpProfilScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            children: [
              Avatar(
                (s.currentGuru?.name ?? 'G')
                    .split(' ')
                    .map((w) => w.isNotEmpty ? w[0] : '')
                    .take(2)
                    .join()
                    .toUpperCase(),
                size: 76,
                radius: 20,
                bg: AppColors.primary,
                fg: Colors.white,
              ),
              const SizedBox(height: 12),
              Text(
                s.currentGuru?.name ?? 'Guru',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              Text(
                '${s.currentGuru?.pos ?? '-'} · NIP ${s.currentGuru?.nip ?? '-'}',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 18),
              ProfileRow('Email', s.currentGuru?.email ?? '-'),
              const SizedBox(height: 10),
              ProfileRow('No. Telepon', s.currentGuru?.telp ?? '-'),
              const SizedBox(height: 10),
              ProfileRow('Nama Sekolah', s.instansiNama),
              const SizedBox(height: 10),
              ProfileRow('Tanggal Bergabung', s.currentGuru?.joinDate ?? '-'),
              const SizedBox(height: 10),
              AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mode Gelap',
                      style: TextStyle(fontSize: 12, color: context.muted),
                    ),
                    AppToggle(value: s.darkMode, onChanged: s.toggleDark),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AppButton(
                'Ubah Kata Sandi',
                variant: 'ghost',
                onPressed: () => s.go(Screen.empUbahSandi),
              ),
              const SizedBox(height: 10),
              AppButton(
                'Keluar Akun',
                variant: 'danger',
                onPressed: s.doLogout,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ===== Employee Ubah Sandi =====
class EmpUbahSandiScreen extends StatelessWidget {
  const EmpUbahSandiScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ubah Kata Sandi',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Gunakan kata sandi yang kuat dan mudah diingat',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 18),
              const PasswordField(label: 'Kata Sandi Lama', hint: ''),
              const PasswordField(label: 'Kata Sandi Baru', hint: ''),
              const PasswordField(
                label: 'Konfirmasi Kata Sandi Baru',
                hint: '',
              ),
              if (s.sandiError != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.dangerSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.danger),
                  ),
                  child: Center(
                    child: Text(
                      s.sandiError!,
                      style: TextStyle(
                        color: context.danger,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              AppButton(
                'Simpan Kata Sandi Baru',
                variant: 'accent',
                onPressed: () =>
                    s.submitUbahSandi('dummy', 'dummy1234', 'dummy1234'),
              ),
              const SizedBox(height: 10),
              AppButton(
                'Batal',
                variant: 'ghost',
                onPressed: () => s.go(Screen.empProfil),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ===== Employee Ubah Sandi Confirm =====
class EmpUbahSandiConfirmScreen extends StatelessWidget {
  const EmpUbahSandiConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return ConfirmScreen(
      icon: Icons.check,
      iconColor: context.success,
      iconBg: context.successSoft,
      title: 'Kata Sandi Diperbarui',
      subtitle: 'Gunakan kata sandi baru Anda saat masuk berikutnya',
      onDone: () => s.go(Screen.empProfil),
    );
  }
}

// ===== Employee Notifikasi =====
class EmpNotifikasiScreen extends StatelessWidget {
  const EmpNotifikasiScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final filtered = s.notifications
            .where(
              (n) => s.notifFilter == 'Semua' || n.kategori == s.notifFilter,
            )
            .toList();
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifikasi & Informasi',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pengumuman dan info dari Admin/HRD',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 32,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: ['Semua', 'Umum', 'Kebijakan', 'Acara', 'Darurat']
                      .map((f) {
                        final active = s.notifFilter == f;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => s.setNotifFilter(f),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? context.primary
                                    : context.primarySoft,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                f,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? Colors.white
                                      : context.primary,
                                ),
                              ),
                            ),
                          ),
                        );
                      })
                      .toList(),
                ),
              ),
              const SizedBox(height: 14),
              ...filtered.map(
                (n) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () => s.toggleNotifRead(n.id),
                    child: AppCard(
                      border: Border.all(
                        color: !n.dibaca ? context.accent : context.border,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: badgeBg(
                                          context,
                                          notifBadgeColor(n.kategori),
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        AppIcons.bell,
                                        size: 17,
                                        color: badgeColor(
                                          context,
                                          notifBadgeColor(n.kategori),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  n.judul,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                              if (!n.dibaca) ...[
                                                const SizedBox(width: 4),
                                                Container(
                                                  width: 7,
                                                  height: 7,
                                                  decoration: BoxDecoration(
                                                    color: context.accent,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${n.dari} · ${n.waktu}',
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: context.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              AppBadge(n.kategori, notifBadgeColor(n.kategori)),
                            ],
                          ),
                          if (s.expandedNotif == n.id) ...[
                            const SizedBox(height: 10),
                            const Divider(height: 1),
                            const SizedBox(height: 10),
                            Text(
                              n.isi,
                              style: TextStyle(
                                fontSize: 12,
                                color: context.muted,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
