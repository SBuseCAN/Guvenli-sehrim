import "../../../core/models.dart";

abstract class DepremRepositoryContract {
  Future<List<DepremItem>> getDepremler();
}
