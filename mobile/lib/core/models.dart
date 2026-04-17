class DepremItem {
  const DepremItem({
    required this.id,
    required this.buyukluk,
    required this.il,
    required this.yer,
    required this.enlem,
    required this.boylam,
    required this.zaman
  });

  final String id;
  final double buyukluk;
  final String il;
  final String yer;
  final double enlem;
  final double boylam;
  final String zaman;

  factory DepremItem.fromJson(Map<String, dynamic> json) => DepremItem(
    id: (json["id"] ?? "").toString(),
    buyukluk: (json["buyukluk"] as num?)?.toDouble() ?? 0,
    il: (json["il"] ?? "").toString(),
    yer: (json["yer"] ?? "").toString(),
    enlem: (json["enlem"] as num?)?.toDouble() ?? 0,
    boylam: (json["boylam"] as num?)?.toDouble() ?? 0,
    zaman: (json["zaman"] ?? "").toString()
  );
}

class HavaData {
  const HavaData({
    required this.sicaklik,
    required this.nem,
    required this.ruzgar,
    required this.hadise,
    required this.hissedilen
  });

  final double sicaklik;
  final double nem;
  final double ruzgar;
  final String hadise;
  final double hissedilen;

  factory HavaData.fromJson(Map<String, dynamic> json) => HavaData(
    sicaklik: (json["sicaklik"] as num?)?.toDouble() ?? 0,
    nem: (json["nem"] as num?)?.toDouble() ?? 0,
    ruzgar: (json["ruzgar"] as num?)?.toDouble() ?? 0,
    hadise: (json["hadise"] ?? "").toString(),
    hissedilen: (json["hissedilen"] as num?)?.toDouble() ?? 0
  );
}

class AqiItem {
  const AqiItem({
    required this.istasyon,
    required this.deger,
    required this.kategori,
    required this.enlem,
    required this.boylam
  });

  final String istasyon;
  final int deger;
  final String kategori;
  final double enlem;
  final double boylam;

  factory AqiItem.fromJson(Map<String, dynamic> json) => AqiItem(
    istasyon: (json["istasyon"] ?? "").toString(),
    deger: (json["deger"] as num?)?.toInt() ?? 0,
    kategori: (json["kategori"] ?? "").toString(),
    enlem: (json["enlem"] as num?)?.toDouble() ?? 0,
    boylam: (json["boylam"] as num?)?.toDouble() ?? 0
  );
}

class DovizItem {
  const DovizItem({
    required this.kod,
    required this.isim,
    required this.alis,
    required this.satis
  });

  final String kod;
  final String isim;
  final double? alis;
  final double? satis;

  factory DovizItem.fromJson(Map<String, dynamic> json) => DovizItem(
    kod: (json["kod"] ?? "").toString(),
    isim: (json["isim"] ?? "").toString(),
    alis: (json["alis"] as num?)?.toDouble(),
    satis: (json["satis"] as num?)?.toDouble()
  );
}
