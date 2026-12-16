class KolamModel {
  final int? id;
  final String nama;
  final double panjang;
  final double lebar;
  final double kedalaman;
  final DateTime createdAt;

  KolamModel({
    this.id,
    required this.nama,
    required this.panjang,
    required this.lebar,
    required this.kedalaman,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  double get volumeM3 => panjang * lebar * kedalaman;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'panjang': panjang,
      'lebar': lebar,
      'kedalaman': kedalaman,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory KolamModel.fromMap(Map<String, dynamic> map) {
    return KolamModel(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      panjang: (map['panjang'] as num).toDouble(),
      lebar: (map['lebar'] as num).toDouble(),
      kedalaman: (map['kedalaman'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

