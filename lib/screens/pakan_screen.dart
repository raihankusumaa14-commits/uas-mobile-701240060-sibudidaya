import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pakan_model.dart';
import '../services/database_helper.dart';
import '../providers/app_provider.dart';

class PakanScreen extends StatefulWidget {
  const PakanScreen({super.key});

  @override
  State<PakanScreen> createState() => _PakanScreenState();
}

class _PakanScreenState extends State<PakanScreen> {
  List<PakanModel> daftarPakan = [];
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    muatPakan();
  }

  Future<void> muatPakan() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final pakan = await DatabaseHelper.instance.getAllPakan();

      if (!mounted) return;

      setState(() {
        daftarPakan = pakan;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Gagal memuat data pakan: $e';
        loading = false;
      });
    }
  }

  Future<void> tambahPakan() async {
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

    final jenis = TextEditingController();
    final jumlah = TextEditingController();
    final keterangan = TextEditingController();

    int kolamId = daftarKolam.first.id!;
    String satuan = 'gram';
    DateTime tanggal = DateTime.now();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah Pemberian Pakan'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: jenis,
                    decoration: const InputDecoration(
                      labelText: 'Jenis pakan',
                      hintText: 'Contoh: Pelet',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty
                            ? 'Jenis pakan wajib diisi'
                            : null,
                  ),
                  TextFormField(
                    controller: jumlah,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah pakan',
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      final n = double.tryParse(
                        (v ?? '').replaceAll(',', '.'),
                      );

                      if (n == null || n <= 0) {
                        return 'Masukkan jumlah yang benar';
                      }

                      return null;
                    },
                  ),
                  DropdownButtonFormField<String>(
                    value: satuan,
                    decoration: const InputDecoration(
                      labelText: 'Satuan',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'gram',
                        child: Text('Gram'),
                      ),
                      DropdownMenuItem(
                        value: 'kg',
                        child: Text('Kilogram'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => satuan = value);
                      }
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
                    title: const Text('Tanggal pemberian'),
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

                await DatabaseHelper.instance.insertPakan(
                  PakanModel(
                    kolamId: kolamId,
                    jenisPakan: jenis.text.trim(),
                    jumlah: double.parse(
                      jumlah.text.replaceAll(',', '.'),
                    ),
                    satuan: satuan,
                    tanggal: tanggal,
                    keterangan: keterangan.text.trim(),
                  ),
                );

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                await muatPakan();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    jenis.dispose();
    jumlah.dispose();
    keterangan.dispose();
  }

  Future<void> hapusPakan(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan Pakan?'),
        content: const Text(
          'Catatan pakan yang dihapus tidak dapat dikembalikan.',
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

    await DatabaseHelper.instance.deletePakan(id);
    await muatPakan();
  }

  String namaKolam(int id, AppProvider provider) {
    final hasil = provider.kolamList.where((k) => k.id == id);

    return hasil.isEmpty ? 'Kolam tidak ditemukan' : hasil.first.nama;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencatatan Pakan'),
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
                        onPressed: muatPakan,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : daftarPakan.isEmpty
                  ? const Center(
                      child: Text('Belum ada catatan pakan.'),
                    )
                  : ListView.builder(
                      itemCount: daftarPakan.length,
                      itemBuilder: (context, index) {
                        final pakan = daftarPakan[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.restaurant),
                            ),
                            title: Text(pakan.jenisPakan),
                            subtitle: Text(
                              '${pakan.jumlah} ${pakan.satuan}\n'
                              'Kolam: ${namaKolam(pakan.kolamId, provider)}\n'
                              'Tanggal: ${pakan.tanggal.day}/'
                              '${pakan.tanggal.month}/'
                              '${pakan.tanggal.year}',
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () => hapusPakan(pakan.id!),
                            ),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: tambahPakan,
        child: const Icon(Icons.add),
      ),
    );
  }
}
