import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'state.dart';
import 'models.dart';
import 'widgets.dart';

class _MapZoomButtons extends StatelessWidget {
  final MapController controller;
  const _MapZoomButtons({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 8,
      bottom: 8,
      child: Column(
        children: [
          FloatingActionButton.small(
            heroTag: null,
            onPressed: () => controller.move(
              controller.camera.center,
              (controller.camera.zoom + 1).clamp(1, 19),
            ),
            child: const Icon(Icons.add, size: 20),
          ),
          const SizedBox(height: 4),
          FloatingActionButton.small(
            heroTag: null,
            onPressed: () => controller.move(
              controller.camera.center,
              (controller.camera.zoom - 1).clamp(1, 19),
            ),
            child: const Icon(Icons.remove, size: 20),
          ),
        ],
      ),
    );
  }
}

// ===== Admin: Kelola Lokasi =====
class AdminLokasiScreen extends StatelessWidget {
  const AdminLokasiScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, s, _) {
        final pendingReqs = s.locationRequests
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
                  Text(
                    'Lokasi Absen',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: context.primary,
                    ),
                  ),
                  AppButton(
                    'Tambah Lokasi',
                    variant: 'accent',
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    maxWidth: 160,
                    onPressed: () => s.go(Screen.adminTambahLokasi),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Titik absen (geofencing) · Radius ditentukan admin per lokasi',
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
              const SizedBox(height: 14),

              // Pending requests
              if (pendingReqs.isNotEmpty) ...[
                SectionTitle('Pengajuan Lokasi Menunggu'),
                const SizedBox(height: 10),
                ...pendingReqs.map((r) {
                  final idx = s.locationRequests.indexOf(r);
                  return _lokasiRequestCard(context, s, r, idx);
                }),
                const SizedBox(height: 16),
              ],

              // Active locations
              SectionTitle(
                'Titik Lokasi Terdaftar',
                actionLabel: s.locationRequests.isNotEmpty
                    ? 'Lihat semua pengajuan'
                    : null,
                onAction: s.locationRequests.isNotEmpty
                    ? () => s.go(Screen.adminLokasiRequest)
                    : null,
              ),
              const SizedBox(height: 10),
              if (s.locations.isEmpty)
                AppCard(
                  child: Text(
                    'Belum ada lokasi terdaftar. Klik "Tambah Lokasi" untuk menambahkan titik absen sekolah.',
                    style: TextStyle(fontSize: 12, color: context.muted),
                  ),
                )
              else
                ...s.locations.asMap().entries.map((e) {
                  return _lokasiCard(context, s, e.value, e.key);
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _lokasiCard(
    BuildContext context,
    AppState s,
    AbsenLocation loc,
    int idx,
  ) {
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
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: badgeBg(context, tipeColor),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                AppIcons.loc,
                size: 20,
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
                  const SizedBox(height: 2),
                  Text(
                    loc.alamat.isEmpty
                        ? '${loc.lat.toStringAsFixed(5)}, ${loc.lng.toStringAsFixed(5)}'
                        : loc.alamat,
                    style: TextStyle(fontSize: 11, color: context.muted),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Radius ${loc.radius}m',
                    style: TextStyle(fontSize: 10, color: context.muted),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') {
                  s.startEditLokasi(idx);
                } else if (v == 'toggle') {
                  s.toggleLokasiActive(idx);
                } else if (v == 'delete') {
                  s.deleteLokasi(idx);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(loc.aktif ? 'Nonaktifkan' : 'Aktifkan'),
                ),
                const PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _lokasiRequestCard(
    BuildContext context,
    AppState s,
    LocationRequest r,
    int idx,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.loc, size: 18, color: context.warning),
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
                AppBadge(
                  r.tipe == 'dinas_luar' ? 'Dinas Luar' : 'Custom',
                  'warning',
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Guru: ${r.guru}',
              style: TextStyle(fontSize: 11, color: context.muted),
            ),
            if (r.alamat.isNotEmpty)
              Text(
                r.alamat,
                style: TextStyle(fontSize: 11, color: context.muted),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              '${r.lat.toStringAsFixed(5)}, ${r.lng.toStringAsFixed(5)} · Radius ${r.radius}m',
              style: TextStyle(fontSize: 10, color: context.muted),
            ),
            if (r.alasan != '(tidak diisi)')
              Text(
                'Alasan: ${r.alasan}',
                style: TextStyle(fontSize: 11, color: context.muted),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    'Tolak',
                    variant: 'danger',
                    onPressed: () => s.rejectLokasiRequest(idx),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    'Setujui',
                    variant: 'accent',
                    onPressed: () => _showApproveDialog(context, s, idx),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showApproveDialog(BuildContext context, AppState s, int idx) {
    final ctrl = TextEditingController(text: '100');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Setujui Pengajuan Lokasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tentukan radius absensi (meter) untuk lokasi ini:'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Radius (meter)',
                hintText: '100',
                suffixText: 'meter',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final radius = int.tryParse(ctrl.text) ?? 100;
              Navigator.pop(ctx);
              s.approveLokasiRequest(idx, radius: radius);
            },
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
  }
}

// ===== Admin: Tambah Lokasi (with map) =====
class AdminTambahLokasiScreen extends StatefulWidget {
  const AdminTambahLokasiScreen({super.key});
  @override
  State<AdminTambahLokasiScreen> createState() =>
      _AdminTambahLokasiScreenState();
}

class _AdminTambahLokasiScreenState extends State<AdminTambahLokasiScreen> {
  final namaCtrl = TextEditingController();
  final alamatCtrl = TextEditingController();
  final radiusCtrl = TextEditingController(text: '100');
  String _tipe = 'sekolah';
  double? _lat;
  double? _lng;
  String _statusText = 'Belum ada titik dipilih';
  bool _loading = false;
  final MapController _mapCtrl = MapController();

  @override
  void dispose() {
    namaCtrl.dispose();
    alamatCtrl.dispose();
    radiusCtrl.dispose();
    super.dispose();
  }

  Future<void> _cariAlamat() async {
    if (alamatCtrl.text.isEmpty) return;
    final s = context.read<AppState>();
    setState(() => _loading = true);
    final result = await s.geocodeAddress(alamatCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (result == null) {
      _showSnack('Alamat tidak ditemukan');
      return;
    }
    setState(() {
      _lat = result.lat;
      _lng = result.lng;
      _statusText = 'Titik ditemukan dari alamat';
    });
    _mapCtrl.move(LatLng(result.lat, result.lng), 16);
  }

  Future<void> _gunakanGPS() async {
    final s = context.read<AppState>();
    setState(() => _loading = true);
    final pos = await s.getCurrentPosition();
    if (!mounted) return;
    setState(() => _loading = false);
    if (pos == null) {
      _showSnack('Tidak dapat mengakses GPS. Periksa izin lokasi.');
      return;
    }
    final alamat = await s.reverseGeocode(pos.lat, pos.lng);
    if (!mounted) return;
    setState(() {
      _lat = pos.lat;
      _lng = pos.lng;
      if (alamat.isNotEmpty && alamatCtrl.text.isEmpty) {
        alamatCtrl.text = alamat;
      }
      _statusText =
          'Titik dari GPS (akurasi ±${pos.accuracy.toStringAsFixed(0)}m)';
    });
    _mapCtrl.move(LatLng(pos.lat, pos.lng), 16);
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _simpan() {
    if (namaCtrl.text.isEmpty) {
      _showSnack('Nama lokasi wajib diisi');
      return;
    }
    if (_lat == null || _lng == null) {
      _showSnack('Pilih titik lokasi di map, cari alamat, atau gunakan GPS');
      return;
    }
    final radius = int.tryParse(radiusCtrl.text) ?? 100;
    context.read<AppState>().submitLokasi(
      namaCtrl.text,
      alamatCtrl.text,
      _lat!,
      _lng!,
      radius: radius,
      tipe: _tipe,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tambah Lokasi Absen',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: context.primary,
            ),
          ),
          const SizedBox(height: 14),
          _field('Nama Lokasi', 'cth: Sekolah, Cabang...', namaCtrl),
          _field('Alamat', 'Masukkan alamat lalu klik Cari', alamatCtrl),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  'Cari Alamat',
                  variant: 'ghost',
                  icon: const Icon(Icons.search, size: 16),
                  onPressed: _loading ? null : _cariAlamat,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  'Gunakan GPS',
                  variant: 'ghost',
                  icon: const Icon(AppIcons.loc, size: 16),
                  onPressed: _loading ? null : _gunakanGPS,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Map
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 250,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapCtrl,
                    options: MapOptions(
                      initialCenter: LatLng(_lat ?? -6.2088, _lng ?? 106.8456),
                      initialZoom: 14,
                      onTap: (tapPos, latLng) {
                        setState(() {
                          _lat = latLng.latitude;
                          _lng = latLng.longitude;
                          _statusText =
                              'Titik: ${latLng.latitude.toStringAsFixed(5)}, ${latLng.longitude.toStringAsFixed(5)}';
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.absen_guru',
                      ),
                      if (_lat != null && _lng != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(_lat!, _lng!),
                              width: 40,
                              height: 40,
                              child: Icon(
                                AppIcons.loc,
                                color: context.accent,
                                size: 36,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  _MapZoomButtons(controller: _mapCtrl),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _loading ? 'Memproses...' : _statusText,
            style: TextStyle(fontSize: 11, color: context.muted),
          ),
          const SizedBox(height: 14),
          _field('Radius (meter)', '100', radiusCtrl),
          const SizedBox(height: 6),
          // Tipe lokasi
          FieldLabel('Tipe Lokasi'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Sekolah'),
                selected: _tipe == 'sekolah',
                onSelected: (_) => setState(() => _tipe = 'sekolah'),
              ),
              ChoiceChip(
                label: const Text('Dinas Luar'),
                selected: _tipe == 'dinas_luar',
                onSelected: (_) => setState(() => _tipe = 'dinas_luar'),
              ),
              ChoiceChip(
                label: const Text('Custom'),
                selected: _tipe == 'custom',
                onSelected: (_) => setState(() => _tipe = 'custom'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppButton('Simpan Lokasi', variant: 'accent', onPressed: _simpan),
          const SizedBox(height: 10),
          AppButton(
            'Batal',
            variant: 'ghost',
            onPressed: () => s.go(Screen.adminLokasi),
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

// ===== Admin: Edit Lokasi =====
class AdminEditLokasiScreen extends StatefulWidget {
  const AdminEditLokasiScreen({super.key});
  @override
  State<AdminEditLokasiScreen> createState() => _AdminEditLokasiScreenState();
}

class _AdminEditLokasiScreenState extends State<AdminEditLokasiScreen> {
  late final TextEditingController namaCtrl;
  late final TextEditingController alamatCtrl;
  late final TextEditingController radiusCtrl;
  String _tipe = 'sekolah';
  double? _lat;
  double? _lng;
  String _statusText = '';
  bool _loading = false;
  final MapController _mapCtrl = MapController();
  bool _inited = false;

  @override
  void dispose() {
    namaCtrl.dispose();
    alamatCtrl.dispose();
    radiusCtrl.dispose();
    super.dispose();
  }

  void _initControllers(AppState s) {
    if (_inited || s.editingLocationIndex == null) return;
    final loc = s.locations[s.editingLocationIndex!];
    namaCtrl = TextEditingController(text: loc.nama);
    alamatCtrl = TextEditingController(text: loc.alamat);
    radiusCtrl = TextEditingController(text: loc.radius.toString());
    _tipe = loc.tipe;
    _lat = loc.lat;
    _lng = loc.lng;
    _statusText =
        'Titik: ${loc.lat.toStringAsFixed(5)}, ${loc.lng.toStringAsFixed(5)}';
    _inited = true;
  }

  Future<void> _cariAlamat() async {
    if (alamatCtrl.text.isEmpty) return;
    final s = context.read<AppState>();
    setState(() => _loading = true);
    final result = await s.geocodeAddress(alamatCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (result == null) {
      _showSnack('Alamat tidak ditemukan');
      return;
    }
    setState(() {
      _lat = result.lat;
      _lng = result.lng;
      _statusText = 'Titik ditemukan dari alamat';
    });
    _mapCtrl.move(LatLng(result.lat, result.lng), 16);
  }

  Future<void> _gunakanGPS() async {
    final s = context.read<AppState>();
    setState(() => _loading = true);
    final pos = await s.getCurrentPosition();
    if (!mounted) return;
    setState(() => _loading = false);
    if (pos == null) {
      _showSnack('Tidak dapat mengakses GPS');
      return;
    }
    setState(() {
      _lat = pos.lat;
      _lng = pos.lng;
      _statusText = 'Titik dari GPS (±${pos.accuracy.toStringAsFixed(0)}m)';
    });
    _mapCtrl.move(LatLng(pos.lat, pos.lng), 16);
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _simpan() {
    if (namaCtrl.text.isEmpty) {
      _showSnack('Nama lokasi wajib diisi');
      return;
    }
    if (_lat == null || _lng == null) {
      _showSnack('Pilih titik lokasi');
      return;
    }
    final radius = int.tryParse(radiusCtrl.text) ?? 100;
    context.read<AppState>().submitEditLokasi(
      namaCtrl.text,
      alamatCtrl.text,
      _lat!,
      _lng!,
      radius: radius,
      tipe: _tipe,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    _initControllers(s);
    if (!_inited) {
      return Text(
        'Lokasi tidak ditemukan',
        style: TextStyle(color: context.muted),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Edit Lokasi Absen',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: context.primary,
            ),
          ),
          const SizedBox(height: 14),
          _field('Nama Lokasi', '', namaCtrl),
          _field('Alamat', '', alamatCtrl),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  'Cari Alamat',
                  variant: 'ghost',
                  icon: const Icon(Icons.search, size: 16),
                  onPressed: _loading ? null : _cariAlamat,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  'Gunakan GPS',
                  variant: 'ghost',
                  icon: const Icon(AppIcons.loc, size: 16),
                  onPressed: _loading ? null : _gunakanGPS,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 250,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapCtrl,
                    options: MapOptions(
                      initialCenter: LatLng(_lat ?? -6.2088, _lng ?? 106.8456),
                      initialZoom: 14,
                      onTap: (tapPos, latLng) {
                        setState(() {
                          _lat = latLng.latitude;
                          _lng = latLng.longitude;
                          _statusText =
                              'Titik: ${latLng.latitude.toStringAsFixed(5)}, ${latLng.longitude.toStringAsFixed(5)}';
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.absen_guru',
                      ),
                      if (_lat != null && _lng != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(_lat!, _lng!),
                              width: 40,
                              height: 40,
                              child: Icon(
                                AppIcons.loc,
                                color: context.accent,
                                size: 36,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  _MapZoomButtons(controller: _mapCtrl),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _loading ? 'Memproses...' : _statusText,
            style: TextStyle(fontSize: 11, color: context.muted),
          ),
          const SizedBox(height: 14),
          _field('Radius (meter)', '100', radiusCtrl),
          const SizedBox(height: 6),
          FieldLabel('Tipe Lokasi'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Sekolah'),
                selected: _tipe == 'sekolah',
                onSelected: (_) => setState(() => _tipe = 'sekolah'),
              ),
              ChoiceChip(
                label: const Text('Dinas Luar'),
                selected: _tipe == 'dinas_luar',
                onSelected: (_) => setState(() => _tipe = 'dinas_luar'),
              ),
              ChoiceChip(
                label: const Text('Custom'),
                selected: _tipe == 'custom',
                onSelected: (_) => setState(() => _tipe = 'custom'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppButton('Simpan Perubahan', variant: 'accent', onPressed: _simpan),
          const SizedBox(height: 10),
          AppButton(
            'Batal',
            variant: 'ghost',
            onPressed: () => s.go(Screen.adminLokasi),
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

// ===== Admin: Semua Pengajuan Lokasi =====
class AdminLokasiRequestScreen extends StatelessWidget {
  const AdminLokasiRequestScreen({super.key});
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
                'Pengajuan Lokasi',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: context.primary,
                ),
              ),
              const SizedBox(height: 14),
              if (s.locationRequests.isEmpty)
                AppCard(
                  child: Text(
                    'Belum ada pengajuan lokasi.',
                    style: TextStyle(fontSize: 12, color: context.muted),
                  ),
                )
              else
                ...s.locationRequests.asMap().entries.map((e) {
                  final r = e.value;
                  final idx = e.key;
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
                                size: 18,
                                color: context.warning,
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
                            'Guru: ${r.guru} · ${r.tipe == 'dinas_luar' ? 'Dinas Luar' : 'Custom'}',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.muted,
                            ),
                          ),
                          if (r.alamat.isNotEmpty)
                            Text(
                              r.alamat,
                              style: TextStyle(
                                fontSize: 11,
                                color: context.muted,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          Text(
                            '${r.lat.toStringAsFixed(5)}, ${r.lng.toStringAsFixed(5)} · Radius ${r.radius}m',
                            style: TextStyle(
                              fontSize: 10,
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
                          if (r.status == 'Menunggu') ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: AppButton(
                                    'Tolak',
                                    variant: 'danger',
                                    onPressed: () => s.rejectLokasiRequest(idx),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: AppButton(
                                    'Setujui',
                                    variant: 'accent',
                                    onPressed: () =>
                                        _showApproveDialogReq(context, s, idx),
                                  ),
                                ),
                              ],
                            ),
                          ],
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

  void _showApproveDialogReq(BuildContext context, AppState s, int idx) {
    final ctrl = TextEditingController(text: '100');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Setujui Pengajuan Lokasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tentukan radius absensi (meter) untuk lokasi ini:'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Radius (meter)',
                hintText: '100',
                suffixText: 'meter',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final radius = int.tryParse(ctrl.text) ?? 100;
              Navigator.pop(ctx);
              s.approveLokasiRequest(idx, radius: radius);
            },
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
  }
}

// ===== Guru: Ajukan Lokasi (Dinas Luar / Custom) =====
class EmpLokasiRequestScreen extends StatefulWidget {
  const EmpLokasiRequestScreen({super.key});
  @override
  State<EmpLokasiRequestScreen> createState() => _EmpLokasiRequestScreenState();
}

class _EmpLokasiRequestScreenState extends State<EmpLokasiRequestScreen> {
  final namaCtrl = TextEditingController();
  final alamatCtrl = TextEditingController();
  final alasanCtrl = TextEditingController();
  String _tipe = 'dinas_luar';
  double? _lat;
  double? _lng;
  String _statusText = 'Belum ada titik dipilih';
  bool _loading = false;
  final MapController _mapCtrl = MapController();

  @override
  void dispose() {
    namaCtrl.dispose();
    alamatCtrl.dispose();
    alasanCtrl.dispose();
    super.dispose();
  }

  Future<void> _cariAlamat() async {
    if (alamatCtrl.text.isEmpty) return;
    final s = context.read<AppState>();
    setState(() => _loading = true);
    final result = await s.geocodeAddress(alamatCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (result == null) {
      _showSnack('Alamat tidak ditemukan');
      return;
    }
    setState(() {
      _lat = result.lat;
      _lng = result.lng;
      _statusText = 'Titik ditemukan dari alamat';
    });
    _mapCtrl.move(LatLng(result.lat, result.lng), 16);
  }

  Future<void> _gunakanGPS() async {
    final s = context.read<AppState>();
    setState(() => _loading = true);
    final pos = await s.getCurrentPosition();
    if (!mounted) return;
    setState(() => _loading = false);
    if (pos == null) {
      _showSnack('Tidak dapat mengakses GPS. Periksa izin lokasi.');
      return;
    }
    final alamat = await s.reverseGeocode(pos.lat, pos.lng);
    if (!mounted) return;
    setState(() {
      _lat = pos.lat;
      _lng = pos.lng;
      if (alamat.isNotEmpty && alamatCtrl.text.isEmpty) {
        alamatCtrl.text = alamat;
      }
      _statusText = 'Titik dari GPS (±${pos.accuracy.toStringAsFixed(0)}m)';
    });
    _mapCtrl.move(LatLng(pos.lat, pos.lng), 16);
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _ajukan() {
    if (namaCtrl.text.isEmpty) {
      _showSnack('Nama lokasi wajib diisi');
      return;
    }
    if (_lat == null || _lng == null) {
      _showSnack('Pilih titik lokasi di map, cari alamat, atau gunakan GPS');
      return;
    }
    context.read<AppState>().submitLokasiRequest(
      namaCtrl.text,
      alamatCtrl.text,
      _lat!,
      _lng!,
      tipe: _tipe,
      alasan: alasanCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ajukan Lokasi Absen',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: context.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pengajuan lokasi dinas luar atau custom butuh persetujuan admin',
            style: TextStyle(fontSize: 12, color: context.muted),
          ),
          const SizedBox(height: 14),
          // Tipe
          FieldLabel('Jenis Pengajuan'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Dinas Luar'),
                selected: _tipe == 'dinas_luar',
                onSelected: (_) => setState(() => _tipe = 'dinas_luar'),
              ),
              ChoiceChip(
                label: const Text('Lokasi Custom'),
                selected: _tipe == 'custom',
                onSelected: (_) => setState(() => _tipe = 'custom'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _field('Nama Lokasi', 'cth: Sekolah B, Dinas di...', namaCtrl),
          _field('Alamat', 'Masukkan alamat lalu klik Cari', alamatCtrl),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  'Cari Alamat',
                  variant: 'ghost',
                  icon: const Icon(Icons.search, size: 16),
                  onPressed: _loading ? null : _cariAlamat,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  'Gunakan GPS',
                  variant: 'ghost',
                  icon: const Icon(AppIcons.loc, size: 16),
                  onPressed: _loading ? null : _gunakanGPS,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 250,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapCtrl,
                    options: MapOptions(
                      initialCenter: LatLng(_lat ?? -6.2088, _lng ?? 106.8456),
                      initialZoom: 14,
                      onTap: (tapPos, latLng) {
                        setState(() {
                          _lat = latLng.latitude;
                          _lng = latLng.longitude;
                          _statusText =
                              'Titik: ${latLng.latitude.toStringAsFixed(5)}, ${latLng.longitude.toStringAsFixed(5)}';
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.absen_guru',
                      ),
                      if (_lat != null && _lng != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(_lat!, _lng!),
                              width: 40,
                              height: 40,
                              child: Icon(
                                AppIcons.loc,
                                color: context.accent,
                                size: 36,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  _MapZoomButtons(controller: _mapCtrl),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _loading ? 'Memproses...' : _statusText,
            style: TextStyle(fontSize: 11, color: context.muted),
          ),
          const SizedBox(height: 14),
          Text(
            'Radius absensi ditentukan oleh admin saat menyetujui pengajuan.',
            style: TextStyle(fontSize: 11, color: context.muted),
          ),
          const SizedBox(height: 14),
          _field('Alasan / Keterangan', '', alasanCtrl),
          const SizedBox(height: 6),
          AppButton('Ajukan Lokasi', variant: 'accent', onPressed: _ajukan),
          const SizedBox(height: 10),
          AppButton(
            'Batal',
            variant: 'ghost',
            onPressed: () => s.go(Screen.empLokasi),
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
            maxLines: label.contains('Alasan') ? 2 : 1,
          ),
        ],
      ),
    );
  }
}

// ===== Guru: Konfirmasi Pengajuan Lokasi =====
class EmpLokasiRequestConfirmScreen extends StatelessWidget {
  const EmpLokasiRequestConfirmScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: context.successSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(AppIcons.check, color: context.success, size: 32),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Pengajuan Terkirim',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: context.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Pengajuan lokasi Anda telah dikirim ke admin. Anda akan dapat absen di lokasi tersebut setelah admin menyetujui.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: context.muted),
          ),
        ),
        const SizedBox(height: 20),
        AppButton(
          'Kembali ke Lokasi',
          variant: 'accent',
          onPressed: () => s.go(Screen.empLokasi),
        ),
      ],
    );
  }
}

// ===== Guru: Pin Lokasi Sendiri =====
class EmpPinLokasiScreen extends StatefulWidget {
  const EmpPinLokasiScreen({super.key});
  @override
  State<EmpPinLokasiScreen> createState() => _EmpPinLokasiScreenState();
}

class _EmpPinLokasiScreenState extends State<EmpPinLokasiScreen> {
  final namaCtrl = TextEditingController();
  final alamatCtrl = TextEditingController();
  double? _lat;
  double? _lng;
  String _statusText = 'Belum ada titik dipilih';
  bool _loading = false;
  final MapController _mapCtrl = MapController();

  @override
  void dispose() {
    namaCtrl.dispose();
    alamatCtrl.dispose();
    super.dispose();
  }

  Future<void> _cariAlamat() async {
    if (alamatCtrl.text.isEmpty) return;
    final s = context.read<AppState>();
    setState(() => _loading = true);
    final result = await s.geocodeAddress(alamatCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (result == null) {
      _showSnack('Alamat tidak ditemukan');
      return;
    }
    setState(() {
      _lat = result.lat;
      _lng = result.lng;
      _statusText = 'Titik ditemukan dari alamat';
    });
    _mapCtrl.move(LatLng(result.lat, result.lng), 16);
  }

  Future<void> _gunakanGPS() async {
    final s = context.read<AppState>();
    setState(() => _loading = true);
    final pos = await s.getCurrentPosition();
    if (!mounted) return;
    setState(() => _loading = false);
    if (pos == null) {
      _showSnack('Tidak dapat mengakses GPS. Periksa izin lokasi.');
      return;
    }
    final alamat = await s.reverseGeocode(pos.lat, pos.lng);
    if (!mounted) return;
    setState(() {
      _lat = pos.lat;
      _lng = pos.lng;
      if (alamat.isNotEmpty && alamatCtrl.text.isEmpty) {
        alamatCtrl.text = alamat;
      }
      _statusText = 'Titik dari GPS (±${pos.accuracy.toStringAsFixed(0)}m)';
    });
    _mapCtrl.move(LatLng(pos.lat, pos.lng), 16);
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _simpan() {
    if (namaCtrl.text.isEmpty) {
      _showSnack('Nama lokasi wajib diisi');
      return;
    }
    if (_lat == null || _lng == null) {
      _showSnack('Pilih titik lokasi di map, cari alamat, atau gunakan GPS');
      return;
    }
    context.read<AppState>().submitLokasiSendiri(
      namaCtrl.text,
      alamatCtrl.text,
      _lat!,
      _lng!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tandai Lokasi Absen',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: context.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tandai titik lokasi absen Anda. Lokasi akan dikirim ke admin untuk ditentukan radiusnya.',
            style: TextStyle(fontSize: 12, color: context.muted),
          ),
          const SizedBox(height: 14),
          _field('Nama Lokasi', 'cth: Kelas, Ruang Guru, dll', namaCtrl),
          _field('Alamat', 'Masukkan alamat lalu klik Cari', alamatCtrl),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  'Cari Alamat',
                  variant: 'ghost',
                  icon: const Icon(Icons.search, size: 16),
                  onPressed: _loading ? null : _cariAlamat,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  'Gunakan GPS',
                  variant: 'ghost',
                  icon: const Icon(AppIcons.loc, size: 16),
                  onPressed: _loading ? null : _gunakanGPS,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 250,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapCtrl,
                    options: MapOptions(
                      initialCenter: LatLng(_lat ?? -6.2088, _lng ?? 106.8456),
                      initialZoom: 14,
                      onTap: (tapPos, latLng) {
                        setState(() {
                          _lat = latLng.latitude;
                          _lng = latLng.longitude;
                          _statusText =
                              'Titik: ${latLng.latitude.toStringAsFixed(5)}, ${latLng.longitude.toStringAsFixed(5)}';
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.absen_guru',
                      ),
                      if (_lat != null && _lng != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(_lat!, _lng!),
                              width: 40,
                              height: 40,
                              child: Icon(
                                AppIcons.loc,
                                color: context.accent,
                                size: 36,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  _MapZoomButtons(controller: _mapCtrl),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _loading ? 'Memproses...' : _statusText,
            style: TextStyle(fontSize: 11, color: context.muted),
          ),
          const SizedBox(height: 14),
          Text(
            'Radius absensi ditentukan oleh admin saat menyetujui pengajuan.',
            style: TextStyle(fontSize: 11, color: context.muted),
          ),
          const SizedBox(height: 14),
          AppButton('Simpan Lokasi', variant: 'accent', onPressed: _simpan),
          const SizedBox(height: 10),
          AppButton(
            'Batal',
            variant: 'ghost',
            onPressed: () => s.go(Screen.empLokasi),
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
