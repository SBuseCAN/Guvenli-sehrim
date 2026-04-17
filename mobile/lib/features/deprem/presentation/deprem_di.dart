import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../core/api_client.dart";
import "../../../core/local_store.dart";
import "../../../repositories/deprem_repository.dart";
import "../data/deprem_repository_impl.dart";
import "../domain/deprem_repository.dart";

final depremRepositoryProvider = Provider<DepremRepositoryContract>((ref) {
  final source = DepremRepository(ApiClient(), LocalStore());
  return DepremRepositoryImpl(source);
});
