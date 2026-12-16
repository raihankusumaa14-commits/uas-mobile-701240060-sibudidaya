class PertumbuhanModel {
  final int? id;
  final int ikanId;
  final double berat;
  final double panjang;
  final DateTime tanggal;
  final String keterangan;

  PertumbuhanModel({
    this.id,
    required this.ikanId,
    required this.berat,
    required this.panjang,
    required this.tanggal,
    this.keterangan = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ikan_id': ikanId,
      'berat': berat,
      'panjang': panjang,
      'tanggal': tanggal.toIso8601String(),
      'keterangan': keterangan,
    };
  }

  factory PertumbuhanModel.fromMap(Map<String, dynamic> map) {
    return PertumbuhanModel(
      id: map['id'] as int?,
      ikanId: map['ikan_id'] as int,
      berat: (map['berat'] as num).toDouble(),
      panjang: (map['panjang'] as num).toDouble(),
      tanggal: DateTime.parse(map['tanggal'] as String),
      keterangan: map['keterangan'] as String? ?? '',
    );
  }
}
