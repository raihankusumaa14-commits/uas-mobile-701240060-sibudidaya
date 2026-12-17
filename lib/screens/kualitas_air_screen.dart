
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/kualitas_air_model.dart';
import '../services/database_helper.dart';
import '../providers/app_provider.dart';

class KualitasAirScreen extends StatefulWidget {
  const KualitasAirScreen({super.key});

  @override
  State<KualitasAirScreen> createState() =>
      _KualitasAirScreenState();
}

class _KualitasAirScreenState extends State<KualitasAirScreen> {
  List<KualitasAirModel> kualitasList = [];

  bool isLoading = true;
  bool _sedangMemuatData = false;
  bool _perluMuatUlang = false;

  String? errorMessage;

  final TextEditingController pencarianController =
      TextEditingController();

  String kataKunci = '';
  int? filterKolamId;
  String urutan = 'Terbaru';

  List<int> _idKolamTerakhir = [];
  AppProvider? _providerTerpasang;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;

      final provider = context.read<AppProvider>();

      await provider.loadKolam();

      if (!mounted) return;

      _idKolamTerakhir = provider.kolamList
          .map((kolam) => kolam.id!)
          .toList()
        ..sort();

      _providerTerpasang = provider;
      provider.addListener(_periksaPerubahanKolam);

