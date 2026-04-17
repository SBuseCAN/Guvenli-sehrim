import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../core/api_client.dart";
import "../../../core/local_store.dart";
import "../../../repositories/hava_repository.dart";
import "../data/hava_repository_impl.dart";
import "../domain/hava_repository.dart";

final havaRepositoryProvider = Provider<HavaRepositoryContract>((ref) {
  final source = HavaRepository(ApiClient(), LocalStore());
  return HavaRepositoryImpl(source);
});
