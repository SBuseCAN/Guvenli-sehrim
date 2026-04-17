import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../core/api_client.dart";
import "../../../core/local_store.dart";
import "../../../repositories/doviz_repository.dart";
import "../data/doviz_repository_impl.dart";
import "../domain/doviz_repository.dart";

final dovizRepositoryProvider = Provider<DovizRepositoryContract>((ref) {
  final source = DovizRepository(ApiClient(), LocalStore());
  return DovizRepositoryImpl(source);
});
