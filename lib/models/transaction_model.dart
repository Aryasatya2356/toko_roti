class Kue {
  int? id;
  String nama;
  int harga;

  Kue({
    this.id,
    required this.nama,
    required this.harga
});

  Map<String, dynamic> toMap(){
    final map = <String, dynamic> {
      'nama': nama,
      'harga': harga,
    };
    if (id != null)  map['id'] = id;
    return map;
  }

  factory Kue.fromMap(Map<String, dynamic> map) {
    return Kue(
        id: map['id'] as int?,
        nama: map['nama'] as String,
        harga: map['harga'] as int,
    );
  }
}