import "../../../repositories/deprem_repository.dart";
import "../../../core/models.dart";
import "../domain/deprem_repository.dart";

class DepremRepositoryImpl implements DepremRepositoryContract {
  DepremRepositoryImpl(this._source);

  final DepremRepository _source;

  @override
  Future<List<DepremItem>> getDepremler() async {
    final result = await _source.fetch();
    return result.data;
  }
}
