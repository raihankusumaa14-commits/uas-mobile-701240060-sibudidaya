class PakanModel {
  final int? id;
  final int kolamId;
  final String jenisPakan;
  final double jumlah;
  final String satuan;
  final DateTime tanggal;
  final String keterangan;

  PakanModel({
    this.id,
    required this.kolamId,
    required this.jenisPakan,
    required this.jumlah,
    required this.satuan,
    required this.tanggal,
    this.keterangan = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kolam_id': kolamId,
      'jenis_pakan': jenisPakan,
      'jumlah': jumlah,
      'satuan': satuan,
      'tanggal': tanggal.toIso8601String(),
      'keterangan': keterangan,
    };
  }

  factory PakanModel.fromMap(Map<String, dynamic> map) {
    return PakanModel(
      id: map['id'] as int?,
      kolamId: map['kolam_id'] as int,
      jenisPakan: map['jenis_pakan'] as String,
      jumlah: (map['jumlah'] as num).toDouble(),
      satuan: map['satuan'] as String,
      tanggal: DateTime.parse(map['tanggal'] as String),
      keterangan: map['keterangan'] as String? ?? '',
    );
  }
}
