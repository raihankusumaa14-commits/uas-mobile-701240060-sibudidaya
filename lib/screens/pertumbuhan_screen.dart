import 'package:flutter/material.dart';
import '../models/pertumbuhan_model.dart';
import '../services/database_helper.dart';

class PertumbuhanScreen extends StatefulWidget {
  const PertumbuhanScreen({super.key});

  @override
  State<PertumbuhanScreen> createState() => _PertumbuhanScreenState();
}

class _PertumbuhanScreenState extends State<PertumbuhanScreen> {
  List<PertumbuhanModel> daftarPertumbuhan = [];
  List<Map<String, dynamic>> daftarIkan = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  Future<void> muatData() async {
    final db = await DatabaseHelper.instance.database;
    final pertumbuhan =
        await DatabaseHelper.instance.getAllPertumbuhan();
    final ikan = await db.query('ikan');

    if (!mounted) return;

    setState(() {
      daftarPertumbuhan = pertumbuhan;
      daftarIkan = ikan;
      loading = false;
    });
  }

  Future<void> tambahPertumbuhan() async {
    if (daftarIkan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan data ikan terlebih dahulu')),
      );
      return;
    }

    final berat = TextEditingController();
    final panjang = TextEditingController();
    final keterangan = TextEditingController();
    int ikanId = daftarIkan.first['id'] as int;
    DateTime tanggal = DateTime.now();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Catat Pertumbuhan'),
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
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: angkaValid,
                  ),
                  TextFormField(
                    controller: panjang,
                    decoration: const InputDecoration(
                      labelText: 'Panjang rata-rata (cm)',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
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

                await DatabaseHelper.instance.insertPertumbuhan(
                  PertumbuhanModel(
                    ikanId: ikanId,
                    berat: double.parse(
                      berat.text.replaceAll(',', '.'),
                    ),
                    panjang: double.parse(
                      panjang.text.replaceAll(',', '.'),
                    ),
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

    berat.dispose();
    panjang.dispose();
    keterangan.dispose();
  }

  String? angkaValid(String? value) {
    final angka = double.tryParse(
      (value ?? '').replaceAll(',', '.'),
    );

    if (angka == null || angka <= 0) {
      return 'Masukkan angka lebih dari 0';
    }
    return null;
  }

  Future<void> hapusPertumbuhan(int id) async {
    await DatabaseHelper.instance.deletePertumbuhan(id);
    await muatData();
  }

  String namaIkan(int id) {
    final hasil = daftarIkan.where((i) => i['id'] == id);
    return hasil.isEmpty
        ? 'Ikan tidak ditemukan'
        : hasil.first['nama_ikan'] as String;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Pertumbuhan'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : daftarPertumbuhan.isEmpty
              ? const Center(
                  child: Text('Belum ada catatan pertumbuhan ikan.'),
                )
              : ListView.builder(
                  itemCount: daftarPertumbuhan.length,
                  itemBuilder: (context, index) {
                    final data = daftarPertumbuhan[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.trending_up),
                        ),
                        title: Text(namaIkan(data.ikanId)),
                        subtitle: Text(
                          'Berat: ${data.berat} gram\n'
                          'Panjang: ${data.panjang} cm\n'
                          'Tanggal: ${data.tanggal.day}/'
                          '${data.tanggal.month}/'
                          '${data.tanggal.year}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () => hapusPertumbuhan(data.id!),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: tambahPertumbuhan,
        child: const Icon(Icons.add),
      ),
    );
  }
}

