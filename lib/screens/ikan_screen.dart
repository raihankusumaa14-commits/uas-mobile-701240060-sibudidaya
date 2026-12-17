
import 'package:material_ui/material_ui.dart';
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
  final TextEditingController pencarianController =
      TextEditingController();

  String kataKunci = '';
  int? filterKolamId;
  String urutan = 'Terbaru';

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;

      final provider = context.read<AppProvider>();

      await provider.loadKolam();

      if (!mounted) return;

      await provider.loadIkan();
    });
  }

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  List<IkanModel> getDataTerfilter(AppProvider provider) {
    final hasil = provider.ikanList.where((ikan) {
      final namaIkan = ikan.namaIkan.toLowerCase();

      final hasilKolam = provider.kolamList
          .where((k) => k.id == ikan.kolamId);

      final namaKolam = hasilKolam.isEmpty
          ? 'kolam tidak ditemukan'
          : hasilKolam.first.nama.toLowerCase();

      final kata = kataKunci.toLowerCase();

      final cocokPencarian =
          namaIkan.contains(kata) || namaKolam.contains(kata);

      final cocokKolam =
          filterKolamId == null || ikan.kolamId == filterKolamId;

      return cocokPencarian && cocokKolam;
    }).toList();

    switch (urutan) {
      case 'Jumlah terbanyak':
        hasil.sort((a, b) => b.jumlah.compareTo(a.jumlah));
        break;
      case 'Jumlah tersedikit':
        hasil.sort((a, b) => a.jumlah.compareTo(b.jumlah));
        break;
      case 'Nama A-Z':
        hasil.sort((a, b) => a.namaIkan.compareTo(b.namaIkan));
        break;
      default:
        hasil.sort(
          (a, b) => b.tanggalTebar.compareTo(a.tanggalTebar),
        );
    }

    return hasil;
  }

  Future<void> bukaForm({IkanModel? ikan}) async {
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

    final edit = ikan != null;

    final nama = TextEditingController(
      text: ikan?.namaIkan ?? '',
    );

    final jumlah = TextEditingController(
      text: ikan?.jumlah.toString() ?? '',
    );

    final keterangan = TextEditingController(
      text: ikan?.keterangan ?? '',
    );

    int kolamId = ikan?.kolamId ?? daftarKolam.first.id!;
    DateTime tanggal = ikan?.tanggalTebar ?? DateTime.now();

    final formKey = GlobalKey<FormState>();
    var isSaving = false;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (contextDialog, setDialogState) => AlertDialog(
            title: Text(
              edit ? 'Edit Data Ikan' : 'Tambah Data Ikan',
            ),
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
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Jenis ikan wajib diisi';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: jumlah,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah bibit (ekor)',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final angka = int.tryParse(
                          (value ?? '').trim(),
                        );

                        if (angka == null || angka <= 0) {
                          return 'Masukkan jumlah lebih dari 0';
                        }

                        return null;
                      },
                    ),
                    DropdownButtonFormField<int>(
                      initialValue: kolamId,
                      decoration: const InputDecoration(
                        labelText: 'Pilih kolam',
                      ),
                      items: daftarKolam.map((kolam) {
                        return DropdownMenuItem<int>(
                          value: kolam.id,
                          child: Text(kolam.nama),
                        );
                      }).toList(),
                      onChanged: isSaving
                          ? null
                          : (value) {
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
                      onTap: isSaving
                          ? null
                          : () async {
                              final picked = await showDatePicker(
                                context: contextDialog,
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

                        final data = IkanModel(
                          id: ikan?.id,
                          kolamId: kolamId,
                          namaIkan: nama.text.trim(),
                          jumlah: int.parse(jumlah.text.trim()),
                          tanggalTebar: tanggal,
                          keterangan: keterangan.text.trim(),
                        );

                        try {
                          if (edit) {
                            await DatabaseHelper.instance.updateIkan(data);
                          } else {
                            await DatabaseHelper.instance.insertIkan(data);
                          }

                          if (!mounted || !dialogContext.mounted) return;

                          await provider.refreshIkan();

                          if (!dialogContext.mounted) return;

                          Navigator.pop(dialogContext);
                        } catch (e) {
                          if (!dialogContext.mounted) return;

                          setDialogState(() => isSaving = false);

                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Gagal menyimpan data ikan: $e',
                              ),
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
                    : Text(
                        edit ? 'Simpan Perubahan' : 'Simpan',
                      ),
              ),
            ],
          ),
        ),
      );
    } finally {
      nama.dispose();
      jumlah.dispose();
      keterangan.dispose();
    }
  }

  Future<void> hapusIkan(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Data Ikan?'),
        content: const Text(
          'Catatan pertumbuhan ikan ini juga dapat ikut terhapus. '
          'Apakah kamu yakin?',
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
      await DatabaseHelper.instance.deleteIkan(id);

      if (!mounted) return;

      await context.read<AppProvider>().refreshIkan();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus ikan: $e'),
        ),
      );
    }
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
    final ikanTerfilter = getDataTerfilter(provider);

    final adaError =
        provider.errorMessage != null ||
        provider.ikanErrorMessage != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Ikan'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: provider.isLoading || provider.isLoadingIkan
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : adaError
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          provider.errorMessage ??
                              provider.ikanErrorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () async {
                            await provider.loadKolam();
                            await provider.loadIkan();
                          },
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: pencarianController,
                        onChanged: (value) {
                          setState(() => kataKunci = value.trim());
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari jenis ikan atau kolam...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: kataKunci.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    pencarianController.clear();
                                    setState(() => kataKunci = '');
                                  },
                                ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int?>(
                              initialValue: filterKolamId,
                              decoration: const InputDecoration(
                                labelText: 'Filter kolam',
                                border: OutlineInputBorder(),
                              ),
                              items: [
                                const DropdownMenuItem<int?>(
                                  value: null,
                                  child: Text('Semua kolam'),
                                ),
                                ...provider.kolamList.map((kolam) {
                                  return DropdownMenuItem<int?>(
                                    value: kolam.id,
                                    child: Text(kolam.nama),
                                  );
                                }),
                              ],
                              onChanged: (value) {
                                setState(() => filterKolamId = value);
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
                                  value: 'Jumlah terbanyak',
                                  child: Text('Terbanyak'),
                                ),
                                DropdownMenuItem(
                                  value: 'Jumlah tersedikit',
                                  child: Text('Tersedikit'),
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
                      child: provider.ikanList.isEmpty
                          ? const Center(
                              child: Text('Belum ada data ikan.'),
                            )
                          : ikanTerfilter.isEmpty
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
                                      margin:
                                          const EdgeInsets.symmetric(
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
                                        trailing: PopupMenuButton<String>(
                                          onSelected: (value) {
                                            if (value == 'edit') {
                                              bukaForm(ikan: ikan);
                                            } else if (value == 'hapus') {
                                              hapusIkan(ikan.id!);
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
                                  },
                                ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
