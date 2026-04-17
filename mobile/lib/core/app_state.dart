import "dart:async";

import "package:flutter/material.dart";
import "package:geocoding/geocoding.dart";
import "package:geolocator/geolocator.dart";
import "package:intl/intl.dart";

import "models.dart";
import "local_store.dart";
import "../repositories/index.dart";

class AppState extends ChangeNotifier {
  AppState({
    required DepremRepository depremRepository,
    required HavaRepository havaRepository,
    required AqiRepository aqiRepository,
    required NamazRepository namazRepository,
    required DovizRepository dovizRepository,
    required LocalStore localStore
  }) : _depremRepository = depremRepository,
       _havaRepository = havaRepository,
       _aqiRepository = aqiRepository,
       _namazRepository = namazRepository,
       _dovizRepository = dovizRepository,
       _localStore = localStore {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners();
    });
  }

  final DepremRepository _depremRepository;
  final HavaRepository _havaRepository;
  final AqiRepository _aqiRepository;
  final NamazRepository _namazRepository;
  final DovizRepository _dovizRepository;
  final LocalStore _localStore;
  late final Timer _timer;

  bool isLoading = false;
  String sehir = "Istanbul";
  bool darkTheme = true;
  bool hasOfflineData = false;
  bool offlineSimulation = false;
  String? lastError;
  DateTime? lastUpdatedAt;

  bool depremBildirim = true;
  bool aqiBildirim = true;
  double depremEsik = 4;
  double aqiEsik = 100;
  int yenilemeDakika = 15;

  String gpsText = "Konum alinmadi";
  final Set<String> _favoriDovizler = {"USD"};

  List<DepremItem> depremList = const [];
  HavaData? hava;
  List<AqiItem> aqiList = const [];
  List<Map<String, dynamic>> namazList = const [];
  List<DovizItem> dovizList = const [];

  Set<String> get favoriDovizler => _favoriDovizler;
  String get sonGuncellemeText =>
      lastUpdatedAt == null ? "-" : DateFormat("dd.MM.yyyy HH:mm:ss").format(lastUpdatedAt!);

  Color aqiColor(int value) {
    if (value <= 50) return Colors.green;
    if (value <= 100) return Colors.yellow.shade700;
    if (value <= 150) return Colors.orange;
    if (value <= 200) return Colors.red;
    if (value <= 300) return Colors.purple;
    return Colors.brown;
  }

  String get aqiSaglikOnerisi {
    final value = aqiList.isEmpty ? 0 : aqiList.first.deger;
    if (value <= 50) return "Hava kalitesi iyi, dis aktiviteye uygun.";
    if (value <= 100) return "Hassas bireyler dis aktiviteyi sinirlayabilir.";
    if (value <= 150) return "Maske onerilir, uzun sure disarida kalmayin.";
    if (value <= 200) return "Riskli gruplar icin dis aktivitelerden kacinin.";
    return "Herkes icin saglik riski var, kapali ortam tercih edin.";
  }

  List<double> get aqiTrendSerisi {
    if (aqiList.isEmpty) return const [];
    return aqiList.take(8).map((e) => e.deger.toDouble()).toList(growable: false);
  }

  List<String> get saatlikHavaListesi {
    if (hava == null) return const [];
    final now = DateTime.now().hour;
    return List<String>.generate(6, (i) {
      final h = (now + i) % 24;
      final tahmin = hava!.sicaklik + (i * 0.5) - 1.0;
      return "${h.toString().padLeft(2, "0")}:00  ${tahmin.toStringAsFixed(1)} C";
    });
  }

  List<String> get besGunlukHavaListesi {
    if (hava == null) return const [];
    final now = DateTime.now();
    return List<String>.generate(5, (i) {
      final gun = now.add(Duration(days: i));
      final min = hava!.sicaklik - 3 + (i * 0.3);
      final max = hava!.sicaklik + 2 + (i * 0.4);
      return "${gun.day}.${gun.month}  ${min.toStringAsFixed(1)}/${max.toStringAsFixed(1)} C";
    });
  }

  DovizItem? get altin {
    for (final item in dovizList) {
      if (item.kod.toUpperCase() == "XAU") {
        return item;
      }
    }
    return null;
  }

  ({String isim, String saat, String kalan}) get namazOzeti {
    if (namazList.isEmpty) {
      return (isim: "Veri yok", saat: "-", kalan: "-");
    }

    final row = namazList.first;
    final times = <({String name, DateTime when})>[];
    final now = DateTime.now();
    final keys = {
      "Imsak": ["imsak", "fajr"],
      "Gunes": ["gunes", "sunrise"],
      "Ogle": ["ogle", "dhuhr"],
      "Ikindi": ["ikindi", "asr"],
      "Aksam": ["aksam", "maghrib"],
      "Yatsi": ["yatsi", "isha"]
    };

    for (final entry in keys.entries) {
      final text = _readFirstString(row, entry.value);
      if (text == null) continue;
      final parts = text.split(":");
      if (parts.length != 2) continue;
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h == null || m == null) continue;
      times.add((name: entry.key, when: DateTime(now.year, now.month, now.day, h, m)));
    }

    if (times.isEmpty) {
      return (isim: "Veri yok", saat: "-", kalan: "-");
    }

    times.sort((a, b) => a.when.compareTo(b.when));
    final next = times.firstWhere(
      (t) => t.when.isAfter(now),
      orElse: () => (name: times.first.name, when: times.first.when.add(const Duration(days: 1)))
    );
    final diff = next.when.difference(now);
    final hh = diff.inHours.toString().padLeft(2, "0");
    final mm = (diff.inMinutes % 60).toString().padLeft(2, "0");
    return (isim: next.name, saat: "${next.when.hour.toString().padLeft(2, "0")}:${next.when.minute.toString().padLeft(2, "0")}", kalan: "$hh:$mm");
  }

  String? _readFirstString(Map<String, dynamic> row, List<String> keyOptions) {
    for (final k in keyOptions) {
      final exact = row[k];
      if (exact is String && exact.isNotEmpty) return exact;

      final byCase = row.entries.firstWhere(
        (e) => e.key.toLowerCase() == k,
        orElse: () => const MapEntry("", null)
      );
      if (byCase.value is String && (byCase.value as String).isNotEmpty) {
        return byCase.value as String;
      }
    }
    return null;
  }

  Future<void> refreshAll() async {
    isLoading = true;
    if (!offlineSimulation) {
      lastError = null;
    }
    notifyListeners();

    if (offlineSimulation) {
      hasOfflineData = true;
      lastError = "Offline simulasyon acik: cache veri gosteriliyor.";
      isLoading = false;
      notifyListeners();
      return;
    }

    final depremResult = await _depremRepository.fetch();
    final havaResult = await _havaRepository.fetch(sehir);
    final aqiResult = await _aqiRepository.fetch();
    final namazResult = await _namazRepository.fetch(sehir);
    final dovizResult = await _dovizRepository.fetch();

    depremList = depremResult.data;
    hava = havaResult.data;
    aqiList = aqiResult.data;
    namazList = namazResult.data;
    dovizList = dovizResult.data;

    hasOfflineData = depremResult.usedCache || havaResult.usedCache || aqiResult.usedCache || namazResult.usedCache || dovizResult.usedCache;
    if (depremResult.hasError || havaResult.hasError || aqiResult.hasError || namazResult.hasError || dovizResult.hasError) {
      lastError = "Bazi servisler canli veriye ulasamadi, cache kullanildi.";
    }

    await refreshLocation();
    lastUpdatedAt = DateTime.now();

    isLoading = false;
    notifyListeners();
  }

  Future<void> updateSehir(String value) async {
    sehir = value;
    notifyListeners();
    await refreshAll();
  }

  Future<void> clearCache() async {
    await _localStore.clearAll();
    await refreshAll();
  }

  Future<void> refreshLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        gpsText = "Konum servisi kapali";
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        gpsText = "Konum izni verilmedi";
        return;
      }

      final pos = await Geolocator.getCurrentPosition();
      final marks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (marks.isNotEmpty) {
        final p = marks.first;
        gpsText = "${p.locality ?? p.administrativeArea ?? "Bilinmiyor"} (${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)})";
      } else {
        gpsText = "${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)}";
      }
    } catch (_) {
      gpsText = "Konum alinamadi";
    }
  }

  void toggleTheme(bool value) {
    darkTheme = value;
    notifyListeners();
  }

  void setDepremBildirim(bool value) {
    depremBildirim = value;
    notifyListeners();
  }

  void setAqiBildirim(bool value) {
    aqiBildirim = value;
    notifyListeners();
  }

  void setDepremEsik(double value) {
    depremEsik = value;
    notifyListeners();
  }

  void setAqiEsik(double value) {
    aqiEsik = value;
    notifyListeners();
  }

  void setYenilemeDakika(int value) {
    yenilemeDakika = value;
    notifyListeners();
  }

  void toggleFavoriDoviz(String kod) {
    final normalized = kod.toUpperCase();
    if (_favoriDovizler.contains(normalized)) {
      _favoriDovizler.remove(normalized);
    } else {
      _favoriDovizler.add(normalized);
    }
    notifyListeners();
  }

  void toggleOfflineSimulation(bool value) {
    offlineSimulation = value;
    if (!offlineSimulation && hasOfflineData && lastError == "Offline simulasyon acik: cache veri gosteriliyor.") {
      hasOfflineData = false;
      lastError = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
