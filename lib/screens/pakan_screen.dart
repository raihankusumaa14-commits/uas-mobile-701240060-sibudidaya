import 'package:flutter/material.dart';
import '../models/pakan_model.dart';
import '../services/database_helper.dart';

class PakanScreen extends StatefulWidget {
  const PakanScreen({super.key});

  @override
  State<PakanScreen> createState() => _PakanScreenState();
}

class _PakanScreenState extends State<PakanScreen> {
  List<PakanModel> daftarPakan = [];
  List<Map<String, dynamic>> daftarKolam = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  Future<void> muatData() async {
    final db = await DatabaseHelper.instance.database;
    final pakan = await DatabaseHelper.instance.getAllPakan();
    final kolam = await db.query('kolam');

    if (!mounted) return;

    setState(() {
      daftarPakan = pakan;
      daftarKolam = kolam;
      loading = false;
    });
  }

  Future<void> tambahPakan() async {
    if (daftarKolam.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan kolam terlebih dahulu')),
      );
      return;
    }

    final jenis = TextEditingController();
    final jumlah = TextEditingController();
    final keterangan = TextEditingController();
    int kolamId = daftarKolam.first['id'] as int;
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
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Jenis pakan wajib diisi'
                        : null,
                  ),
                  TextFormField(
                    controller: jumlah,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah pakan',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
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
                    decoration: const InputDecoration(labelText: 'Satuan'),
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
                    decoration: const InputDecoration(labelText: 'Pilih kolam'),
                    items: daftarKolam.map((kolam) {
                      return DropdownMenuItem<int>(
                        value: kolam['id'] as int,
                        child: Text(kolam['nama'] as String),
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
                await muatData();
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
    await DatabaseHelper.instance.deletePakan(id);
    await muatData();
  }

  String namaKolam(int id) {
    final hasil = daftarKolam.where((k) => k['id'] == id);
    return hasil.isEmpty ? 'Kolam tidak ditemukan' : hasil.first['nama'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencatatan Pakan'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : daftarPakan.isEmpty
              ? const Center(child: Text('Belum ada catatan pakan.'))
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
                          'Kolam: ${namaKolam(pakan.kolamId)}\n'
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
