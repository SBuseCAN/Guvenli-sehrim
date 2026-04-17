import "../../../core/models.dart";
import "../../../repositories/hava_repository.dart";
import "../domain/hava_repository.dart";

class HavaRepositoryImpl implements HavaRepositoryContract {
  HavaRepositoryImpl(this._source);

  final HavaRepository _source;

  @override
  Future<HavaData?> getHava(String sehir) async {
    final result = await _source.fetch(sehir);
    return result.data;
  }
}
