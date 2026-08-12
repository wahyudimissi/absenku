import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'state.dart';
import 'models.dart';
import 'widgets.dart';

// ===== Admin Home =====
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final pending = s.leaveRequests
            .where((r) => r.status == 'Menunggu')
            .toList();
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dashboard Admin',
                        style: TextStyle(fontSize: 11, color: context.muted),
                      ),
                      Text(
                        'Rabu, 5 Agustus 2026',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: context.primary,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => s.go(Screen.adminNotifikasi),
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
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: context.accent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${s.notifications.length}',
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
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.2,
                children: [
                  _statCard(
                    context,
                    '${s.todayStats.hadir}',
                    'Hadir',
                    'success',
                  ),
                  _statCard(
                    context,
                    '${s.todayStats.terlambat}',
                    'Terlambat',
                    'warning',
                  ),
                  _statCard(
                    context,
                    '${s.todayStats.izin}',
                    'Izin/Cuti',
                    'muted',
                  ),
                  _statCard(
                    context,
                    '${s.todayStats.alpha}',
                    'Alpha',
                    'danger',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Quick menu
              SizedBox(
                height: 80,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _quickMenu(
                      context,
                      s,
                      'Jadwal Mengajar',
                      AppIcons.clock,
                      () => s.go(Screen.adminJadwal),
                    ),
                    _quickMenu(
                      context,
                      s,
                      'Data Guru',
                      AppIcons.users,
                      () => s.go(Screen.adminKaryawan),
                    ),
                    _quickMenu(
                      context,
                      s,
                      'Kelola Admin',
                      AppIcons.user,
                      () => s.go(Screen.adminKelolaAdmin),
                    ),
                    _quickMenu(
                      context,
                      s,
                      'Lokasi Absen',
                      AppIcons.loc,
                      () => s.go(Screen.adminLokasi),
                    ),
                    _quickMenu(
                      context,
                      s,
                      'Absen RFID',
                      AppIcons.nfc,
                      () => s.go(Screen.adminRfid),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SectionTitle(
                'Perlu Persetujuan',
                actionLabel: 'Lihat semua',
                onAction: () => s.go(Screen.adminIzin),
              ),
              const SizedBox(height: 10),
              if (pending.isEmpty)
                Text(
                  'Tidak ada pengajuan menunggu.',
                  style: TextStyle(fontSize: 12, color: context.muted),
                )
              else
                ...pending.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: () => s.go(Screen.adminIzin),
                      child: AppCard(
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: context.warningSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                AppIcons.clock,
                                color: const Color(0xFF9A6A00),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pengajuan ${r.jenis} — ${r.name}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '${r.mulai}${r.mulai != r.selesai ? ' – ${r.selesai}' : ''} · Diajukan ${r.diajukan}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: context.muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              const SectionTitle('Aktivitas Terbaru'),
              const SizedBox(height: 10),
              if (s.history.isEmpty)
                Text(
                  'Belum ada aktivitas absen.',
                  style: TextStyle(fontSize: 12, color: context.muted),
                )
              else
                ...s.history
                    .take(5)
                    .map(
                      (h) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _activityRow(context, h),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _activityRow(BuildContext context, HistoryItem h) {
    final initials = h.name.split(' ').map((n) => n[0]).take(2).join();
    return AppCard(
      child: Row(
        children: [
          Avatar(initials, size: 36, radius: 10),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  h.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${h.tgl} · Masuk ${h.masuk == '-' ? '—' : h.masuk} · Keluar ${h.keluar == '-' ? '—' : h.keluar}',
                  style: TextStyle(fontSize: 11, color: context.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppBadge(h.status, h.color),
        ],
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    String num,
    String label,
    String color,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                num,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: context.primary,
                ),
              ),
              AppBadge('●', color),
            ],
          ),
          const SizedBox(height: 1),
          Text(label, style: TextStyle(fontSize: 11, color: context.muted)),
        ],
      ),
    );
  }

  Widget _quickMenu(
    BuildContext context,
    AppState s,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 120,
          child: AppCard(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: context.primary),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: context.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===== Admin Izin =====
class AdminIzinScreen extends StatelessWidget {
  const AdminIzinScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final filtered = s.leaveRequests
            .where((r) => s.izinFilter == 'Semua' || r.status == s.izinFilter)
            .toList();
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Persetujuan Izin / Cuti',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 32,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _filterBadge(
                      context,
                      s,
                      'Semua',
                      s.leaveRequests.length,
                      'primary',
                      () => s.setIzinFilter('Semua'),
                    ),
                    _filterBadge(
                      context,
                      s,
                      'Menunggu',
                      s.leaveRequests
                          .where((r) => r.status == 'Menunggu')
                          .length,
                      'warning',
                      () => s.setIzinFilter('Menunggu'),
                    ),
                    _filterBadge(
                      context,
                      s,
                      'Disetujui',
                      s.leaveRequests
                          .where((r) => r.status == 'Disetujui')
                          .length,
                      'success',
                      () => s.setIzinFilter('Disetujui'),
                    ),
                    _filterBadge(
                      context,
                      s,
                      'Ditolak',
                      s.leaveRequests
                          .where((r) => r.status == 'Ditolak')
                          .length,
                      'danger',
                      () => s.setIzinFilter('Ditolak'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                Text(
                  'Tidak ada data untuk filter ini.',
                  style: TextStyle(fontSize: 12, color: context.muted),
                )
              else
                ...filtered.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      '${r.jenis} · ${r.mulai}${r.mulai != r.selesai ? ' – ${r.selesai}' : ''}',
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
                              AppBadge(r.status, leaveBadgeColor(r.status)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              r.alasan,
                              style: TextStyle(
                                fontSize: 11,
                                color: context.muted,
                              ),
                            ),
                          ),
                          if (r.status == 'Menunggu') ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        s.approveLeave(r.id, 'Disetujui'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: context.successSoft,
                                      foregroundColor: context.success,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text(
                                      'Setujui',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        s.approveLeave(r.id, 'Ditolak'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: context.dangerSoft,
                                      foregroundColor: context.danger,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text(
                                      'Tolak',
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

  Widget _filterBadge(
    BuildContext context,
    AppState s,
    String label,
    int count,
    String color,
    VoidCallback onTap,
  ) {
    final active = s.izinFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active
                ? (color == 'primary'
                      ? context.primary
                      : badgeColor(context, color))
                : (color == 'primary'
                      ? context.primarySoft
                      : Colors.transparent),
            borderRadius: BorderRadius.circular(20),
            border: active ? null : Border.all(color: context.border),
          ),
          child: Text(
            '$label ($count)',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : context.primary,
            ),
          ),
        ),
      ),
    );
  }
}

// ===== Admin Karyawan =====
class AdminKaryawanScreen extends StatelessWidget {
  const AdminKaryawanScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final q = s.karyawanSearch.trim().toLowerCase();
        var filtered = s.employees.where((e) {
          if (s.karyawanFilter == 'Semua') {
            return true;
          }
          if (s.karyawanFilter == 'Aktif') {
            return e.active;
          }
          if (s.karyawanFilter == 'Nonaktif') {
            return !e.active;
          }
          return e.status == s.karyawanFilter;
        }).toList();
        if (q.isNotEmpty) {
          filtered = filtered
              .where((e) => e.name.toLowerCase().contains(q))
              .toList();
        }

        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data Guru',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 12),
              if (s.pendingRegistrations.isNotEmpty) ...[
                Text(
                  'Pendaftaran Menunggu Persetujuan (${s.pendingRegistrations.length})',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: context.accentDark,
                  ),
                ),
                const SizedBox(height: 8),
                ...s.pendingRegistrations.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _pendingRegRow(context, s, e.value, e.key),
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 14),
              ],
              AppButton(
                '+ Tambah Guru',
                variant: 'accent',
                onPressed: () => s.go(Screen.adminTambahGuru),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari nama guru...',
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20,
                    color: context.muted,
                  ),
                ),
                onChanged: s.setKaryawanSearch,
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 32,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _filterBadge(
                      context,
                      s,
                      'Semua',
                      s.employees.length,
                      'primary',
                    ),
                    _filterBadge(
                      context,
                      s,
                      'Hadir',
                      s.employees.where((e) => e.status == 'Hadir').length,
                      'success',
                    ),
                    _filterBadge(
                      context,
                      s,
                      'Terlambat',
                      s.employees.where((e) => e.status == 'Terlambat').length,
                      'warning',
                    ),
                    _filterBadge(
                      context,
                      s,
                      'Alpha',
                      s.employees.where((e) => e.status == 'Alpha').length,
                      'danger',
                    ),
                    _filterBadge(
                      context,
                      s,
                      'Aktif',
                      s.employees.where((e) => e.active).length,
                      'success',
                    ),
                    _filterBadge(
                      context,
                      s,
                      'Nonaktif',
                      s.employees.where((e) => !e.active).length,
                      'danger',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                Text(
                  q.isNotEmpty
                      ? 'Tidak ada guru dengan nama "${s.karyawanSearch}".'
                      : 'Tidak ada guru pada kategori ini.',
                  style: TextStyle(fontSize: 12, color: context.muted),
                )
              else
                ...filtered.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _employeeRow(context, s, e),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _filterBadge(
    BuildContext context,
    AppState s,
    String label,
    int count,
    String color,
  ) {
    final active = s.karyawanFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => s.setKaryawanFilter(label),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active
                ? (color == 'primary'
                      ? context.primary
                      : badgeColor(context, color))
                : (color == 'primary'
                      ? context.primarySoft
                      : Colors.transparent),
            borderRadius: BorderRadius.circular(20),
            border: active ? null : Border.all(color: context.border),
          ),
          child: Text(
            '$label ($count)',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : context.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _pendingRegRow(
    BuildContext context,
    AppState s,
    GuruRegistration reg,
    int i,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(
                reg.nama.split(' ').map((n) => n[0]).take(2).join(),
                size: 36,
                radius: 10,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reg.nama,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      reg.email.isEmpty ? reg.nip : reg.email,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: context.muted),
                    ),
                  ],
                ),
              ),
              AppBadge('Pending', 'warning'),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 8),
          _regInfo(context, 'NIP', reg.nip),
          _regInfo(context, 'Telepon', reg.telp),
          _regInfo(context, 'Jabatan', reg.jabatan),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  'Setujui',
                  variant: 'accent',
                  onPressed: () => s.approveRegistration(i),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  'Tolak',
                  variant: 'ghost',
                  onPressed: () => s.rejectRegistration(i),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _regInfo(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: context.muted),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _employeeRow(BuildContext context, AppState s, Employee e) {
    final i = s.employees.indexOf(e);
    return Opacity(
      opacity: e.active ? 1 : 0.6,
      child: AppCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Avatar(
                        e.name.split(' ').map((n) => n[0]).take(2).join(),
                        size: 36,
                        radius: 10,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              e.pos,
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AppBadge(e.status, e.color),
                    const SizedBox(height: 4),
                    Text(
                      e.time,
                      style: TextStyle(fontSize: 10, color: context.muted),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Status Akun: ',
                  style: TextStyle(fontSize: 11, color: context.muted),
                ),
                Text(
                  e.active ? 'Aktif' : 'Nonaktif',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: e.active ? context.success : context.danger,
                  ),
                ),
                const Spacer(),
                AppToggle(
                  value: e.active,
                  onChanged: () => s.toggleEmployeeActive(i),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => s.startEditEmployee(i),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: context.primarySoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      AppIcons.edit,
                      size: 15,
                      color: context.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => s.deleteEmployee(i),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: context.dangerSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      AppIcons.trash,
                      size: 15,
                      color: context.danger,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ===== Admin Edit Guru =====
class AdminEditGuruScreen extends StatelessWidget {
  const AdminEditGuruScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final e = s.employees[s.editingEmployeeIndex ?? 0];
    final namaCtrl = TextEditingController(text: e.name);
    final jabatanCtrl = TextEditingController(text: e.pos);
    final emailCtrl = TextEditingController(text: e.email);
    final sandiCtrl = TextEditingController(text: e.sandi);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Edit Data Guru',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: context.primary,
            ),
          ),
          const SizedBox(height: 14),
          _field('Nama Lengkap', '', namaCtrl),
          _field('Jabatan / Mata Pelajaran', '', jabatanCtrl),
          _field('Email', '', emailCtrl),
          PasswordField(label: 'Kata Sandi', hint: '', controller: sandiCtrl),
          const SizedBox(height: 6),
          AppButton(
            'Simpan Perubahan',
            variant: 'accent',
            onPressed: () => s.submitEditKaryawan(
              namaCtrl.text,
              jabatanCtrl.text,
              emailCtrl.text,
              sandiCtrl.text,
            ),
          ),
          const SizedBox(height: 10),
          AppButton(
            'Batal',
            variant: 'ghost',
            onPressed: () => s.go(Screen.adminKaryawan),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, String hint, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            decoration: InputDecoration(hintText: hint),
          ),
        ],
      ),
    );
  }
}

