class Transaksi {
  int? id;
  String namaPembeli;
  String item; //contoh : "Roti coklat x2"
  int total;
  String status; //menunggu, diterima, dikirim
  String? latitude;
  String? longitude;

  Transaksi({
    this.id,
    required this.namaPembeli,
    required this.item,
    required this.total,
    this.status = 'menunggu',
    this.latitude,
    this.longitude,
});

  Map<String, dynamic> toMap(){
    final map = <String, dynamic>{
      'nama_pembeli': namaPembeli,
      'item' : item,
      'total' : total,
      'status' : status,
      'latitude' : latitude,
      'longitude' : longitude,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Transaksi.fromMap(Map<String, dynamic> map){
    return Transaksi(
        id: map['id'] as int?,
        namaPembeli: map['nama_Pembeli'] as String,
        item: map['item'] as String,
        total: map['total'] as int,
        status: map['status'] as String,
        latitude: map['latitude'] as String?,
        longitude: map['longitude'] as String?,
    );
  }
}