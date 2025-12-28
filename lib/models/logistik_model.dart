class LogistikModel {
  String nama;
  int jumlah;
  String satuan; // 🔥 BARU
  String kategori;
  String lokasi;
  String tanggal;
  String keterangan;

  LogistikModel({
    required this.nama,
    required this.jumlah,
    required this.satuan,
    required this.kategori,
    required this.lokasi,
    required this.tanggal,
    required this.keterangan,
  });
}
