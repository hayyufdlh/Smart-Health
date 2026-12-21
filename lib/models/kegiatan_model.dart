
class Kegiatan {
  final int? id;
  final String namaKegiatan;
  final String jenisKegiatan;
  final String lokasi;
  final String penanggungJawab;
  final String tanggal;
  final String waktu;
  final String? keterangan;

  Kegiatan({
    this.id,
    required this.namaKegiatan,
    required this.jenisKegiatan,
    required this.lokasi,
    required this.penanggungJawab,
    required this.tanggal,
    required this.waktu,
    this.keterangan,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_kegiatan': namaKegiatan,
      'jenis_kegiatan': jenisKegiatan,
      'lokasi': lokasi,
      'penanggung_jawab': penanggungJawab,
      'tanggal': tanggal,
      'waktu': waktu,
      'keterangan': keterangan,
    };
  }

  factory Kegiatan.fromMap(Map<String, dynamic> map) {
    return Kegiatan(
      id: map['id'] as int?,
      namaKegiatan: map['nama_kegiatan'] as String,
      jenisKegiatan: map['jenis_kegiatan'] as String,
      lokasi: map['lokasi'] as String,
      penanggungJawab: map['penanggung_jawab'] as String,
      tanggal: map['tanggal'] as String,
      waktu: map['waktu'] as String,
      keterangan: map['keterangan'] as String?,
    );
  }
}
