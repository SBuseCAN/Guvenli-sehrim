import "../core/api_client.dart";
import "../core/local_store.dart";
import "fetch_envelope.dart";

class NamazRepository {
  NamazRepository(this._api, this._store);

  final ApiClient _api;
  final LocalStore _store;

  Future<FetchEnvelope<List<Map<String, dynamic>>>> fetch(String sehir) async {
    final key = "namaz_$sehir";
    try {
      final remote = await _api.getNamaz(sehir);
      await _store.writeJson(key, remote);
      final data = (remote["liste"] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return FetchEnvelope(data: data, usedCache: false, hasError: false);
    } catch (_) {
      final cached = _store.readJson(key);
      final data = (cached?["liste"] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      return FetchEnvelope(data: data, usedCache: cached != null, hasError: true);
    }
  }
}
