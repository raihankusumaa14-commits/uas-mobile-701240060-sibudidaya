import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ikan_model.dart';
import '../services/database_helper.dart';
import '../providers/app_provider.dart';

class IkanScreen extends StatefulWidget {
  const IkanScreen({super.key});

  @override
  State<IkanScreen> createState() => _IkanScreenState();
}

class _IkanScreenState extends State<IkanScreen> {
  List<IkanModel> daftarIkan = [];
  bool loading = true;
  String? errorMessage;

  final TextEditingController pencarianController =
      TextEditingController();

  String kataKunci = '';

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;
      await context.read<AppProvider>().loadIkan();
      await muatIkan();
    });
  }

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  Future<void> muatIkan() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final ikan = await DatabaseHelper.instance.getAllIkan();

      if (!mounted) return;

      setState(() {
        daftarIkan = ikan;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Gagal memuat data ikan: $e';
        loading = false;
      });
    }
  }

  Future<void> tambahIkan() async {
    final provider = context.read<AppProvider>();
    final daftarKolam = provider.kolamList;

    if (daftarKolam.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan kolam terlebih dahulu'),
        ),
      );
      return;
    }

    final nama = TextEditingController();
    final jumlah = TextEditingController();
    final keterangan = TextEditingController();

    int kolamId = daftarKolam.first.id!;
    DateTime tanggal = DateTime.now();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah Data Ikan'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nama,
                    decoration: const InputDecoration(
                      labelText: 'Jenis ikan',
                      hintText: 'Contoh: Lele, Nila, Patin',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty
                            ? 'Jenis ikan wajib diisi'
                            : null,
                  ),
                  TextFormField(
                    controller: jumlah,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah bibit (ekor)',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n <= 0) {
                        return 'Masukkan jumlah yang benar';
                      }
                      return null;
                    },
                  ),
                  DropdownButtonFormField<int>(
                    value: kolamId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih kolam',
                    ),
                    items: daftarKolam.map((kolam) {
                      return DropdownMenuItem<int>(
                        value: kolam.id,
                        child: Text(kolam.nama),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => kolamId = value);
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tanggal tebar'),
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

                await DatabaseHelper.instance.insertIkan(
                  IkanModel(
                    kolamId: kolamId,
                    namaIkan: nama.text.trim(),
                    jumlah: int.parse(jumlah.text),
                    tanggalTebar: tanggal,
                    keterangan: keterangan.text.trim(),
                  ),
                );

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                await context.read<AppProvider>().refreshIkan();
                await muatIkan();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    nama.dispose();
    jumlah.dispose();
    keterangan.dispose();
  }

  Future<void> hapusIkan(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data Ikan?'),
        content: const Text(
          'Data ikan yang dihapus tidak dapat dikembalikan.',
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

    if (konfirmasi != true) return;

    await DatabaseHelper.instance.deleteIkan(id);
    await context.read<AppProvider>().refreshIkan();
    await muatIkan();
  }

  String namaKolam(int id, AppProvider provider) {
    final hasil = provider.kolamList.where((k) => k.id == id);

    return hasil.isEmpty
        ? 'Kolam tidak ditemukan'
        : hasil.first.nama;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    final ikanTerfilter = daftarIkan.where((ikan) {
      final namaIkan = ikan.namaIkan.toLowerCase();
      final nama = namaKolam(ikan.kolamId, provider).toLowerCase();
      final kata = kataKunci.toLowerCase();

      return namaIkan.contains(kata) || nama.contains(kata);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Ikan'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(errorMessage!),
                      ElevatedButton(
                        onPressed: muatIkan,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : daftarIkan.isEmpty
                  ? const Center(
                      child: Text('Belum ada data ikan.'),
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
                              hintText: 'Cari jenis ikan atau kolam...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: kataKunci.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        pencarianController.clear();
                                        setState(() {
                                          kataKunci = '';
                                        });
                                      },
                                    )
                                  : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ikanTerfilter.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Data ikan tidak ditemukan.',
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: ikanTerfilter.length,
                                  itemBuilder: (context, index) {
                                    final ikan = ikanTerfilter[index];

                                    return Card(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      child: ListTile(
                                        leading: const CircleAvatar(
                                          child: Icon(Icons.set_meal),
                                        ),
                                        title: Text(ikan.namaIkan),
                                        subtitle: Text(
                                          '${ikan.jumlah} ekor\n'
                                          'Kolam: ${namaKolam(ikan.kolamId, provider)}\n'
                                          'Tanggal tebar: '
                                          '${ikan.tanggalTebar.day}/'
                                          '${ikan.tanggalTebar.month}/'
                                          '${ikan.tanggalTebar.year}',
                                        ),
                                        isThreeLine: true,
                                        trailing: IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () =>
                                              hapusIkan(ikan.id!),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: tambahIkan,
        child: const Icon(Icons.add),
      ),
    );
  }
}

