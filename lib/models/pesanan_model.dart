class Pesanan {
  final String id;
  final String nama;
  final String hp;
  final String asal;
  final String tujuan;
  final DateTime tanggalBerangkat;
  final int jumlahPenumpang;
  final List<int> nomorKursi;
  final DateTime tanggalPesan;

  Pesanan({
    required this.id,
    required this.nama,
    required this.hp,
    required this.asal,
    required this.tujuan,
    required this.tanggalBerangkat,
    required this.jumlahPenumpang,
    required this.nomorKursi,
    required this.tanggalPesan,
  });

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'hp': hp,
      'asal': asal,
      'tujuan': tujuan,
      'tanggalBerangkat': tanggalBerangkat,
      'jumlahPenumpang': jumlahPenumpang,
      'nomorKursi': nomorKursi,
      'tanggalPesan': tanggalPesan,
    };
  }
}