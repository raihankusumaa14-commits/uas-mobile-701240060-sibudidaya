import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kolam_model.dart';
import '../providers/app_provider.dart';
import '../services/database_helper.dart';

class KolamScreen extends StatefulWidget {
  const KolamScreen({super.key});

  @override
  State<KolamScreen> createState() => _KolamScreenState();
}

class _KolamScreenState extends State<KolamScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<AppProvider>().loadKolam();
      }
    });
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

                await context.read<AppProvider>().refreshKolam();

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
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
      await context.read<AppProvider>().refreshKolam();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus kolam: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Kolam'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(provider.errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: provider.refreshKolam,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : provider.kolamList.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada data kolam. Tambahkan kolam.',
                      ),
                    )
                  : ListView.builder(
                      itemCount: provider.kolamList.length,
                      itemBuilder: (context, index) {
                        final kolam = provider.kolamList[index];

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
                              'Volume: '
                              '${kolam.volumeM3.toStringAsFixed(2)} m³',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () =>
                                      tambahKolam(kolam: kolam),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () =>
                                      hapusKolam(kolam.id!),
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
