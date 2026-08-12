import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'state.dart';
import 'widgets.dart';
import 'screens_guru.dart';
import 'screens_admin.dart';
import 'screens_lokasi.dart';

void main() {
  runApp(const AbsenkuApp());
}

class AbsenkuApp extends StatelessWidget {
  const AbsenkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: Consumer<AppState>(
        builder: (context, s, _) {
          return MaterialApp(
            title: 'Absenku',
            debugShowCheckedModeBanner: false,
            theme: appTheme(false),
            darkTheme: appTheme(true),
            themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const AppShell(),
          );
        },
      ),
    );
  }
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final showNav =
            s.screen != Screen.login &&
            s.screen != Screen.register &&
            s.screen != Screen.lupaSandi &&
            s.screen != Screen.lupaSandiConfirm;

        return Scaffold(
          backgroundColor: context.bg,
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _LiveClock(),
                      Row(
                        children: [
                          Icon(
                            Icons.signal_cellular_alt,
                            size: 14,
                            color: context.ink,
                          ),
                          const SizedBox(width: 5),
                          Icon(
                            Icons.battery_full,
                            size: 16,
                            color: context.ink,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildScreen(context, s),
                  ),
                ),
                if (showNav) _buildNav(context, s),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScreen(BuildContext context, AppState s) {
    switch (s.screen) {
      case Screen.login:
        return const LoginScreen();
      case Screen.register:
        return const RegisterScreen();
      case Screen.registerConfirm:
        return const RegisterConfirmScreen();
      case Screen.lupaSandi:
        return const LupaSandiScreen();
      case Screen.lupaSandiConfirm:
        return const LupaSandiConfirmScreen();
      case Screen.empHome:
        return const EmpHomeScreen();
      case Screen.empAbsen:
        return const EmpAbsenScreen();
      case Screen.empVerify:
        return const EmpVerifyScreen();
      case Screen.empConfirm:
        return const EmpConfirmScreen();
      case Screen.empLokasi:
        return const EmpLokasiScreen();
      case Screen.empIzin:
        return const EmpIzinScreen();
      case Screen.empIzinConfirm:
        return const EmpIzinConfirmScreen();
      case Screen.empLembur:
        return const EmpLemburScreen();
      case Screen.empLemburConfirm:
        return const EmpLemburConfirmScreen();
      case Screen.empJadwalMengajar:
        return const EmpJadwalMengajarScreen();
      case Screen.empRiwayat:
        return const EmpRiwayatScreen();
      case Screen.empProfil:
        return const EmpProfilScreen();
      case Screen.empUbahSandi:
        return const EmpUbahSandiScreen();
      case Screen.empUbahSandiConfirm:
        return const EmpUbahSandiConfirmScreen();
      case Screen.empNotifikasi:
        return const EmpNotifikasiScreen();
      case Screen.adminHome:
        return const AdminHomeScreen();
      case Screen.adminIzin:
        return const AdminIzinScreen();
      case Screen.adminKaryawan:
        return const AdminKaryawanScreen();
      case Screen.adminTambahGuru:
        return const AdminTambahGuruScreen();
      case Screen.adminLaporan:
        return const AdminLaporanScreen();
      case Screen.adminLaporanUnduhConfirm:
        return const AdminLaporanUnduhConfirmScreen();
      case Screen.adminProfil:
        return const AdminProfilScreen();
      case Screen.adminNotifikasi:
        return const AdminNotifikasiScreen();
      case Screen.adminNotifConfirm:
        return const AdminNotifConfirmScreen();
      case Screen.adminKelolaAdmin:
        return const AdminKelolaAdminScreen();
      case Screen.adminTambahAdmin:
        return const AdminTambahAdminScreen();
      case Screen.adminJadwal:
        return const AdminJadwalScreen();
      case Screen.adminTambahJadwal:
        return const AdminTambahJadwalScreen();
      case Screen.adminEditGuru:
        return const AdminEditGuruScreen();
      case Screen.adminLokasi:
        return const AdminLokasiScreen();
      case Screen.adminTambahLokasi:
        return const AdminTambahLokasiScreen();
      case Screen.adminEditLokasi:
        return const AdminEditLokasiScreen();
      case Screen.adminLokasiRequest:
        return const AdminLokasiRequestScreen();
      case Screen.empLokasiRequest:
        return const EmpLokasiRequestScreen();
      case Screen.empLokasiRequestConfirm:
        return const EmpLokasiRequestConfirmScreen();
      case Screen.empPinLokasi:
        return const EmpPinLokasiScreen();
      case Screen.adminRfid:
        return const AdminRfidScreen();
    }
  }

  Widget _buildNav(BuildContext context, AppState s) {
    final isAdmin = s.role == 'admin';
    final items = isAdmin
        ? [
            _NavItem(Screen.adminHome, 'Beranda', AppIcons.home),
            _NavItem(Screen.adminKaryawan, 'Guru', AppIcons.users),
            _NavItem(Screen.adminLaporan, 'Laporan', AppIcons.chart),
            _NavItem(Screen.adminProfil, 'Profil', AppIcons.user),
          ]
        : [
            _NavItem(Screen.empHome, 'Beranda', AppIcons.home),
            _NavItem(Screen.empAbsen, 'Absen', AppIcons.clock),
            _NavItem(Screen.empRiwayat, 'Riwayat', AppIcons.list),
            _NavItem(Screen.empProfil, 'Profil', AppIcons.user),
          ];

    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        border: Border(top: BorderSide(color: context.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.map((item) {
          final active = s.screen == item.screen;
          return GestureDetector(
            onTap: () => s.go(item.screen),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: active ? context.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    size: 20,
                    color: active ? context.accentDark : context.muted,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: active ? context.accentDark : context.muted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NavItem {
  final Screen screen;
  final String label;
  final IconData icon;
  _NavItem(this.screen, this.label, this.icon);
}

class _LiveClock extends StatefulWidget {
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
  Widget build(BuildContext context) {
    return Text(
      _time,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
