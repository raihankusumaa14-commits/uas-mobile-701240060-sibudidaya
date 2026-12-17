import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
  String kataKunci = '';
  int? filterIkanId;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;

      await context.read<AppProvider>().loadIkan();
      await muatData();
    });
  }

  Future<void> muatData() async {
    try {
      final hasil =
          await DatabaseHelper.instance.getAllPertumbuhan();

      if (!mounted) return;

      setState(() {
        daftarPertumbuhan = hasil;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat pertumbuhan: $e')),
      );
    }
  }

  String namaIkan(
    int id,
    List<Map<String, dynamic>> daftarIkan,
  ) {
    final hasil = daftarIkan.where((ikan) => ikan['id'] == id);

    return hasil.isEmpty
        ? 'Ikan tidak ditemukan'
        : hasil.first['nama_ikan'] as String;
  }

  List<PertumbuhanModel> get dataTerfilter {
    final provider = context.read<AppProvider>();
    final hasil = daftarPertumbuhan.where((data) {
      final nama = namaIkan(data.ikanId, provider.ikanList)
          .toLowerCase();

      final keterangan = data.keterangan.toLowerCase();
      final cocokKataKunci =
          nama.contains(kataKunci.toLowerCase()) ||
          keterangan.contains(kataKunci.toLowerCase());

      final cocokIkan =
          filterIkanId == null || data.ikanId == filterIkanId;

      return cocokKataKunci && cocokIkan;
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

    int ikanId = data?.ikanId ?? daftarIkan.first['id'] as int;
    DateTime tanggal = data?.tanggal ?? DateTime.now();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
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
                    value: ikanId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih jenis ikan',
                    ),
                    items: daftarIkan.map((ikan) {
                      return DropdownMenuItem<int>(
                        value: ikan['id'] as int,
                        child: Text(ikan['nama_ikan'] as String),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => ikanId = value);
                      }
                    },
                  ),
                  TextFormField(
                    controller: berat,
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
                    controller: keterangan,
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
                if (!formKey.currentState!.validate()) return;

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

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  await muatData();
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
        ),
      ),
    );

    berat.dispose();
    panjang.dispose();
    keterangan.dispose();
  }

  Future<void> hapusPertumbuhan(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: const Text(
          'Yakin ingin menghapus catatan pertumbuhan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await DatabaseHelper.instance.deletePertumbuhan(id);
      await muatData();
    }
  }

  Widget grafikPertumbuhan(List<PertumbuhanModel> data) {
    if (data.isEmpty) {
      return const SizedBox.shrink();
    }

    final grafikData = [...data]
      ..sort((a, b) => a.tanggal.compareTo(b.tanggal));

    final nilaiBerat = grafikData.map((e) => e.berat).toList();
    final beratMaksimum = nilaiBerat.reduce(
      (a, b) => a > b ? a : b,
    );

    final beratMinimum = nilaiBerat.reduce(
      (a, b) => a < b ? a : b,
    );

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Grafik Perkembangan Berat',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Berat tertinggi: ${beratMaksimum.toStringAsFixed(1)} gram',
            ),
            Text(
              'Berat terendah: ${beratMinimum.toStringAsFixed(1)} gram',
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 170,
              width: double.infinity,
              child: CustomPaint(
                painter: GrafikPertumbuhanPainter(
                  nilaiBerat: nilaiBerat,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Urutan pengukuran berdasarkan tanggal',
              style: TextStyle(fontSize: 12),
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Pertumbuhan'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: loading || provider.isLoadingIkan
          ? const Center(child: CircularProgressIndicator())
          : provider.ikanErrorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(provider.ikanErrorMessage!),
                      ElevatedButton(
                        onPressed: () async {
                          await context.read<AppProvider>().loadIkan();
                          await muatData();
                        },
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Cari nama ikan atau keterangan...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: kataKunci.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    setState(() => kataKunci = '');
                                  },
                                ),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() => kataKunci = value);
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: DropdownButtonFormField<int?>(
                        value: filterIkanId,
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
                              value: ikan['id'] as int,
                              child: Text(
                                ikan['nama_ikan'] as String,
                              ),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() => filterIkanId = value);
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
                                    grafikPertumbuhan(hasilFilter),
                                    ...hasilFilter.reversed.map((data) {
                                      return Card(
                                        margin:
                                            const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        child: ListTile(
                                          leading: const CircleAvatar(
                                            child: Icon(Icons.trending_up),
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
                                          trailing: PopupMenuButton<String>(
                                            onSelected: (value) {
                                              if (value == 'edit') {
                                                bukaForm(data: data);
                                              } else if (value == 'hapus') {
                                                hapusPertumbuhan(data.id!);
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
        onPressed: bukaForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class GrafikPertumbuhanPainter extends CustomPainter {
  final List<double> nilaiBerat;

  GrafikPertumbuhanPainter({
    required this.nilaiBerat,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (nilaiBerat.isEmpty) return;

    final garis = Paint()
      ..color = Colors.teal
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final titik = Paint()
      ..color = Colors.teal
      ..style = PaintingStyle.fill;

    final sumbu = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1;

    const kiri = 8.0;
    const kanan = 8.0;
    const atas = 12.0;
    const bawah = 16.0;

    final lebar = size.width - kiri - kanan;
    final tinggi = size.height - atas - bawah;

    canvas.drawLine(
      Offset(kiri, atas),
      Offset(kiri, size.height - bawah),
      sumbu,
    );

    canvas.drawLine(
      Offset(kiri, size.height - bawah),
      Offset(size.width - kanan, size.height - bawah),
      sumbu,
    );

    final minimum = nilaiBerat.reduce(
      (a, b) => a < b ? a : b,
    );

    final maksimum = nilaiBerat.reduce(
      (a, b) => a > b ? a : b,
    );

    final rentang = maksimum - minimum;

    final posisi = <Offset>[];

    for (int i = 0; i < nilaiBerat.length; i++) {
      final x = nilaiBerat.length == 1
          ? kiri + lebar / 2
          : kiri + (i / (nilaiBerat.length - 1)) * lebar;

      final normalisasi = rentang == 0
          ? 0.5
          : (nilaiBerat[i] - minimum) / rentang;

      final y = atas + tinggi - (normalisasi * tinggi);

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

    for (final offset in posisi) {
      canvas.drawCircle(offset, 4, titik);
    }
  }

  @override
  bool shouldRepaint(covariant GrafikPertumbuhanPainter oldDelegate) {
    return oldDelegate.nilaiBerat != nilaiBerat;
  }
}