// ===== Admin Tambah Guru =====
class AdminTambahGuruScreen extends StatelessWidget {
  const AdminTambahGuruScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final namaCtrl = TextEditingController();
    final nipCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final jabatanCtrl = TextEditingController();
    final sandiCtrl = TextEditingController();
    final rfidCtrl = TextEditingController();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tambah Guru Baru',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: context.primary,
            ),
          ),
          const SizedBox(height: 14),
          _field('Nama Lengkap', '', namaCtrl),
          _field('NIP / No. Induk Guru', '', nipCtrl),
          _field('Email', '', emailCtrl),
          _field('Jabatan / Mata Pelajaran', '', jabatanCtrl),
          _field('No. Kartu RFID', 'Tempel kartu ke pembaca', rfidCtrl),
          PasswordField(
            label: 'Kata Sandi Awal',
            hint: '',
            controller: sandiCtrl,
          ),
          const SizedBox(height: 6),
          AppButton(
            'Simpan Guru',
            variant: 'accent',
            onPressed: () => s.submitKaryawan(
              namaCtrl.text,
              jabatanCtrl.text,
              emailCtrl.text,
              sandiCtrl.text,
              nip: nipCtrl.text,
              rfidCard: rfidCtrl.text,
            ),
          ),
          const SizedBox(height: 10),
          AppButton(
            'Batal',
            variant: 'ghost',
            onPressed: () => s.go(Screen.adminKaryawan),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    String hint,
    TextEditingController ctrl, {
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            obscureText: obscure,
            decoration: InputDecoration(hintText: hint),
          ),
        ],
      ),
    );
  }
}

