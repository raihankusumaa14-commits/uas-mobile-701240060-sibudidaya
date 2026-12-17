
import 'package:flutter_test/flutter_test.dart';
import 'package:sibudidaya/models/ikan_model.dart';

void main() {
  group('IkanModel', () {
    test('Mengubah objek menjadi Map', () {
      final ikan = IkanModel(
        id: 1,
        kolamId: 2,
        namaIkan: 'Lele',
        jumlah: 500,
        tanggalTebar: DateTime(2026, 12, 17),
        keterangan: 'Bibit sehat',
      );

      final hasil = ikan.toMap();

      expect(hasil['id'], 1);
      expect(hasil['kolam_id'], 2);
      expect(hasil['nama_ikan'], 'Lele');
      expect(hasil['jumlah'], 500);
      expect(
        hasil['tanggal_tebar'],
        '2026-12-17T00:00:00.000',
      );
      expect(hasil['keterangan'], 'Bibit sehat');
    });

    test('Mengubah Map kembali menjadi objek', () {
      final data = {
        'id': 1,
        'kolam_id': 2,
        'nama_ikan': 'Lele',
        'jumlah': 500,
        'tanggal_tebar': '2026-12-17T00:00:00.000',
        'keterangan': 'Bibit sehat',
      };

      final ikan = IkanModel.fromMap(data);

      expect(ikan.id, 1);
      expect(ikan.kolamId, 2);
      expect(ikan.namaIkan, 'Lele');
      expect(ikan.jumlah, 500);
      expect(ikan.tanggalTebar, DateTime(2026, 12, 17));
      expect(ikan.keterangan, 'Bibit sehat');
    });
  });
}
