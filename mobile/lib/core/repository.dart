import "models.dart";
import "api_client.dart";
import "local_store.dart";

class FetchEnvelope<T> {
  const FetchEnvelope({
    required this.data,
    required this.usedCache,
    required this.hasError
  });

  final T data;
  final bool usedCache;
  final bool hasError;
}

class GuvenliRepository {
  GuvenliRepository(this._api, this._store);

  final ApiClient _api;
  final LocalStore _store;

  Future<FetchEnvelope<List<DepremItem>>> deprem() async {
    const key = "deprem";
    try {
      final remote = await _api.getDeprem();
      await _store.writeJson(key, remote);
      final list = (remote["liste"] as List<dynamic>? ?? [])
          .map((e) => DepremItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return FetchEnvelope(data: list, usedCache: false, hasError: false);
    } catch (_) {
      final cached = _store.readJson(key);
      final list = (cached?["liste"] as List<dynamic>? ?? [])
          .map((e) => DepremItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return FetchEnvelope(data: list, usedCache: cached != null, hasError: true);
    }
  }

  Future<FetchEnvelope<HavaData?>> hava(String sehir) async {
    final key = "hava_$sehir";
    try {
      final remote = await _api.getHava(sehir);
      await _store.writeJson(key, remote);
      final map = remote["veri"] as Map<String, dynamic>?;
      return FetchEnvelope(
        data: map == null ? null : HavaData.fromJson(map),
        usedCache: false,
        hasError: false
      );
    } catch (_) {
      final cached = _store.readJson(key);
      final map = cached?["veri"] as Map<String, dynamic>?;
      return FetchEnvelope(
        data: map == null ? null : HavaData.fromJson(map),
        usedCache: cached != null,
        hasError: true
      );
    }
  }

  Future<FetchEnvelope<List<AqiItem>>> aqi() async {
    const key = "aqi";
    try {
      final remote = await _api.getAqi();
      await _store.writeJson(key, remote);
      final list = (remote["liste"] as List<dynamic>? ?? [])
          .map((e) => AqiItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return FetchEnvelope(data: list, usedCache: false, hasError: false);
    } catch (_) {
      final cached = _store.readJson(key);
      final list = (cached?["liste"] as List<dynamic>? ?? [])
          .map((e) => AqiItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return FetchEnvelope(data: list, usedCache: cached != null, hasError: true);
    }
  }

  Future<FetchEnvelope<List<Map<String, dynamic>>>> namaz(String sehir) async {
    final key = "namaz_$sehir";
    try {
      final remote = await _api.getNamaz(sehir);
      await _store.writeJson(key, remote);
      final list = (remote["liste"] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return FetchEnvelope(data: list, usedCache: false, hasError: false);
    } catch (_) {
      final cached = _store.readJson(key);
      final list = (cached?["liste"] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return FetchEnvelope(data: list, usedCache: cached != null, hasError: true);
    }
  }

  Future<FetchEnvelope<List<DovizItem>>> doviz() async {
    const key = "doviz";
    try {
      final remote = await _api.getDoviz();
      await _store.writeJson(key, remote);
      final list = (remote["liste"] as List<dynamic>? ?? [])
          .map((e) => DovizItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return FetchEnvelope(data: list, usedCache: false, hasError: false);
    } catch (_) {
      final cached = _store.readJson(key);
      final list = (cached?["liste"] as List<dynamic>? ?? [])
          .map((e) => DovizItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return FetchEnvelope(data: list, usedCache: cached != null, hasError: true);
    }
  }

  Future<void> clearCache() => _store.clearAll();
}