// ===== Admin Laporan =====
class AdminLaporanScreen extends StatelessWidget {
  const AdminLaporanScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final d = laporanData[s.laporanPeriode] ?? laporanData['Agustus 2026']!;
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Laporan Kehadiran',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: context.primary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.primarySoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      s.laporanPeriode,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: context.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tingkat Kehadiran — ${s.laporanPeriode}',
                      style: TextStyle(fontSize: 11, color: context.muted),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 100,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: d.chart.asMap().entries.map((e) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.accent,
                                            AppColors.accentDark,
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(6),
                                              bottom: Radius.circular(2),
                                            ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ['S', 'S', 'R', 'K', 'J', 'S', 'M'][e.key],
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: context.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  StatPill(d.hadir, 'Kehadiran', 'success'),
                  const SizedBox(width: 10),
                  StatPill(d.telat, 'Keterlambatan', 'warning'),
                  const SizedBox(width: 10),
                  StatPill(d.cuti, 'Cuti Terpakai', 'muted'),
                ],
              ),
              const SizedBox(height: 16),
              if (s.showPeriodePicker)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilih Periode Laporan',
                        style: TextStyle(fontSize: 11, color: context.muted),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: s.laporanPeriode,
                        items: laporanData.keys
                            .map(
                              (p) => DropdownMenuItem(value: p, child: Text(p)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            s.terapkanPeriode(v ?? s.laporanPeriode),
                      ),
                      const SizedBox(height: 10),
                      AppButton(
                        'Terapkan',
                        variant: 'accent',
                        onPressed: () => s.terapkanPeriode(s.laporanPeriode),
                      ),
                    ],
                  ),
                ),
              if (s.showPeriodePicker) const SizedBox(height: 10),
              AppButton(
                'Unduh Laporan (.xlsx)',
                onPressed: () => s.go(Screen.adminLaporanUnduhConfirm),
              ),
              const SizedBox(height: 10),
              AppButton(
                s.showPeriodePicker
                    ? 'Tutup Pengaturan Periode'
                    : 'Atur Periode Laporan',
                variant: 'ghost',
                onPressed: s.togglePeriodePicker,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ===== Admin Laporan Unduh Confirm =====
class AdminLaporanUnduhConfirmScreen extends StatelessWidget {
  const AdminLaporanUnduhConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return ConfirmScreen(
      icon: Icons.check,
      iconColor: context.success,
      iconBg: context.successSoft,
      title: 'Laporan Siap Diunduh',
      subtitle: 'File telah dibuat dan tersimpan di perangkat',
      rows: [
        ProfileRow(
          'Nama File',
          'Laporan_Kehadiran_${s.laporanPeriode.replaceAll(' ', '_')}.xlsx',
        ),
        ProfileRow('Periode', s.laporanPeriode),
        const ProfileRow('Ukuran', '48 KB'),
      ],
      onDone: () => s.go(Screen.adminLaporan),
    );
  }
}

