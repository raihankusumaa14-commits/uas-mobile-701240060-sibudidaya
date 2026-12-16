class KualitasAirModel {
  final int? id;
  final int kolamId;
  final double suhu;
  final double ph;
  final DateTime tanggal;
  final String keterangan;

  KualitasAirModel({
    this.id,
    required this.kolamId,
    required this.suhu,
    required this.ph,
    required this.tanggal,
    this.keterangan = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kolam_id': kolamId,
      'suhu': suhu,
      'ph': ph,
      'tanggal': tanggal.toIso8601String(),
      'keterangan': keterangan,
    };
  }

  factory KualitasAirModel.fromMap(Map<String, dynamic> map) {
    return KualitasAirModel(
      id: map['id'] as int?,
      kolamId: map['kolam_id'] as int,
      suhu: (map['suhu'] as num).toDouble(),
      ph: (map['ph'] as num).toDouble(),
      tanggal: DateTime.parse(map['tanggal'] as String),
      keterangan: map['keterangan'] as String? ?? '',
    );
  }
}
