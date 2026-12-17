
import 'package:material_ui/material_ui.dart';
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

  final TextEditingController pencarianController =
      TextEditingController();

  String kataKunci = '';
  String filterSatuan = 'Semua';

  List<int> _idKolamTerakhir = [];
  bool _sedangMemuatPakan = false;
  bool _perluMuatUlang = false;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;

      await context.read<AppProvider>().loadKolam();

      if (!mounted) return;

      _idKolamTerakhir = _ambilIdKolam(
        context.read<AppProvider>(),
      );

      await muatPakan();
    });
  }

  List<int> _ambilIdKolam(AppProvider provider) {
    return provider.kolamList
        .map((kolam) => kolam.id!)
        .toList()
      ..sort();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final provider = context.watch<AppProvider>();
    final idKolamSekarang = _ambilIdKolam(provider);

    if (_idKolamTerakhir.isNotEmpty &&
        !_samaIdKolam(_idKolamTerakhir, idKolamSekarang)) {
      _idKolamTerakhir = idKolamSekarang;
      Future.microtask(muatPakan);
    } else if (_idKolamTerakhir.isEmpty &&
        idKolamSekarang.isNotEmpty) {
      _idKolamTerakhir = idKolamSekarang;
    }
  }

  bool _samaIdKolam(List<int> a, List<int> b) {
    if (a.length != b.length) return false;

    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }

    return true;
  }

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  Future<void> muatPakan() async {
    if (!mounted) return;

    if (_sedangMemuatPakan) {
      _perluMuatUlang = true;
      return;
    }

    _sedangMemuatPakan = true;

    do {
      _perluMuatUlang = false;

      if (mounted) {
        setState(() {
          loading = true;
          errorMessage = null;
        });
      }

      try {
        final hasil =
            await DatabaseHelper.instance.getAllPakan();

        if (!mounted) return;

        setState(() {
          daftarPakan = hasil;
          loading = false;
        });
      } catch (e) {
        if (!mounted) return;

        setState(() {
          errorMessage = 'Gagal memuat data pakan: $e';
          loading = false;
        });
      }
    } while (mounted && _perluMuatUlang);

    _sedangMemuatPakan = false;
  }

  Future<void> tambahPakan({PakanModel? data}) async {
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

    final jenis = TextEditingController(
      text: data?.jenisPakan ?? '',
    );

    final jumlah = TextEditingController(
      text: data?.jumlah.toString() ?? '',
    );

    final keterangan = TextEditingController(
      text: data?.keterangan ?? '',
    );

    int kolamId = data?.kolamId ?? daftarKolam.first.id!;
    String satuan = data?.satuan ?? 'gram';
    DateTime tanggal = data?.tanggal ?? DateTime.now();

    final formKey = GlobalKey<FormState>();
    var isSaving = false;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (contextDialog, setDialogState) => AlertDialog(
            title: Text(
              data == null
                  ? 'Tambah Pemberian Pakan'
                  : 'Edit Pemberian Pakan',
            ),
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
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Jenis pakan wajib diisi';
                        }
                        return null;
                      },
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
                      validator: (value) {
                        final angka = double.tryParse(
                          (value ?? '').trim().replaceAll(',', '.'),
                        );

                        if (angka == null ||
                            !angka.isFinite ||
                            angka <= 0) {
                          return 'Masukkan jumlah yang benar';
                        }

                        return null;
                      },
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: satuan,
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
                      onChanged: isSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setDialogState(() => satuan = value);
                              }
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
                      title: const Text('Tanggal pemberian'),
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
                        if (!formKey.currentState!.validate()) {
                          return;
                        }

                        setDialogState(() => isSaving = true);

                        final pakan = PakanModel(
                          id: data?.id,
                          kolamId: kolamId,
                          jenisPakan: jenis.text.trim(),
                          jumlah: double.parse(
                            jumlah.text.trim().replaceAll(',', '.'),
                          ),
                          satuan: satuan,
                          tanggal: tanggal,
                          keterangan: keterangan.text.trim(),
                        );

                        try {
                          if (data == null) {
                            await DatabaseHelper.instance
                                .insertPakan(pakan);
                          } else {
                            await DatabaseHelper.instance
                                .updatePakan(pakan);
                          }

                          if (!mounted || !dialogContext.mounted) {
                            return;
                          }

                          Navigator.pop(dialogContext);
                          await muatPakan();
                        } catch (e) {
                          if (!dialogContext.mounted) return;

                          setDialogState(() => isSaving = false);

                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Gagal menyimpan data pakan: $e',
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
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      );
    } finally {
      jenis.dispose();
      jumlah.dispose();
      keterangan.dispose();
    }
  }

  Future<void> hapusPakan(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Catatan Pakan?'),
        content: const Text(
          'Catatan pakan yang dihapus tidak dapat dikembalikan.',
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
      await DatabaseHelper.instance.deletePakan(id);

      if (!mounted) return;

      await muatPakan();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus data pakan: $e'),
        ),
      );
    }
  }

  String namaKolam(int id, AppProvider provider) {
    final hasil = provider.kolamList.where(
      (kolam) => kolam.id == id,
    );

    return hasil.isEmpty
        ? 'Kolam tidak ditemukan'
        : hasil.first.nama;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    final pakanTerfilter = daftarPakan.where((pakan) {
      final jenis = pakan.jenisPakan.toLowerCase();

      final kolam =
          namaKolam(pakan.kolamId, provider).toLowerCase();

      final kata = kataKunci.toLowerCase();

      final cocokPencarian =
          jenis.contains(kata) || kolam.contains(kata);

      final cocokSatuan = filterSatuan == 'Semua' ||
          pakan.satuan == filterSatuan;

      return cocokPencarian && cocokSatuan;
    }).toList();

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
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: muatPakan,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                      child: TextField(
                        controller: pencarianController,
                        onChanged: (value) {
                          setState(() {
                            kataKunci = value.trim();
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari jenis pakan atau kolam...',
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
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          const Text('Filter satuan:'),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButton<String>(
                              value: filterSatuan,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(
                                  value: 'Semua',
                                  child: Text('Semua'),
                                ),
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
                                  setState(() {
                                    filterSatuan = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: daftarPakan.isEmpty
                          ? const Center(
                              child: Text('Belum ada catatan pakan.'),
                            )
                          : pakanTerfilter.isEmpty
                              ? const Center(
                                  child: Text('Data pakan tidak ditemukan.'),
                                )
                              : ListView.builder(
                                  itemCount: pakanTerfilter.length,
                                  itemBuilder: (context, index) {
                                    final pakan = pakanTerfilter[index];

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
                                          'Tanggal: '
                                          '${pakan.tanggal.day}/'
                                          '${pakan.tanggal.month}/'
                                          '${pakan.tanggal.year}',
                                        ),
                                        isThreeLine: true,
                                        trailing: PopupMenuButton<String>(
                                          onSelected: (value) {
                                            if (value == 'edit') {
                                              tambahPakan(data: pakan);
                                            } else if (value == 'hapus') {
                                              hapusPakan(pakan.id!);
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
        onPressed: () => tambahPakan(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
