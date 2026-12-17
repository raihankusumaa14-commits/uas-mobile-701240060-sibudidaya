
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kualitas_air_model.dart';
import '../services/database_helper.dart';
import '../providers/app_provider.dart';

class KualitasAirScreen extends StatefulWidget {
  const KualitasAirScreen({super.key});

  @override
  State<KualitasAirScreen> createState() =>
      _KualitasAirScreenState();
}

class _KualitasAirScreenState extends State<KualitasAirScreen> {
  List<KualitasAirModel> kualitasList = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final kualitas =
          await DatabaseHelper.instance.getAllKualitasAir();

      if (!mounted) return;

      setState(() {
        kualitasList = kualitas;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Gagal memuat kualitas air: $e';
        isLoading = false;
      });
    }
  }

  Future<void> showForm({KualitasAirModel? data}) async {
    final kolamList = context.read<AppProvider>().kolamList;

    if (kolamList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan kolam terlebih dahulu.'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();

    final suhuController = TextEditingController(
      text: data?.suhu.toString() ?? '',
    );

    final phController = TextEditingController(
      text: data?.ph.toString() ?? '',
    );

    final keteranganController = TextEditingController(
      text: data?.keterangan ?? '',
    );

    int? selectedKolamId =
        data?.kolamId ?? kolamList.first.id;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                data == null
                    ? 'Tambah Data Kualitas Air'
                    : 'Edit Kualitas Air',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        value: selectedKolamId,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Kolam',
                        ),
                        items: kolamList.map((kolam) {
                          return DropdownMenuItem<int>(
                            value: kolam.id,
                            child: Text(kolam.nama),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedKolamId = value;
                          });
                        },
                      ),
                      TextFormField(
                        controller: suhuController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Suhu Air (°C)',
                        ),
                        validator: (value) {
                          final suhu = double.tryParse(
                            (value ?? '').replaceAll(',', '.'),
                          );

                          if (suhu == null ||
                              !suhu.isFinite ||
                              suhu < 0) {
                            return 'Masukkan suhu valid (minimal 0°C)';
                          }

                          return null;
                        },
                      ),
                      TextFormField(
                        controller: phController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'pH Air',
                        ),
                        validator: (value) {
                          final ph = double.tryParse(
                            (value ?? '').replaceAll(',', '.'),
                          );

                          if (ph == null ||
                              !ph.isFinite ||
                              ph < 0 ||
                              ph > 14) {
                            return 'Masukkan pH antara 0–14';
                          }

                          return null;
                        },
                      ),
                      TextFormField(
                        controller: keteranganController,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan',
                        ),
                        maxLines: 2,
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
                    if (!formKey.currentState!.validate() ||
                        selectedKolamId == null) {
                      return;
                    }

                    final kualitas = KualitasAirModel(
                      id: data?.id,
                      kolamId: selectedKolamId!,
                      suhu: double.parse(
                        suhuController.text.replaceAll(',', '.'),
                      ),
                      ph: double.parse(
                        phController.text.replaceAll(',', '.'),
                      ),
                      tanggal: DateTime.now(),
                      keterangan: keteranganController.text.trim(),
                    );

                    try {
                      if (data == null) {
                        await DatabaseHelper.instance
                            .insertKualitasAir(kualitas);
                      } else {
                        await DatabaseHelper.instance
                            .updateKualitasAir(kualitas);
                      }

                      if (!dialogContext.mounted) return;

                      Navigator.pop(dialogContext);
                      await loadData();
                    } catch (e) {
                      if (!dialogContext.mounted) return;

                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(
                          content: Text('Gagal menyimpan data: $e'),
                        ),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    suhuController.dispose();
    phController.dispose();
    keteranganController.dispose();
  }

  Future<void> deleteData(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data Kualitas Air?'),
        content: const Text(
          'Data yang dihapus tidak dapat dikembalikan.',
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

    await DatabaseHelper.instance.deleteKualitasAir(id);
    await loadData();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final kolamList = provider.kolamList;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Kualitas Air'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(errorMessage!),
                      ElevatedButton(
                        onPressed: loadData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : kualitasList.isEmpty
                  ? const Center(
                      child: Text('Belum ada data kualitas air.'),
                    )
                  : ListView.builder(
                      itemCount: kualitasList.length,
                      itemBuilder: (context, index) {
                        final data = kualitasList[index];

                        final hasil = kolamList.where(
                          (k) => k.id == data.kolamId,
                        );

                        final nama = hasil.isEmpty
                            ? 'Kolam tidak ditemukan'
                            : hasil.first.nama;

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            title: Text(nama),
                            subtitle: Text(
                              'Suhu: ${data.suhu} °C\n'
                              'pH: ${data.ph}\n'
                              'Tanggal: '
                              '${data.tanggal.toString().split(' ')[0]}\n'
                              '${data.keterangan}',
                            ),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  showForm(data: data);
                                } else if (value == 'hapus') {
                                  deleteData(data.id!);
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
