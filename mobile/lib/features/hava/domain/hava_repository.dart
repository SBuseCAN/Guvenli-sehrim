import "../../../core/models.dart";

abstract class HavaRepositoryContract {
  Future<HavaData?> getHava(String sehir);
}
