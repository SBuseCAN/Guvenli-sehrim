import "../core/api_client.dart";
import "../core/local_store.dart";
import "../core/models.dart";
import "fetch_envelope.dart";

class HavaRepository {
  HavaRepository(this._api, this._store);

  final ApiClient _api;
  final LocalStore _store;

  Future<FetchEnvelope<HavaData?>> fetch(String sehir) async {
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
}
