
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/ikan_model.dart';
import '../models/pertumbuhan_model.dart';
import '../services/database_helper.dart';
import '../providers/app_provider.dart';

class PertumbuhanScreen extends StatefulWidget {
  const PertumbuhanScreen({super.key});

  @override
  State<PertumbuhanScreen> createState() =>
      _PertumbuhanScreenState();
}

class _PertumbuhanScreenState extends State<PertumbuhanScreen> {
  List<PertumbuhanModel> daftarPertumbuhan = [];

  bool loading = true;
  bool _sedangMemuatData = false;
  bool _perluMuatUlang = false;

  String? errorMessage;

  final TextEditingController pencarianController =
      TextEditingController();

  String kataKunci = '';
  int? filterIkanId;

  List<int> _idIkanTerakhir = [];
  AppProvider? _providerTerpasang;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;

      final provider = context.read<AppProvider>();

      await provider.loadIkan();

      if (!mounted) return;

      _idIkanTerakhir = provider.ikanList
          .map((ikan) => ikan.id!)
          .toList()
        ..sort();

      _providerTerpasang = provider;
      provider.addListener(_periksaPerubahanIkan);

      await muatData();
    });
  }

  void _periksaPerubahanIkan() {
    if (!mounted) return;

    final provider = _providerTerpasang;
    if (provider == null) return;

    final idSekarang = provider.ikanList
        .map((ikan) => ikan.id!)
        .toList()
      ..sort();

    final berubah =
        _idIkanTerakhir.length != idSekarang.length ||
        !_idIkanTerakhir.asMap().entries.every(
          (entry) => entry.value == idSekarang[entry.key],
        );

    if (!berubah) return;

    _idIkanTerakhir = idSekarang;

    if (filterIkanId != null &&
        !idSekarang.contains(filterIkanId)) {
      setState(() => filterIkanId = null);
    }

    muatData();
  }

  @override
  void dispose() {
    _providerTerpasang?.removeListener(_periksaPerubahanIkan);
    pencarianController.dispose();
    super.dispose();
  }

  Future<void> muatData() async {
    if (!mounted) return;

    if (_sedangMemuatData) {
      _perluMuatUlang = true;
      return;
    }

    _sedangMemuatData = true;

    do {
      _perluMuatUlang = false;

      if (!mounted) break;

      setState(() {
        loading = true;
        errorMessage = null;
      });

      try {
        final hasil =
            await DatabaseHelper.instance.getAllPertumbuhan();

        if (!mounted) break;

        setState(() {
          daftarPertumbuhan = hasil;
          loading = false;
        });
      } catch (e) {
        if (!mounted) break;

        setState(() {
          errorMessage = 'Gagal memuat data pertumbuhan: $e';
          loading = false;
        });
      }
    } while (mounted && _perluMuatUlang);

    _sedangMemuatData = false;
  }

  String namaIkan(int id, List<IkanModel> daftarIkan) {
    final hasil = daftarIkan.where((ikan) => ikan.id == id);

    return hasil.isEmpty
        ? 'Ikan tidak ditemukan'
        : hasil.first.namaIkan;
  }

  List<PertumbuhanModel> get dataTerfilter {
    final provider = context.read<AppProvider>();

    final hasil = daftarPertumbuhan.where((data) {
      final nama = namaIkan(
        data.ikanId,
        provider.ikanList,
      ).toLowerCase();

      final keterangan = data.keterangan.toLowerCase();
      final kata = kataKunci.toLowerCase();

      final cocokPencarian =
          nama.contains(kata) || keterangan.contains(kata);

      final cocokIkan =
          filterIkanId == null || data.ikanId == filterIkanId;

      return cocokPencarian && cocokIkan;
    }).toList();

    hasil.sort((a, b) => a.tanggal.compareTo(b.tanggal));

    return hasil;
  }

  String? angkaValid(String? value) {
    final angka = double.tryParse(
      (value ?? '').trim().replaceAll(',', '.'),
    );

    if (angka == null || !angka.isFinite || angka <= 0) {
      return 'Masukkan angka lebih dari 0';
    }

    return null;
  }

  Future<void> bukaForm({PertumbuhanModel? data}) async {
    final provider = context.read<AppProvider>();
    final daftarIkan = provider.ikanList;

    if (daftarIkan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan data ikan terlebih dahulu'),
        ),
      );
      return;
    }

    final berat = TextEditingController(
      text: data?.berat.toString() ?? '',
    );

    final panjang = TextEditingController(
      text: data?.panjang.toString() ?? '',
    );

    final keterangan = TextEditingController(
      text: data?.keterangan ?? '',
    );

    int ikanId = daftarIkan.any((ikan) => ikan.id == data?.ikanId)
        ? data!.ikanId
        : daftarIkan.first.id!;

    DateTime tanggal = data?.tanggal ?? DateTime.now();

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              data == null
                  ? 'Catat Pertumbuhan'
                  : 'Edit Pertumbuhan',
            ),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: ikanId,
                      decoration: const InputDecoration(
                        labelText: 'Pilih jenis ikan',
                      ),
                      items: daftarIkan.map((ikan) {
                        return DropdownMenuItem<int>(
                          value: ikan.id!,
                          child: Text(ikan.namaIkan),
                        );
                      }).toList(),
                      onChanged: isSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setDialogState(
                                  () => ikanId = value,
                                );
                              }
                            },
                    ),
                    TextFormField(
                      controller: berat,
                      enabled: !isSaving,
                      decoration: const InputDecoration(
                        labelText: 'Berat rata-rata (gram)',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: false,
                      ),
                      validator: angkaValid,
                    ),
                    TextFormField(
                      controller: panjang,
                      enabled: !isSaving,
                      decoration: const InputDecoration(
                        labelText: 'Panjang rata-rata (cm)',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: false,
                      ),
                      validator: angkaValid,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tanggal pengukuran'),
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
                      controller: keterangan,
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
                        if (!formKey.currentState!.validate()) {
                          return;
                        }

                        setDialogState(() => isSaving = true);

                        final hasil = PertumbuhanModel(
                          id: data?.id,
                          ikanId: ikanId,
                          berat: double.parse(
                            berat.text.trim().replaceAll(',', '.'),
                          ),
                          panjang: double.parse(
                            panjang.text.trim().replaceAll(',', '.'),
                          ),
                          tanggal: tanggal,
                          keterangan: keterangan.text.trim(),
                        );

                        try {
                          if (data == null) {
                            await DatabaseHelper.instance
                                .insertPertumbuhan(hasil);
                          } else {
                            await DatabaseHelper.instance
                                .updatePertumbuhan(hasil);
                          }

                          if (!dialogContext.mounted) return;

                          Navigator.pop(dialogContext);

                          if (mounted) {
                            await muatData();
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

    berat.dispose();
    panjang.dispose();
    keterangan.dispose();
  }

  Future<void> hapusPertumbuhan(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: const Text(
          'Yakin ingin menghapus catatan pertumbuhan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await DatabaseHelper.instance.deletePertumbuhan(id);

      if (!mounted) return;

      await muatData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus data: $e'),
        ),
      );
    }
  }

  Widget grafikPertumbuhan(
    List<PertumbuhanModel> data,
    String judul,
    bool tampilkanBerat,
  ) {
    if (data.isEmpty) return const SizedBox.shrink();

    final grafikData = [...data]
      ..sort((a, b) => a.tanggal.compareTo(b.tanggal));

    final nilai = grafikData
        .map((e) => tampilkanBerat ? e.berat : e.panjang)
        .toList();

    final minimum = nilai.reduce((a, b) => a < b ? a : b);
    final maksimum = nilai.reduce((a, b) => a > b ? a : b);

    final satuan = tampilkanBerat ? 'gram' : 'cm';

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
                fontWeight: FontWeight.bold,
                fontSize: 16,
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
              height: 150,
              width: double.infinity,
              child: CustomPaint(
                painter: GrafikPertumbuhanPainter(
                  nilai: nilai,
                  tanggal: grafikData
                      .map((e) => e.tanggal)
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (grafikData.length >= 2)
              Text(
                'Awal: ${grafikData.first.tanggal.day}/'
                '${grafikData.first.tanggal.month}/'
                '${grafikData.first.tanggal.year}  '
                'Akhir: ${grafikData.last.tanggal.day}/'
                '${grafikData.last.tanggal.month}/'
                '${grafikData.last.tanggal.year}',
                style: const TextStyle(fontSize: 11),
              )
            else
              const Text(
                'Diperlukan minimal dua pengukuran untuk melihat tren.',
                style: TextStyle(fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final daftarIkan = provider.ikanList;
    final hasilFilter = dataTerfilter;

    final ikanTerpilih = filterIkanId == null
        ? <PertumbuhanModel>[]
        : hasilFilter
            .where((data) => data.ikanId == filterIkanId)
            .toList();

    final bisaTampilkanGrafik = filterIkanId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Pertumbuhan'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: loading || provider.isLoadingIkan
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
                        onPressed: muatData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : provider.ikanErrorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(provider.ikanErrorMessage!),
                          ElevatedButton(
                            onPressed: () async {
                              await context
                                  .read<AppProvider>()
                                  .refreshIkan();
                            },
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            12, 12, 12, 4,
                          ),
                          child: TextField(
                            controller: pencarianController,
                            decoration: InputDecoration(
                              hintText:
                                  'Cari nama ikan atau keterangan...',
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
                            onChanged: (value) {
                              setState(
                                () => kataKunci = value.trim(),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          child: DropdownButtonFormField<int?>(
                            initialValue: filterIkanId,
                            decoration: const InputDecoration(
                              labelText: 'Filter jenis ikan',
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              const DropdownMenuItem<int?>(
                                value: null,
                                child: Text('Semua ikan'),
                              ),
                              ...daftarIkan.map((ikan) {
                                return DropdownMenuItem<int?>(
                                  value: ikan.id!,
                                  child: Text(ikan.namaIkan),
                                );
                              }),
                            ],
                            onChanged: (value) {
                              setState(
                                () => filterIkanId = value,
                              );
                            },
                          ),
                        ),
                        Expanded(
                          child: daftarPertumbuhan.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Belum ada catatan pertumbuhan ikan.',
                                  ),
                                )
                              : hasilFilter.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'Data pertumbuhan tidak ditemukan.',
                                      ),
                                    )
                                  : ListView(
                                      children: [
                                        if (!bisaTampilkanGrafik)
                                          const Padding(
                                            padding: EdgeInsets.all(12),
                                            child: Text(
                                              'Pilih satu jenis ikan untuk '
                                              'melihat grafik pertumbuhan '
                                              'agar data tidak tercampur.',
                                              textAlign: TextAlign.center,
                                            ),
                                          )
                                        else ...[
                                          grafikPertumbuhan(
                                            ikanTerpilih,
                                            'Grafik Perkembangan Berat',
                                            true,
                                          ),
                                          grafikPertumbuhan(
                                            ikanTerpilih,
                                            'Grafik Perkembangan Panjang',
                                            false,
                                          ),
                                        ],
                                        Padding(
                                          padding:
                                              const EdgeInsets.fromLTRB(
                                            16, 12, 16, 4,
                                          ),
                                          child: Text(
                                            'Riwayat Pengukuran '
                                            '(${hasilFilter.length})',
                                            style: const TextStyle(
                                              fontWeight:
                                                  FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        ...hasilFilter.reversed.map(
                                          (data) {
                                            return Card(
                                              margin:
                                                  const EdgeInsets
                                                      .symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              child: ListTile(
                                                leading:
                                                    const CircleAvatar(
                                                  child: Icon(
                                                    Icons.trending_up,
                                                  ),
                                                ),
                                                title: Text(
                                                  namaIkan(
                                                    data.ikanId,
                                                    daftarIkan,
                                                  ),
                                                ),
                                                subtitle: Text(
                                                  'Berat: ${data.berat} gram\n'
                                                  'Panjang: ${data.panjang} cm\n'
                                                  'Tanggal: ${data.tanggal.day}/'
                                                  '${data.tanggal.month}/'
                                                  '${data.tanggal.year}\n'
                                                  '${data.keterangan}',
                                                ),
                                                isThreeLine: true,
                                                trailing:
                                                    PopupMenuButton<
                                                        String>(
                                                  onSelected: (value) {
                                                    if (value == 'edit') {
                                                      bukaForm(data: data);
                                                    } else if (value ==
                                                        'hapus') {
                                                      hapusPertumbuhan(
                                                        data.id!,
                                                      );
                                                    }
                                                  },
                                                  itemBuilder: (context) =>
                                                      [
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
                                          },
                                        ),
                                      ],
                                    ),
                        ),
                      ],
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: loading ||
                provider.isLoadingIkan ||
                daftarIkan.isEmpty
            ? null
            : () => bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class GrafikPertumbuhanPainter extends CustomPainter {
  final List<double> nilai;
  final List<DateTime> tanggal;

  GrafikPertumbuhanPainter({
    required this.nilai,
    required this.tanggal,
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

    final garis = Paint()
      ..color = Colors.teal
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final titik = Paint()
      ..color = Colors.teal
      ..style = PaintingStyle.fill;

    final grid = Paint()
      ..color = Colors.grey.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = atas + (tinggi / 3) * i;

      canvas.drawLine(
        Offset(kiri, y),
        Offset(size.width - kanan, y),
        grid,
      );
    }

    final minimum = nilai.reduce((a, b) => a < b ? a : b);
    final maksimum = nilai.reduce((a, b) => a > b ? a : b);
    final rentang = maksimum - minimum;

    final tanggalAwal = tanggal
        .map((e) => e.millisecondsSinceEpoch)
        .reduce((a, b) => a < b ? a : b);

    final tanggalAkhir = tanggal
        .map((e) => e.millisecondsSinceEpoch)
        .reduce((a, b) => a > b ? a : b);

    final rentangWaktu = tanggalAkhir - tanggalAwal;

    final posisi = <Offset>[];

    for (int i = 0; i < nilai.length; i++) {
      final waktu = tanggal[i].millisecondsSinceEpoch;

      final x = rentangWaktu == 0
          ? kiri + lebar / 2
          : kiri +
              ((waktu - tanggalAwal) / rentangWaktu) * lebar;

      final normalisasi = rentang == 0
          ? 0.5
          : (nilai[i] - minimum) / rentang;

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

      if (nilai.length <= 6) {
        final teks = TextPainter(
          text: TextSpan(
            text: '${tanggal[i].day}/${tanggal[i].month}',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 9,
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
    covariant GrafikPertumbuhanPainter oldDelegate,
  ) {
    if (oldDelegate.nilai.length != nilai.length ||
        oldDelegate.tanggal.length != tanggal.length) {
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