// ===== Admin Profil =====
bool _logoPicking = false;

class AdminProfilScreen extends StatelessWidget {
  const AdminProfilScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            children: [
              GestureDetector(
                onTap: () async {
                  if (_logoPicking) return;
                  _logoPicking = true;
                  try {
                    final picker = ImagePicker();
                    final x = await picker.pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 512,
                      maxHeight: 512,
                      imageQuality: 85,
                    );
                    if (x != null) {
                      final bytes = await x.readAsBytes();
                      // ignore: use_build_context_synchronously
                      context.read<AppState>().setLogoSekolah(bytes);
                    }
                  } finally {
                    _logoPicking = false;
                  }
                },
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: s.logoSekolah != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.memory(
                            s.logoSekolah!,
                            fit: BoxFit.cover,
                            width: 76,
                            height: 76,
                          ),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.access_time,
                              color: Colors.white,
                              size: 30,
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Logo',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 6),
              if (s.logoSekolah != null)
                GestureDetector(
                  onTap: () => context.read<AppState>().setLogoSekolah(null),
                  child: Text(
                    'Hapus Logo',
                    style: TextStyle(
                      fontSize: 11,
                      color: context.danger,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                )
              else
                Text(
                  'Tap untuk unggah logo sekolah',
                  style: TextStyle(fontSize: 11, color: context.muted),
                ),
              const SizedBox(height: 12),
              Text(
                'Admin',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              Text(
                'Administrator Sistem',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 18),
              ProfileRow(
                'Email',
                s.currentAdminEmail.isEmpty ? '-' : s.currentAdminEmail,
              ),
              const SizedBox(height: 10),
              const ProfileRow(
                'Hak Akses',
                'Kelola Guru, Laporan, Persetujuan',
              ),
              const SizedBox(height: 10),
              if (s.editInstansi)
                _EditInstansiCard()
              else
                AppCard(
                  child: Row(
                    children: [
                      Text(
                        'Instansi',
                        style: TextStyle(fontSize: 12, color: context.muted),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.instansiNama,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          s.setEditInstansi(true);
                        },
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: context.primarySoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            AppIcons.edit,
                            size: 13,
                            color: context.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              AppButton(
                'Kelola Pengguna Admin',
                variant: 'ghost',
                onPressed: () => s.go(Screen.adminKelolaAdmin),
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

// ===== Admin Notifikasi =====
class AdminNotifikasiScreen extends StatelessWidget {
  const AdminNotifikasiScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final judulCtrl = TextEditingController();
        final isiCtrl = TextEditingController();
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kirim Notifikasi & Informasi',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 14),
              const FieldLabel('Kategori'),
              const SizedBox(height: 6),
              Row(
                children: ['Umum', 'Kebijakan', 'Acara', 'Darurat'].map((k) {
                  final active = s.notifKategori == k;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ElevatedButton(
                        onPressed: () => s.setNotifKategori(k),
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
                          k,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const FieldLabel('Judul'),
              const SizedBox(height: 6),
              TextField(
                controller: judulCtrl,
                decoration: InputDecoration(
                  hintText: 'contoh: Rapat Evaluasi Bulanan',
                ),
              ),
              const SizedBox(height: 14),
              const FieldLabel('Isi Pesan'),
              const SizedBox(height: 6),
              TextField(
                controller: isiCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tulis informasi yang ingin disampaikan...',
                ),
              ),
              const SizedBox(height: 14),
              const FieldLabel('Target Penerima'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: 'Semua Guru',
                items: ['Semua Guru', 'Guru Aktif Saja']
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (_) {},
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kirim Melalui',
                      style: TextStyle(fontSize: 11, color: context.muted),
                    ),
                    _channelToggle(
                      context,
                      s,
                      'Notifikasi Aplikasi',
                      'aplikasi',
                      s.kirimAplikasi,
                    ),
                    _channelToggle(context, s, 'Email', 'email', s.kirimEmail),
                    _channelToggle(
                      context,
                      s,
                      'SMS / WhatsApp',
                      'sms',
                      s.kirimSms,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                'Kirim Sekarang',
                variant: 'accent',
                icon: const Icon(AppIcons.send, size: 16),
                onPressed: () =>
                    s.submitNotif(judulCtrl.text, isiCtrl.text, 'Semua Guru'),
              ),
              const SizedBox(height: 20),
              const SectionTitle('Riwayat Terkirim'),
              const SizedBox(height: 10),
              ...s.notifications.map(
                (n) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.judul,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Ke: ${n.target} · ${n.waktu}',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: context.muted,
                                ),
                              ),
                              Text(
                                'Via ${(n.kanal ?? ['Aplikasi']).join(', ')}',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: context.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppBadge(n.kategori, notifBadgeColor(n.kategori)),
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

  Widget _channelToggle(
    BuildContext context,
    AppState s,
    String label,
    String ch,
    bool value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          AppToggle(value: value, onChanged: () => s.toggleKirimChannel(ch)),
        ],
      ),
    );
  }
}

// ===== Admin Notif Confirm =====
class AdminNotifConfirmScreen extends StatelessWidget {
  const AdminNotifConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return ConfirmScreen(
      icon: Icons.check,
      iconColor: context.success,
      iconBg: context.successSoft,
      title: 'Notifikasi Terkirim',
      subtitle: 'Informasi telah dikirim ke penerima terpilih',
      rows: [
        ProfileRow('Kategori', s.lastNotif?.kategori ?? '—'),
        ProfileRow('Judul', s.lastNotif?.judul ?? '—'),
        ProfileRow('Target', s.lastNotif?.target ?? '—'),
        ProfileRow(
          'Kirim Melalui',
          (s.lastNotif?.kanal ?? ['Aplikasi']).join(', '),
        ),
      ],
      onDone: () => s.go(Screen.adminNotifikasi),
    );
  }
}

// ===== Admin Kelola Admin =====
class AdminKelolaAdminScreen extends StatelessWidget {
  const AdminKelolaAdminScreen({super.key});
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
                'Kelola Pengguna Admin',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Atur akun yang memiliki akses Admin/HRD',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 14),
              AppButton(
                '+ Tambah Admin',
                variant: 'accent',
                onPressed: () => s.go(Screen.adminTambahAdmin),
              ),
              const SizedBox(height: 16),
              ...s.adminUsers.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _adminRow(context, s, e.value, e.key),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _adminRow(BuildContext context, AppState s, AdminUser a, int i) {
    return Opacity(
      opacity: a.active ? 1 : 0.6,
      child: AppCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Avatar(
                        a.name.split(' ').map((n) => n[0]).take(2).join(),
                        size: 36,
                        radius: 10,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              a.email,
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
                AppBadge(
                  a.active ? 'Aktif' : 'Nonaktif',
                  a.active ? 'success' : 'danger',
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                a.akses,
                style: TextStyle(fontSize: 11, color: context.muted),
              ),
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                AppToggle(
                  value: a.active,
                  onChanged: () => s.toggleAdminActive(i),
                ),
                const SizedBox(width: 8),
                Text(
                  a.active ? 'Aktif' : 'Nonaktif',
                  style: TextStyle(fontSize: 11, color: context.muted),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => s.deleteAdmin(i),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: context.dangerSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      AppIcons.trash,
                      size: 15,
                      color: context.danger,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ===== Admin Tambah Admin =====
class AdminTambahAdminScreen extends StatelessWidget {
  const AdminTambahAdminScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final namaCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final sandiCtrl = TextEditingController();
    final akses = <String>{'Kelola Guru', 'Laporan', 'Persetujuan Izin'};
    return StatefulBuilder(
      builder: (context, setState) {
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah Admin Baru',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 14),
              _field('Nama Lengkap', '', namaCtrl),
              _field('Email', '', emailCtrl),
              PasswordField(
                label: 'Kata Sandi Awal',
                hint: '',
                controller: sandiCtrl,
              ),
              const FieldLabel('Hak Akses'),
              const SizedBox(height: 8),
              ...[
                'Kelola Guru',
                'Laporan',
                'Persetujuan Izin',
                'Kelola Admin',
              ].map((h) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: akses.contains(h),
                          onChanged: (v) => setState(() {
                            if (v == true) {
                              akses.add(h);
                            } else {
                              akses.remove(h);
                            }
                          }),
                          activeColor: AppColors.accent,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        Text(
                          h,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 6),
              AppButton(
                'Simpan Admin',
                variant: 'accent',
                onPressed: () => s.submitAdmin(
                  namaCtrl.text,
                  emailCtrl.text,
                  sandiCtrl.text,
                  akses.toList(),
                ),
              ),
              const SizedBox(height: 10),
              AppButton(
                'Batal',
                variant: 'ghost',
                onPressed: () => s.go(Screen.adminKelolaAdmin),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _field(String label, String hint, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            decoration: InputDecoration(hintText: hint),
          ),
        ],
      ),
    );
  }
}

// ===== Admin Jadwal Mengajar =====
class AdminJadwalScreen extends StatelessWidget {
  const AdminJadwalScreen({super.key});

  static const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final guruNames = ['Semua', ...s.employees.map((e) => e.name).toSet()];
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jadwal Mengajar Guru',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola jadwal pelajaran untuk setiap guru',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 14),
              AppButton(
                '+ Tambah Jadwal',
                variant: 'accent',
                onPressed: () => s.go(Screen.adminTambahJadwal),
              ),
              const SizedBox(height: 14),
              // Filter hari
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _hari.map((h) {
                    final active = s.jadwalHari == h;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => s.setJadwalHari(h),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: active ? context.primary : context.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: context.border),
                          ),
                          child: Text(
                            h,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: active ? Colors.white : context.muted,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              // Filter guru
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: guruNames.map((g) {
                    final active = s.jadwalFilter == g;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => s.setJadwalFilter(g),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: active ? context.accent : context.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: context.border),
                          ),
                          child: Text(
                            g,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: active ? Colors.white : context.muted,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
              if (s.filteredSchedules.isEmpty)
                Text(
                  'Tidak ada jadwal untuk hari ini.',
                  style: TextStyle(fontSize: 12, color: context.muted),
                )
              else
                ...s.filteredSchedules.map(
                  (j) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _jadwalRow(context, s, j),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _jadwalRow(BuildContext context, AppState s, TeachingSchedule j) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(AppIcons.clock, size: 18, color: context.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  j.mapel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${j.jam} · ${j.kelas}',
                  style: TextStyle(fontSize: 11, color: context.muted),
                ),
                Text(
                  j.guru,
                  style: TextStyle(fontSize: 10, color: context.muted),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => s.deleteJadwal(j.id!),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: context.dangerSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(AppIcons.trash, size: 15, color: context.danger),
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Admin Tambah Jadwal =====
class AdminTambahJadwalScreen extends StatelessWidget {
  const AdminTambahJadwalScreen({super.key});

  static const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final guruCtrl = TextEditingController();
    final jamCtrl = TextEditingController();
    final kelasCtrl = TextEditingController();
    final mapelCtrl = TextEditingController();
    final hariCtrl = TextEditingController(text: 'Senin');

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tambah Jadwal Mengajar',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: context.primary,
            ),
          ),
          const SizedBox(height: 14),
          // Guru dropdown
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel('Pilih Guru'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(hintText: 'Pilih guru...'),
                  items: s.employees
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.name,
                          child: Text(e.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => guruCtrl.text = v ?? '',
                ),
              ],
            ),
          ),
          // Hari dropdown
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel('Hari'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: 'Senin',
                  decoration: const InputDecoration(hintText: 'Pilih hari...'),
                  items: _hari
                      .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                      .toList(),
                  onChanged: (v) => hariCtrl.text = v ?? 'Senin',
                ),
              ],
            ),
          ),
          _field('Jam', '', jamCtrl),
          _field('Kelas', '', kelasCtrl),
          _field('Mata Pelajaran', '', mapelCtrl),
          const SizedBox(height: 6),
          AppButton(
            'Simpan Jadwal',
            variant: 'accent',
            onPressed: () {
              s.submitJadwal(
                guru: guruCtrl.text,
                hari: hariCtrl.text,
                jam: jamCtrl.text,
                kelas: kelasCtrl.text,
                mapel: mapelCtrl.text,
              );
              s.go(Screen.adminJadwal);
            },
          ),
          const SizedBox(height: 10),
          AppButton(
            'Batal',
            variant: 'ghost',
            onPressed: () => s.go(Screen.adminJadwal),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, String hint, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            decoration: InputDecoration(hintText: hint),
          ),
        ],
      ),
    );
  }
}

// ===== Edit Instansi with Map + Radius =====
class _EditInstansiCard extends StatefulWidget {
  @override
  State<_EditInstansiCard> createState() => _EditInstansiCardState();
}

class _EditInstansiCardState extends State<_EditInstansiCard> {
  late final TextEditingController namaCtrl;
  late final TextEditingController alamatCtrl;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    namaCtrl = TextEditingController(text: s.instansiNama);
    alamatCtrl = TextEditingController(text: s.instansiAlamat);
  }

  @override
  void dispose() {
    namaCtrl.dispose();
    alamatCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _simpan() {
    if (namaCtrl.text.isEmpty) {
      _showSnack('Nama instansi wajib diisi');
      return;
    }
    final s = context.read<AppState>();
    s.simpanInstansiLengkap(
      nama: namaCtrl.text,
      alamat: alamatCtrl.text,
      lat: s.instansiLat ?? -6.2088,
      lng: s.instansiLng ?? 106.8456,
      radius: s.instansiRadius,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel('Nama Instansi'),
          const SizedBox(height: 6),
          TextField(
            controller: namaCtrl,
            decoration: InputDecoration(
              hintText: 'contoh: SMK Negeri 1 Jakarta',
            ),
          ),
          const SizedBox(height: 14),
          const FieldLabel('Alamat'),
          const SizedBox(height: 6),
          TextField(
            controller: alamatCtrl,
            decoration: InputDecoration(hintText: 'Masukkan alamat instansi'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  'Simpan',
                  variant: 'accent',
                  onPressed: _simpan,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  'Batal',
                  variant: 'ghost',
                  onPressed: () => context.read<AppState>().batalEditInstansi(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ===== Admin RFID Absen (mesin external) =====
class AdminRfidScreen extends StatefulWidget {
  const AdminRfidScreen({super.key});
  @override
  State<AdminRfidScreen> createState() => _AdminRfidScreenState();
}

class _AdminRfidScreenState extends State<AdminRfidScreen> {
  final _uidCtrl = TextEditingController();
  bool _processing = false;

  @override
  void dispose() {
    _uidCtrl.dispose();
    super.dispose();
  }

  Future<void> _proses() async {
    final uid = _uidCtrl.text.trim();
    if (uid.isEmpty) return;
    setState(() => _processing = true);
    final s = context.read<AppState>();
    await s.absenRfid(uid);
    if (!mounted) return;
    setState(() => _processing = false);
    _uidCtrl.clear();
    final msg = s.rfidMessage ?? s.rfidLastError;
    if (msg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          backgroundColor: s.rfidLastError != null ? null : Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final terdaftar = s.employees
            .where((e) => e.rfidCard.isNotEmpty)
            .toList();
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Absen RFID (Mesin External)',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tempel kartu RFID ke pembaca external, UID akan muncul otomatis. Atau input UID manual.',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 18),
              AppCard(
                child: Column(
                  children: [
                    Icon(AppIcons.nfc, size: 48, color: context.accent),
                    const SizedBox(height: 10),
                    Text(
                      'Menunggu kartu...',
                      style: TextStyle(fontSize: 12, color: context.muted),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _uidCtrl,
                      decoration: InputDecoration(
                        hintText: 'UID kartu (otomatis/manual)',
                        prefixIcon: Icon(AppIcons.nfc, size: 18),
                      ),
                      onSubmitted: (_) => _proses(),
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      _processing ? 'Memproses...' : 'Proses Absen',
                      variant: 'accent',
                      onPressed: _processing ? null : _proses,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const SectionTitle('Guru dengan Kartu RFID Terdaftar'),
              const SizedBox(height: 10),
              if (terdaftar.isEmpty)
                Text(
                  'Belum ada guru terdaftar kartu RFID.',
                  style: TextStyle(fontSize: 12, color: context.muted),
                )
              else
                ...terdaftar.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: Row(
                        children: [
                          Icon(AppIcons.nfc, size: 18, color: context.accent),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'UID: ${e.rfidCard}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: context.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppBadge(
                            e.active ? 'Aktif' : 'Nonaktif',
                            e.active ? 'success' : 'muted',
                          ),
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