      await loadData();
    });
  }

  void _periksaPerubahanKolam() {
    if (!mounted) return;

    final provider = _providerTerpasang;
    if (provider == null) return;

    final idSekarang = provider.kolamList
        .map((kolam) => kolam.id!)
        .toList()
      ..sort();

    final berubah =
        _idKolamTerakhir.length != idSekarang.length ||
        !_idKolamTerakhir.asMap().entries.every(
          (entry) => entry.value == idSekarang[entry.key],
        );

    if (!berubah) return;

    _idKolamTerakhir = idSekarang;

    if (filterKolamId != null &&
        !idSekarang.contains(filterKolamId)) {
      setState(() => filterKolamId = null);
    }

    loadData();
  }

  @override
  void dispose() {
    _providerTerpasang?.removeListener(_periksaPerubahanKolam);
    pencarianController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    if (!mounted) return;

    if (_sedangMemuatData) {
      _perluMuatUlang = true;
      return;
    }

    _sedangMemuatData = true;

    try {
      do {
        _perluMuatUlang = false;

        if (!mounted) break;

        setState(() {
          isLoading = true;
          errorMessage = null;
        });

        try {
          final hasil =
              await DatabaseHelper.instance.getAllKualitasAir();

          if (!mounted) break;

          setState(() {
            kualitasList = hasil;
            isLoading = false;
          });
        } catch (e) {
          if (!mounted) break;

          setState(() {
            errorMessage = 'Gagal memuat kualitas air: $e';
            isLoading = false;
          });
        }
      } while (mounted && _perluMuatUlang);
    } finally {
      _sedangMemuatData = false;
    }
  }

  String namaKolam(int id, AppProvider provider) {
    final hasil = provider.kolamList.where((k) => k.id == id);

    return hasil.isEmpty
        ? 'Kolam tidak ditemukan'
        : hasil.first.nama;
  }

  List<KualitasAirModel> getDataTerfilter(
    AppProvider provider,
  ) {
    final hasil = kualitasList.where((data) {
      final nama =
          namaKolam(data.kolamId, provider).toLowerCase();

      final keterangan = data.keterangan.toLowerCase();
      final kata = kataKunci.toLowerCase();

      final cocokPencarian =
          nama.contains(kata) || keterangan.contains(kata);

      final cocokKolam =
          filterKolamId == null || data.kolamId == filterKolamId;

      return cocokPencarian && cocokKolam;
    }).toList();

    if (urutan == 'Terlama') {
      hasil.sort((a, b) => a.tanggal.compareTo(b.tanggal));
    } else if (urutan == 'Suhu tertinggi') {
      hasil.sort((a, b) => b.suhu.compareTo(a.suhu));
    } else if (urutan == 'Suhu terendah') {
      hasil.sort((a, b) => a.suhu.compareTo(b.suhu));
    } else {
      hasil.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    }

    return hasil;
  }

  String? validasiSuhu(String? value) {
    final angka = double.tryParse(
      (value ?? '').trim().replaceAll(',', '.'),
    );

    if (angka == null || !angka.isFinite || angka < 0) {
      return 'Masukkan suhu valid (minimal 0°C)';
    }

    return null;
  }

  String? validasiPh(String? value) {
    final angka = double.tryParse(
      (value ?? '').trim().replaceAll(',', '.'),
    );

    if (angka == null ||
        !angka.isFinite ||
        angka < 0 ||
        angka > 14) {
      return 'Masukkan pH antara 0–14';
    }

    return null;
  }

  Future<void> showForm({KualitasAirModel? data}) async {
    final provider = context.read<AppProvider>();
    final kolamList = provider.kolamList;

    if (kolamList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan kolam terlebih dahulu.'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();

    final suhuController = TextEditingController(
      text: data?.suhu.toString() ?? '',
    );

    final phController = TextEditingController(
      text: data?.ph.toString() ?? '',
    );

    final keteranganController = TextEditingController(
      text: data?.keterangan ?? '',
    );

    final kolamTersedia = kolamList.any(
      (kolam) => kolam.id == data?.kolamId,
    );

    int? selectedKolamId = kolamTersedia
        ? data!.kolamId
        : kolamList.first.id;

    DateTime tanggal = data?.tanggal ?? DateTime.now();

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          bool isSaving = false;

          return StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: Text(
                data == null
                    ? 'Tambah Data Kualitas Air'
                    : 'Edit Kualitas Air',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: selectedKolamId,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Kolam',
                        ),
                        items: kolamList.map((kolam) {
                          return DropdownMenuItem<int>(
                            value: kolam.id,
                            child: Text(kolam.nama),
                          );
                        }).toList(),
                        onChanged: isSaving
                            ? null
                            : (value) {
                                setDialogState(() {
                                  selectedKolamId = value;
                                });
                              },
                        validator: (value) =>
                            value == null ? 'Pilih kolam' : null,
                      ),
                      TextFormField(
                        controller: suhuController,
                        enabled: !isSaving,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Suhu Air (°C)',
                        ),
                        validator: validasiSuhu,
                      ),
                      TextFormField(
                        controller: phController,
                        enabled: !isSaving,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'pH Air',
                        ),
                        validator: validasiPh,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Tanggal pemeriksaan'),
                        subtitle: Text(
                          '${tanggal.day}/${tanggal.month}/${tanggal.year}',
                        ),
                        trailing: const Icon(Icons.calendar_month),
                        onTap: isSaving
                            ? null
                            : () async {
                                final sekarang = DateTime.now();

                                final tanggalAwal =
                                    tanggal.isAfter(sekarang)
                                        ? sekarang
                                        : tanggal;

                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: tanggalAwal,
                                  firstDate: DateTime(2000),
                                  lastDate: sekarang,
                                );

                                if (picked != null) {
                                  setDialogState(
                                    () => tanggal = picked,
                                  );
                                }
                              },
                      ),
                      TextFormField(
                        controller: keteranganController,
                        enabled: !isSaving,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan (opsional)',
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate() ||
                              selectedKolamId == null) {
                            return;
                          }

                          setDialogState(() => isSaving = true);

                          final kualitas = KualitasAirModel(
                            id: data?.id,
                            kolamId: selectedKolamId!,
                            suhu: double.parse(
                              suhuController.text
                                  .trim()
                                  .replaceAll(',', '.'),
                            ),
                            ph: double.parse(
                              phController.text
                                  .trim()
                                  .replaceAll(',', '.'),
                            ),
                            tanggal: tanggal,
                            keterangan:
                                keteranganController.text.trim(),
                          );

                          try {
                            if (data == null) {
                              await DatabaseHelper.instance
                                  .insertKualitasAir(kualitas);
                            } else {
                              await DatabaseHelper.instance
                                  .updateKualitasAir(kualitas);
                            }

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext);

                            if (mounted) {
                              await loadData();
                            }
                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Gagal menyimpan data: $e',
                                ),
                              ),
                            );
                          } finally {
                            if (dialogContext.mounted) {
                              setDialogState(
                                () => isSaving = false,
                              );
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            ),
          );
        },
      );
    } finally {
      suhuController.dispose();
      phController.dispose();
      keteranganController.dispose();
    }
  }

  Future<void> deleteData(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Data Kualitas Air?'),
        content: const Text(
          'Data yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await DatabaseHelper.instance.deleteKualitasAir(id);

      if (!mounted) return;

      await loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus data: $e'),
        ),
      );
    }
  }

  Widget ringkasanTerakhir(List<KualitasAirModel> data) {
    if (data.isEmpty) return const SizedBox.shrink();

    final terbaru = [...data]
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    final terakhir = terbaru.first;

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 5),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pemeriksaan Terakhir Sesuai Filter',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Suhu air'),
                      Text(
                        '${terakhir.suhu.toStringAsFixed(1)} °C',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('pH air'),
                      Text(
                        terakhir.ph.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Kolam: ${terakhir.kolamId}',
            ),
            Text(
              'Tanggal: ${terakhir.tanggal.day}/'
              '${terakhir.tanggal.month}/'
              '${terakhir.tanggal.year}',
            ),
            const Text(
              'Ringkasan mengikuti filter kolam dan pencarian aktif. '
              'Nilai ini merupakan hasil pencatatan, bukan penilaian '
              'otomatis keamanan air.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buatGrafik({
    required String judul,
    required String satuan,
    required List<KualitasAirModel> data,
    required double Function(KualitasAirModel) ambilNilai,
    required double? batasMinimum,
    required double? batasMaksimum,
  }) {
    if (data.isEmpty) return const SizedBox.shrink();

    final nilai = data.map(ambilNilai).toList();

    final minimum = nilai.reduce((a, b) => a < b ? a : b);
    final maksimum = nilai.reduce((a, b) => a > b ? a : b);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judul,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Terendah: ${minimum.toStringAsFixed(1)} $satuan',
            ),
            Text(
              'Tertinggi: ${maksimum.toStringAsFixed(1)} $satuan',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 155,
              child: CustomPaint(
                painter: GrafikKualitasPainter(
                  nilai: nilai,
                  tanggal: data.map((e) => e.tanggal).toList(),
                  batasMinimum: batasMinimum,
                  batasMaksimum: batasMaksimum,
                ),
              ),
            ),
            const Text(
              'Urutan titik mengikuti tanggal pemeriksaan.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final dataTerfilter = getDataTerfilter(provider);

    final dataGrafik = [...dataTerfilter]
      ..sort((a, b) => a.tanggal.compareTo(b.tanggal));

    final dataGrafikTerakhir = dataGrafik.length > 10
        ? dataGrafik.sublist(dataGrafik.length - 10)
        : dataGrafik;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Kualitas Air'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: isLoading || provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(errorMessage!),
                      ElevatedButton(
                        onPressed: loadData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : provider.errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(provider.errorMessage!),
                          ElevatedButton(
                            onPressed: () async {
                              await context
                                  .read<AppProvider>()
                                  .refreshKolam();
                            },
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: TextField(
                            controller: pencarianController,
                            onChanged: (value) {
                              setState(() {
                                kataKunci = value.trim();
                              });
                            },
                            decoration: InputDecoration(
                              hintText:
                                  'Cari nama kolam atau keterangan...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: kataKunci.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        pencarianController.clear();
                                        setState(
                                          () => kataKunci = '',
                                        );
                                      },
                                    ),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<int?>(
                                  initialValue: filterKolamId,
                                  decoration: const InputDecoration(
                                    labelText: 'Filter kolam',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: [
                                    const DropdownMenuItem<int?>(
                                      value: null,
                                      child: Text('Semua kolam'),
                                    ),
                                    ...provider.kolamList.map((kolam) {
                                      return DropdownMenuItem<int?>(
                                        value: kolam.id,
                                        child: Text(kolam.nama),
                                      );
                                    }),
                                  ],
                                  onChanged: (value) {
                                    setState(
                                      () => filterKolamId = value,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: urutan,
                                  decoration: const InputDecoration(
                                    labelText: 'Urutkan',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'Terbaru',
                                      child: Text('Terbaru'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Terlama',
                                      child: Text('Terlama'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Suhu tertinggi',
                                      child: Text('Suhu tertinggi'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Suhu terendah',
                                      child: Text('Suhu terendah'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => urutan = value);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: kualitasList.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Belum ada data kualitas air.',
                                  ),
                                )
                              : dataTerfilter.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'Data kualitas air tidak ditemukan.',
                                      ),
                                    )
                                  : ListView(
                                      children: [
                                        ringkasanTerakhir(dataTerfilter),
                                        buatGrafik(
                                          judul: 'Grafik Perubahan Suhu',
                                          satuan: '°C',
                                          data: dataGrafikTerakhir,
                                          ambilNilai: (e) => e.suhu,
                                          batasMinimum: null,
                                          batasMaksimum: null,
                                        ),
                                        buatGrafik(
                                          judul: 'Grafik Perubahan pH',
                                          satuan: 'pH',
                                          data: dataGrafikTerakhir,
                                          ambilNilai: (e) => e.ph,
                                          batasMinimum: 0,
                                          batasMaksimum: 14,
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.fromLTRB(
                                            16, 12, 16, 4,
                                          ),
                                          child: Text(
                                            'Riwayat Pemeriksaan '
                                            '(${dataTerfilter.length})',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        ...dataTerfilter.map((data) {
                                          return Card(
                                            margin:
                                                const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 5,
                                            ),
                                            child: ListTile(
                                              title: Text(
                                                namaKolam(
                                                  data.kolamId,
                                                  provider,
                                                ),
                                              ),
                                              subtitle: Text(
                                                'Suhu: ${data.suhu} °C\n'
                                                'pH: ${data.ph}\n'
                                                'Tanggal: ${data.tanggal.day}/'
                                                '${data.tanggal.month}/'
                                                '${data.tanggal.year}\n'
                                                '${data.keterangan}',
                                              ),
                                              isThreeLine: true,
                                              trailing:
                                                  PopupMenuButton<String>(
                                                onSelected: (value) {
                                                  if (value == 'edit') {
                                                    showForm(data: data);
                                                  } else if (value ==
                                                      'hapus') {
                                                    deleteData(data.id!);
                                                  }
                                                },
                                                itemBuilder: (context) => [
                                                  const PopupMenuItem(
                                                    value: 'edit',
                                                    child: Text('Edit'),
                                                  ),
                                                  const PopupMenuItem(
                                                    value: 'hapus',
                                                    child: Text('Hapus'),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                        ),
                      ],
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: isLoading ||
                provider.isLoading ||
                provider.kolamList.isEmpty
            ? null
            : () => showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class GrafikKualitasPainter extends CustomPainter {
  final List<double> nilai;
  final List<DateTime> tanggal;
  final double? batasMinimum;
  final double? batasMaksimum;

  GrafikKualitasPainter({
    required this.nilai,
    required this.tanggal,
    this.batasMinimum,
    this.batasMaksimum,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (nilai.isEmpty || tanggal.isEmpty) return;

    const kiri = 12.0;
    const kanan = 12.0;
    const atas = 12.0;
    const bawah = 25.0;

    final lebar = size.width - kiri - kanan;
    final tinggi = size.height - atas - bawah;

    if (lebar <= 0 || tinggi <= 0) return;

    final minimumData = nilai.reduce((a, b) => a < b ? a : b);
    final maksimumData = nilai.reduce((a, b) => a > b ? a : b);

    final minimum = batasMinimum ??
        (minimumData == maksimumData
            ? minimumData - 1
            : minimumData);

    final maksimum = batasMaksimum ??
        (minimumData == maksimumData
            ? maksimumData + 1
            : maksimumData);

    final rentang = maksimum - minimum;

    final tanggalAwal = tanggal
        .map((e) => e.millisecondsSinceEpoch)
        .reduce((a, b) => a < b ? a : b);

    final tanggalAkhir = tanggal
        .map((e) => e.millisecondsSinceEpoch)
        .reduce((a, b) => a > b ? a : b);

    final rentangWaktu = tanggalAkhir - tanggalAwal;

    final grid = Paint()
      ..color = Colors.grey.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    final garis = Paint()
      ..color = Colors.teal
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final titik = Paint()
      ..color = Colors.teal
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 4; i++) {
      final y = atas + (tinggi / 3) * i;

      canvas.drawLine(
        Offset(kiri, y),
        Offset(size.width - kanan, y),
        grid,
      );
    }

    final posisi = <Offset>[];

    for (int i = 0; i < nilai.length; i++) {
      final waktu = tanggal[i].millisecondsSinceEpoch;

      final x = rentangWaktu == 0
          ? kiri + lebar / 2
          : kiri +
              ((waktu - tanggalAwal) / rentangWaktu) * lebar;

      final normalisasi = ((nilai[i] - minimum) / rentang)
          .clamp(0.0, 1.0)
          .toDouble();

      final y = atas + tinggi - normalisasi * tinggi;

      posisi.add(Offset(x, y));
    }

    final path = Path();

    for (int i = 0; i < posisi.length; i++) {
      if (i == 0) {
        path.moveTo(posisi[i].dx, posisi[i].dy);
      } else {
        path.lineTo(posisi[i].dx, posisi[i].dy);
      }
    }

    canvas.drawPath(path, garis);

    for (int i = 0; i < posisi.length; i++) {
      canvas.drawCircle(posisi[i], 4, titik);

      if (nilai.length <= 10) {
        final teks = TextPainter(
          text: TextSpan(
            text: '${tanggal[i].day}/${tanggal[i].month}',
            style: const TextStyle(
              fontSize: 9,
              color: Colors.grey,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final posisiTeks = Offset(
          (posisi[i].dx - teks.width / 2)
              .clamp(0.0, size.width - teks.width),
          size.height - teks.height,
        );

        teks.paint(canvas, posisiTeks);
      }
    }
  }

  @override
  bool shouldRepaint(
    covariant GrafikKualitasPainter oldDelegate,
  ) {
    if (oldDelegate.nilai.length != nilai.length ||
        oldDelegate.tanggal.length != tanggal.length ||
        oldDelegate.batasMinimum != batasMinimum ||
        oldDelegate.batasMaksimum != batasMaksimum) {
      return true;
    }

    for (int i = 0; i < nilai.length; i++) {
      if (oldDelegate.nilai[i] != nilai[i] ||
          oldDelegate.tanggal[i] != tanggal[i]) {
        return true;
      }
    }

    return false;
  }
}
