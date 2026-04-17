class FetchEnvelope<T> {
  const FetchEnvelope({
    required this.data,
    required this.usedCache,
    required this.hasError
  });

  final T data;
  final bool usedCache;
  final bool hasError;
}
