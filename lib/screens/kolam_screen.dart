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
    try {
      final data = await DatabaseHelper.instance.getAllKolam();
      if (!mounted) return;

      setState(() {
        daftarKolam = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat kolam: $e')),
      );
    }
  }

  Future<void> tambahKolam({KolamModel? kolam}) async {
    final edit = kolam != null;
    final nama = TextEditingController(text: kolam?.nama ?? '');
    final panjang = TextEditingController(
      text: kolam?.panjang.toString() ?? '',
    );
    final lebar = TextEditingController(
      text: kolam?.lebar.toString() ?? '',
    );
    final kedalaman = TextEditingController(
      text: kolam?.kedalaman.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(edit ? 'Ubah Kolam' : 'Tambah Kolam'),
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
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              final data = KolamModel(
                id: kolam?.id,
                nama: nama.text.trim(),
                panjang: double.parse(
                  panjang.text.replaceAll(',', '.'),
                ),
                lebar: double.parse(
                  lebar.text.replaceAll(',', '.'),
                ),
                kedalaman: double.parse(
                  kedalaman.text.replaceAll(',', '.'),
                ),
                createdAt: kolam?.createdAt,
              );

              try {
                if (edit) {
                  await DatabaseHelper.instance.updateKolam(data);
                } else {
                  await DatabaseHelper.instance.insertKolam(data);
                }

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                await muatKolam();
              } catch (e) {
                if (!dialogContext.mounted) return;
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan kolam: $e')),
                );
              }
            },
            child: Text(edit ? 'Simpan Perubahan' : 'Simpan'),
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
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kolam?'),
        content: const Text(
          'Data kolam beserta data ikan, pakan, '
          'pertumbuhan, dan kualitas air yang terkait '
          'dapat ikut terhapus. Apakah kamu yakin?',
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
      await DatabaseHelper.instance.deleteKolam(id);
      await muatKolam();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus kolam: $e')),
      );
    }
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
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => tambahKolam(kolam: kolam),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => hapusKolam(kolam.id!),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => tambahKolam(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
