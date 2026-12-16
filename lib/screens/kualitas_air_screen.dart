
import 'package:flutter/material.dart';
import '../models/kolam_model.dart';
import '../models/kualitas_air_model.dart';
import '../services/database_helper.dart';

class KualitasAirScreen extends StatefulWidget {
  const KualitasAirScreen({super.key});

  @override
  State<KualitasAirScreen> createState() => _KualitasAirScreenState();
}

class _KualitasAirScreenState extends State<KualitasAirScreen> {
  List<KolamModel> kolamList = [];
  List<KualitasAirModel> kualitasList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final kolam = await DatabaseHelper.instance.getAllKolam();
    final kualitas =
        await DatabaseHelper.instance.getAllKualitasAir();

    if (!mounted) return;

    setState(() {
      kolamList = kolam;
      kualitasList = kualitas;
      isLoading = false;
    });
  }

  Future<void> showForm({KualitasAirModel? data}) async {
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
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Suhu Air (°C)',
                        ),
                        validator: (value) {
                          if (value == null ||
                              double.tryParse(value) == null) {
                            return 'Masukkan suhu yang valid';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: phController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'pH Air',
                        ),
                        validator: (value) {
                          final ph = double.tryParse(value ?? '');
                          if (ph == null || ph < 0 || ph > 14) {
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
                      suhu: double.parse(suhuController.text),
                      ph: double.parse(phController.text),
                      tanggal: DateTime.now(),
                      keterangan: keteranganController.text,
                    );

                    if (data == null) {
                      await DatabaseHelper.instance
                          .insertKualitasAir(kualitas);
                    } else {
                      await DatabaseHelper.instance
                          .updateKualitasAir(kualitas);
                    }

                    if (!mounted) return;
                    Navigator.pop(dialogContext);
                    await loadData();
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
    await DatabaseHelper.instance.deleteKualitasAir(id);
    await loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Kualitas Air'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : kualitasList.isEmpty
              ? const Center(
                  child: Text('Belum ada data kualitas air.'),
                )
              : ListView.builder(
                  itemCount: kualitasList.length,
                  itemBuilder: (context, index) {
                    final data = kualitasList[index];
                    final kolam = kolamList.firstWhere(
                      (k) => k.id == data.kolamId,
                      orElse: () => KolamModel(
                        nama: 'Kolam tidak ditemukan',
                        panjang: 0,
                        lebar: 0,
                        kedalaman: 0,
                      ),
                    );

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        title: Text(kolam.nama),
                        subtitle: Text(
                          'Suhu: ${data.suhu} °C\n'
                          'pH: ${data.ph}\n'
                          'Tanggal: ${data.tanggal.toString().split(' ')[0]}\n'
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

