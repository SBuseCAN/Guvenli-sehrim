import "../core/api_client.dart";
import "../core/local_store.dart";
import "../core/models.dart";
import "fetch_envelope.dart";

class DepremRepository {
  DepremRepository(this._api, this._store);

  final ApiClient _api;
  final LocalStore _store;

  Future<FetchEnvelope<List<DepremItem>>> fetch() async {
    const key = "deprem";
    try {
      final remote = await _api.getDeprem();
      await _store.writeJson(key, remote);
      final data = (remote["liste"] as List<dynamic>? ?? [])
          .map((e) => DepremItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return FetchEnvelope(data: data, usedCache: false, hasError: false);
    } catch (_) {
      final cached = _store.readJson(key);
      final data = (cached?["liste"] as List<dynamic>? ?? [])
          .map((e) => DepremItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return FetchEnvelope(data: data, usedCache: cached != null, hasError: true);
    }
  }
}
