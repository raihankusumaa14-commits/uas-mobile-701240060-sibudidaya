import 'package:flutter/material.dart';
import '../models/kolam_model.dart';
import '../services/database_helper.dart';

class KolamScreen extends StatefulWidget {
  const KolamScreen({super.key});

  @override
  State<KolamScreen> createState() => _KolamScreenState();
}

class _KolamScreenState extends State<KolamScreen> {
  List<KolamModel> daftarKolam = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    muatKolam();
  }

  Future<void> muatKolam() async {
    final data = await DatabaseHelper.instance.getAllKolam();
    if (!mounted) return;

    setState(() {
      daftarKolam = data;
      loading = false;
    });
  }

  Future<void> tambahKolam() async {
    final nama = TextEditingController();
    final panjang = TextEditingController();
    final lebar = TextEditingController();
    final kedalaman = TextEditingController();

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Kolam'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nama,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kolam',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          ? 'Nama kolam wajib diisi'
                          : null,
                ),
                TextFormField(
                  controller: panjang,
                  decoration: const InputDecoration(
                    labelText: 'Panjang (meter)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: angkaValid,
                ),
                TextFormField(
                  controller: lebar,
                  decoration: const InputDecoration(
                    labelText: 'Lebar (meter)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: angkaValid,
                ),
                TextFormField(
                  controller: kedalaman,
                  decoration: const InputDecoration(
                    labelText: 'Kedalaman (meter)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: angkaValid,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              await DatabaseHelper.instance.insertKolam(
                KolamModel(
                  nama: nama.text.trim(),
                  panjang: double.parse(panjang.text.replaceAll(',', '.')),
                  lebar: double.parse(lebar.text.replaceAll(',', '.')),
                  kedalaman:
                      double.parse(kedalaman.text.replaceAll(',', '.')),
                ),
              );

              if (context.mounted) Navigator.pop(context);
              await muatKolam();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    nama.dispose();
    panjang.dispose();
    lebar.dispose();
    kedalaman.dispose();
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

  Future<void> hapusKolam(int id) async {
    await DatabaseHelper.instance.deleteKolam(id);
    await muatKolam();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Kolam'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : daftarKolam.isEmpty
              ? const Center(
                  child: Text('Belum ada data kolam. Tambahkan kolam.'),
                )
              : ListView.builder(
                  itemCount: daftarKolam.length,
                  itemBuilder: (context, index) {
                    final kolam = daftarKolam[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.water),
                        ),
                        title: Text(kolam.nama),
                        subtitle: Text(
                          '${kolam.panjang} × ${kolam.lebar} × '
                          '${kolam.kedalaman} m\n'
                          'Volume: ${kolam.volumeM3.toStringAsFixed(2)} m³',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => hapusKolam(kolam.id!),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: tambahKolam,
        child: const Icon(Icons.add),
      ),
    );
  }
}
