import "../../../core/models.dart";
import "../../../repositories/doviz_repository.dart";
import "../domain/doviz_repository.dart";

class DovizRepositoryImpl implements DovizRepositoryContract {
  DovizRepositoryImpl(this._source);

  final DovizRepository _source;

  @override
  Future<List<DovizItem>> getDoviz() async {
    final result = await _source.fetch();
    return result.data;
  }
}
