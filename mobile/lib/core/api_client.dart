import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:xml/xml.dart";

class ApiClient {
  ApiClient({String? baseUrl})
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? _defaultBaseUrl(),
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 12)
          )
        );

  final Dio _dio;

  static String _defaultBaseUrl() {
    if (kIsWeb) return "http://localhost:4000/api";
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return "http://10.0.2.2:4000/api";
      default:
        return "http://localhost:4000/api";
    }
  }

  Future<Map<String, dynamic>> getDeprem() async {
    try {
      final res = await _dio.get("/deprem");
      return Map<String, dynamic>.from(res.data as Map);
    } catch (_) {
      final end = DateTime.now();
      final start = end.subtract(const Duration(days: 1));
      final res = await _dio.get(
        "https://deprem.afad.gov.tr/apiv2/event/filter",
        queryParameters: {
          "start": start.toIso8601String().substring(0, 19),
          "end": end.toIso8601String().substring(0, 19),
          "minmag": 0,
          "maxmag": 10,
          "limit": 100,
          "sort": "date",
          "orderby": "desc"
        }
      );

      final list = (res.data as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .map(
            (item) => {
              "id": "${item["eventID"] ?? item["date"]}_${item["latitude"]}_${item["longitude"]}",
              "buyukluk": double.tryParse("${item["magnitude"] ?? 0}") ?? 0,
              "il": (item["province"] ?? item["location"] ?? "Bilinmiyor").toString(),
              "yer": (item["location"] ?? "Bilinmiyor").toString(),
              "enlem": double.tryParse("${item["latitude"] ?? 0}") ?? 0,
              "boylam": double.tryParse("${item["longitude"] ?? 0}") ?? 0,
              "zaman": (item["date"] ?? DateTime.now().toIso8601String()).toString()
            }
          )
          .toList(growable: false);

      return {
        "kaynak": "AFAD-direct",
        "guncellendi": DateTime.now().toIso8601String(),
        "toplam": list.length,
        "liste": list,
        "cache": false
      };
    }
  }

  Future<Map<String, dynamic>> getHava(String sehir) async {
    try {
      final res = await _dio.get("/hava", queryParameters: {"sehir": sehir});
      return Map<String, dynamic>.from(res.data as Map);
    } catch (_) {
      try {
        final res = await _dio.get("https://servis.mgm.gov.tr/web/sondurumlar");
        final rows = (res.data as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList(growable: false);
        final safeCity = sehir.trim().toLowerCase();
        final found = rows.firstWhere(
          (r) => (r["merkez"]?.toString().toLowerCase() ?? "") == safeCity,
          orElse: () => rows.isNotEmpty ? rows.first : <String, dynamic>{}
        );

        return {
          "kaynak": "MGM-direct",
          "sehir": sehir,
          "guncellendi": DateTime.now().toIso8601String(),
          "veri": {
            "sicaklik": double.tryParse("${found["sicaklik"] ?? found["sicaklik2m"] ?? 20}") ?? 20,
            "nem": double.tryParse("${found["nem"] ?? 55}") ?? 55,
            "ruzgar": double.tryParse("${found["ruzgarHiz"] ?? found["ruzgarhiz"] ?? 8}") ?? 8,
            "hadise": (found["hadise"] ?? "Bilinmiyor").toString(),
            "hissedilen": double.tryParse("${found["hissedilen"] ?? found["sicaklik"] ?? 21}") ?? 21
          },
          "cache": false
        };
      } catch (_) {
        return {
          "kaynak": "MGM-fallback",
          "sehir": sehir,
          "guncellendi": DateTime.now().toIso8601String(),
          "veri": {
            "sicaklik": 20,
            "nem": 55,
            "ruzgar": 8,
            "hadise": "Gecici fallback veri",
            "hissedilen": 21
          },
          "cache": false
        };
      }
    }
  }

  Future<Map<String, dynamic>> getAqi() async {
    try {
      final res = await _dio.get("/kalite");
      return Map<String, dynamic>.from(res.data as Map);
    } catch (_) {
      final res = await _dio.get("https://api.ibb.gov.tr/havakalitesi/OpenDataPortalHandler?ServiceType=AirQuality&SubType=CurrentAQI");
      final rows = (res.data as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .map(
            (item) => {
              "istasyon": (item["Istasyon"] ?? item["Station"] ?? "Bilinmiyor").toString(),
              "deger": int.tryParse("${item["AQI"] ?? 0}") ?? 0,
              "kategori": "Dinamik",
              "enlem": double.tryParse("${item["Enlem"] ?? 0}") ?? 0,
              "boylam": double.tryParse("${item["Boylam"] ?? 0}") ?? 0
            }
          )
          .toList(growable: false);

      return {
        "kaynak": "IBB-direct",
        "guncellendi": DateTime.now().toIso8601String(),
        "toplam": rows.length,
        "liste": rows,
        "cache": false
      };
    }
  }

  Future<Map<String, dynamic>> getNamaz(String sehir) async {
    try {
      final res = await _dio.get("/namaz", queryParameters: {"sehir": sehir});
      return Map<String, dynamic>.from(res.data as Map);
    } catch (_) {
      final now = DateTime.now();
      final res = await _dio.get(
        "https://api.aladhan.com/v1/calendarByCity",
        queryParameters: {
          "city": sehir,
          "country": "Turkey",
          "method": 13,
          "month": now.month,
          "year": now.year
        }
      );

      final rows = (res.data["data"] as List<dynamic>? ?? [])
          .take(7)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .map(
            (day) => {
              "tarih": day["date"]?["gregorian"]?["date"],
              "imsak": "${day["timings"]?["Fajr"] ?? ""}".split(" ").first,
              "gunes": "${day["timings"]?["Sunrise"] ?? ""}".split(" ").first,
              "ogle": "${day["timings"]?["Dhuhr"] ?? ""}".split(" ").first,
              "ikindi": "${day["timings"]?["Asr"] ?? ""}".split(" ").first,
              "aksam": "${day["timings"]?["Maghrib"] ?? ""}".split(" ").first,
              "yatsi": "${day["timings"]?["Isha"] ?? ""}".split(" ").first
            }
          )
          .toList(growable: false);

      return {
        "kaynak": "AlAdhan-direct",
        "sehir": sehir,
        "guncellendi": DateTime.now().toIso8601String(),
        "toplam": rows.length,
        "liste": rows,
        "cache": false
      };
    }
  }

  Future<Map<String, dynamic>> getDoviz() async {
    try {
      final res = await _dio.get("/doviz");
      return Map<String, dynamic>.from(res.data as Map);
    } catch (_) {
      final res = await _dio.get("https://www.tcmb.gov.tr/kurlar/today.xml");
      final xml = XmlDocument.parse(res.data.toString());
      final wanted = {"USD", "EUR", "GBP", "CHF", "XAU"};

      final list = xml.findAllElements("Currency").where((e) => wanted.contains(e.getAttribute("Kod"))).map((e) {
        double? parseNum(String? value) {
          if (value == null) return null;
          return double.tryParse(value.replaceAll(",", "."));
        }

        String? findText(String tag) {
          final node = e.findElements(tag);
          return node.isEmpty ? null : node.first.innerText;
        }

        return {
          "kod": e.getAttribute("Kod"),
          "isim": findText("Isim") ?? findText("CurrencyName") ?? e.getAttribute("Kod") ?? "",
          "alis": parseNum(findText("ForexBuying")),
          "satis": parseNum(findText("ForexSelling"))
        };
      }).toList(growable: false);

      return {
        "kaynak": "TCMB-direct",
        "guncellendi": DateTime.now().toIso8601String(),
        "liste": list,
        "cache": false
      };
    }
  }
}
