
import 'package:material_ui/material_ui.dart';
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
  String kataKunci = '';
  String filterUkuran = 'Semua';
  String urutan = 'Terbaru';

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (mounted) {
        context.read<AppProvider>().loadKolam();
      }
    });
  }

  List<KolamModel> getDataTerfilter(List<KolamModel> data) {
    final hasil = data.where((kolam) {
      final cocokNama = kolam.nama
          .toLowerCase()
          .contains(kataKunci.toLowerCase());

      final volume = kolam.volumeM3;

      final cocokUkuran = switch (filterUkuran) {
        'Kecil' => volume < 5,
        'Sedang' => volume >= 5 && volume <= 20,
        'Besar' => volume > 20,
        _ => true,
      };

      return cocokNama && cocokUkuran;
    }).toList();

    switch (urutan) {
      case 'Volume terkecil':
        hasil.sort((a, b) => a.volumeM3.compareTo(b.volumeM3));
        break;
      case 'Volume terbesar':
        hasil.sort((a, b) => b.volumeM3.compareTo(a.volumeM3));
        break;
      case 'Nama A-Z':
        hasil.sort((a, b) => a.nama.compareTo(b.nama));
        break;
      default:
        hasil.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return hasil;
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
    var isSaving = false;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (contextDialog, setDialogState) => AlertDialog(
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
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: angkaValid,
                    ),
                    TextFormField(
                      controller: lebar,
                      decoration: const InputDecoration(
                        labelText: 'Lebar (meter)',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: angkaValid,
                    ),
                    TextFormField(
                      controller: kedalaman,
                      decoration: const InputDecoration(
                        labelText: 'Kedalaman (meter)',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: angkaValid,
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
                        if (!formKey.currentState!.validate()) return;

                        setDialogState(() => isSaving = true);

                        final data = KolamModel(
                          id: kolam?.id,
                          nama: nama.text.trim(),
                          panjang: double.parse(
                            panjang.text.trim().replaceAll(',', '.'),
                          ),
                          lebar: double.parse(
                            lebar.text.trim().replaceAll(',', '.'),
                          ),
                          kedalaman: double.parse(
                            kedalaman.text.trim().replaceAll(',', '.'),
                          ),
                          createdAt: kolam?.createdAt,
                        );

                        try {
                          if (edit) {
                            await DatabaseHelper.instance.updateKolam(data);
                          } else {
                            await DatabaseHelper.instance.insertKolam(data);
                          }

                          if (!mounted || !dialogContext.mounted) return;

                          await context.read<AppProvider>().refreshKolam();

                          if (!dialogContext.mounted) return;
                          Navigator.pop(dialogContext);
                        } catch (e) {
                          if (!dialogContext.mounted) return;

                          setDialogState(() => isSaving = false);

                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(
                              content: Text('Gagal menyimpan kolam: $e'),
                            ),
                          );
                        }
                      },
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : Text(edit ? 'Simpan Perubahan' : 'Simpan'),
              ),
            ],
          ),
        ),
      );
    } finally {
      nama.dispose();
      panjang.dispose();
      lebar.dispose();
      kedalaman.dispose();
    }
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

      if (!mounted) return;

      final provider = context.read<AppProvider>();
      await provider.refreshKolam();
      await provider.refreshIkan();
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
    final daftarKolam = getDataTerfilter(provider.kolamList);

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
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Cari nama kolam...',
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
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: filterUkuran,
                              decoration: const InputDecoration(
                                labelText: 'Ukuran',
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Semua',
                                  child: Text('Semua'),
                                ),
                                DropdownMenuItem(
                                  value: 'Kecil',
                                  child: Text('Kecil (<5 m³)'),
                                ),
                                DropdownMenuItem(
                                  value: 'Sedang',
                                  child: Text('Sedang (5–20 m³)'),
                                ),
                                DropdownMenuItem(
                                  value: 'Besar',
                                  child: Text('Besar (>20 m³)'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => filterUkuran = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: urutan,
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
                                  value: 'Volume terkecil',
                                  child: Text('Volume terkecil'),
                                ),
                                DropdownMenuItem(
                                  value: 'Volume terbesar',
                                  child: Text('Volume terbesar'),
                                ),
                                DropdownMenuItem(
                                  value: 'Nama A-Z',
                                  child: Text('Nama A-Z'),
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
                    const SizedBox(height: 8),
                    Expanded(
                      child: provider.kolamList.isEmpty
                          ? const Center(
                              child: Text(
                                'Belum ada data kolam. Tambahkan kolam.',
                              ),
                            )
                          : daftarKolam.isEmpty
                              ? const Center(
                                  child: Text('Kolam tidak ditemukan.'),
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
                                          '${kolam.panjang} × '
                                          '${kolam.lebar} × '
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
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => tambahKolam(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
