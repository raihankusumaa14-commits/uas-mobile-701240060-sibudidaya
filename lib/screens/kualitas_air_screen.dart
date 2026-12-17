
import 'package:flutter/material.dart';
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
  String? errorMessage;

  final TextEditingController pencarianController =
      TextEditingController();

  String kataKunci = '';
  int? filterKolamId;
  String urutan = 'Terbaru';

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;

      await context.read<AppProvider>().loadKolam();

      if (!mounted) return;
      await loadData();
    });
  }

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final kualitas =
          await DatabaseHelper.instance.getAllKualitasAir();

      if (!mounted) return;

      setState(() {
        kualitasList = kualitas;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Gagal memuat kualitas air: $e';
        isLoading = false;
      });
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
      final nama = namaKolam(data.kolamId, provider).toLowerCase();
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

  Future<void> showForm({KualitasAirModel? data}) async {
    final kolamList = context.read<AppProvider>().kolamList;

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

    int? selectedKolamId = data?.kolamId ?? kolamList.first.id;
    DateTime tanggal = data?.tanggal ?? DateTime.now();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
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
                        value: selectedKolamId,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Kolam',
                        ),
                        items: kolamList.map((kolam) {
                          return DropdownMenuItem<int>(
                            value: kolam.id,
                            child: Text(kolam.nama),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedKolamId = value;
                          });
                        },
                        validator: (value) =>
                            value == null ? 'Pilih kolam' : null,
                      ),
                      TextFormField(
                        controller: suhuController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Suhu Air (°C)',
                        ),
                        validator: (value) {
                          final suhu = double.tryParse(
                            (value ?? '').trim().replaceAll(',', '.'),
                          );

                          if (suhu == null ||
                              !suhu.isFinite ||
                              suhu < 0) {
                            return 'Masukkan suhu valid (minimal 0°C)';
                          }

                          return null;
                        },
                      ),
                      TextFormField(
                        controller: phController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'pH Air',
                        ),
                        validator: (value) {
                          final ph = double.tryParse(
                            (value ?? '').trim().replaceAll(',', '.'),
                          );

                          if (ph == null ||
                              !ph.isFinite ||
                              ph < 0 ||
                              ph > 14) {
                            return 'Masukkan pH antara 0–14';
                          }

                          return null;
                        },
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Tanggal pemeriksaan'),
                        subtitle: Text(
                          '${tanggal.day}/${tanggal.month}/${tanggal.year}',
                        ),
                        trailing: const Icon(Icons.calendar_month),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: tanggal,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );

                          if (picked != null) {
                            setDialogState(() => tanggal = picked);
                          }
                        },
                      ),
                      TextFormField(
                        controller: keteranganController,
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
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate() ||
                        selectedKolamId == null) {
                      return;
                    }

                    final kualitas = KualitasAirModel(
                      id: data?.id,
                      kolamId: selectedKolamId!,
                      suhu: double.parse(
                        suhuController.text.trim().replaceAll(',', '.'),
                      ),
                      ph: double.parse(
                        phController.text.trim().replaceAll(',', '.'),
                      ),
                      tanggal: tanggal,
                      keterangan: keteranganController.text.trim(),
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
                      await loadData();
                    } catch (e) {
                      if (!dialogContext.mounted) return;

                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(
                          content: Text('Gagal menyimpan data: $e'),
                        ),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    suhuController.dispose();
    phController.dispose();
    keteranganController.dispose();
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
      await loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus data: $e')),
      );
    }
  }

  Widget buatGrafik({
    required String judul,
    required String satuan,
    required List<double> nilai,
  }) {
    if (nilai.isEmpty) return const SizedBox.shrink();

    final minimum = nilai.reduce((a, b) => a < b ? a : b);
    final maksimum = nilai.reduce((a, b) => a > b ? a : b);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judul,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Terendah: ${minimum.toStringAsFixed(1)} $satuan'
              '  |  Tertinggi: ${maksimum.toStringAsFixed(1)} $satuan',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 130,
              child: CustomPaint(
                painter: GrafikKualitasPainter(nilai),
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
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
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
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: pencarianController,
                        onChanged: (value) {
                          setState(() => kataKunci = value.trim());
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari nama kolam atau keterangan...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: kataKunci.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    pencarianController.clear();
                                    setState(() => kataKunci = '');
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
                              value: filterKolamId,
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
                                setState(() => filterKolamId = value);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: urutan,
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
                      child: dataTerfilter.isEmpty
                          ? const Center(
                              child: Text(
                                'Tidak ada data kualitas air.',
                              ),
                            )
                          : ListView(
                              children: [
                                buatGrafik(
                                  judul: 'Grafik Perubahan Suhu',
                                  satuan: '°C',
                                  nilai: dataGrafikTerakhir
                                      .map((e) => e.suhu)
                                      .toList(),
                                ),
                                buatGrafik(
                                  judul: 'Grafik Perubahan pH',
                                  satuan: 'pH',
                                  nilai: dataGrafikTerakhir
                                      .map((e) => e.ph)
                                      .toList(),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    16,
                                    4,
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
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    child: ListTile(
                                      title: Text(
                                        namaKolam(data.kolamId, provider),
                                      ),
                                      subtitle: Text(
                                        'Suhu: ${data.suhu} °C\n'
                                        'pH: ${data.ph}\n'
                                        'Tanggal: '
                                        '${data.tanggal.day}/'
                                        '${data.tanggal.month}/'
                                        '${data.tanggal.year}\n'
                                        '${data.keterangan}',
                                      ),
                                      isThreeLine: true,
                                      trailing: PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            showForm(data: data);
                                          } else if (value == 'hapus') {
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
        onPressed: () => showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class GrafikKualitasPainter extends CustomPainter {
  final List<double> nilai;

  GrafikKualitasPainter(this.nilai);

  @override
  void paint(Canvas canvas, Size size) {
    if (nilai.isEmpty) return;

    const padding = 12.0;
    final lebar = size.width - padding * 2;
    final tinggi = size.height - padding * 2;

    final garisGrid = Paint()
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
      final y = padding + (tinggi / 3) * i;

      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        garisGrid,
      );
    }

    final minimum = nilai.reduce((a, b) => a < b ? a : b);
    final maksimum = nilai.reduce((a, b) => a > b ? a : b);
    final rentang = maksimum - minimum;

    final path = Path();

    for (int i = 0; i < nilai.length; i++) {
      final x = nilai.length == 1
          ? size.width / 2
          : padding + (lebar / (nilai.length - 1)) * i;

      final normalisasi = rentang == 0
          ? 0.5
          : (nilai[i] - minimum) / rentang;

      final y = padding + tinggi - (normalisasi * tinggi);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      canvas.drawCircle(Offset(x, y), 4, titik);
    }

    canvas.drawPath(path, garis);
  }

  @override
  bool shouldRepaint(covariant GrafikKualitasPainter oldDelegate) {
    return oldDelegate.nilai != nilai;
  }
}
