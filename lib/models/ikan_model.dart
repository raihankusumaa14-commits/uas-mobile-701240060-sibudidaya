class IkanModel {
  final int? id;
  final int kolamId;
  final String namaIkan;
  final int jumlah;
  final DateTime tanggalTebar;
  final String keterangan;

  IkanModel({
    this.id,
    required this.kolamId,
    required this.namaIkan,
    required this.jumlah,
    required this.tanggalTebar,
    this.keterangan = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kolam_id': kolamId,
      'nama_ikan': namaIkan,
      'jumlah': jumlah,
      'tanggal_tebar': tanggalTebar.toIso8601String(),
      'keterangan': keterangan,
    };
  }

  factory IkanModel.fromMap(Map<String, dynamic> map) {
    return IkanModel(
      id: map['id'] as int?,
      kolamId: map['kolam_id'] as int,
      namaIkan: map['nama_ikan'] as String,
      jumlah: map['jumlah'] as int,
      tanggalTebar: DateTime.parse(map['tanggal_tebar'] as String),
      keterangan: map['keterangan'] as String? ?? '',
    );
  }
}
