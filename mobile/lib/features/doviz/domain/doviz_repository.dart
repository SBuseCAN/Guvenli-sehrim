import "../../../core/models.dart";

abstract class DovizRepositoryContract {
  Future<List<DovizItem>> getDoviz();
}
