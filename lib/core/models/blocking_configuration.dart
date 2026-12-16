/// Persisted blocking preferences and their concurrency revision.
///
/// These preferences describe requested policy, not actual service health.
class BlockingConfiguration {
  const BlockingConfiguration({
    required this.masterEnabled,
    required this.appBlockingEnabled,
    required this.webBlockingEnabled,
    required this.revision,
  });

  final bool masterEnabled;
  final bool appBlockingEnabled;
  final bool webBlockingEnabled;
  final int revision;

  /// Creates a proposed configuration while preserving the current revision.
  BlockingConfiguration copyWith({
    bool? masterEnabled,
    bool? appBlockingEnabled,
    bool? webBlockingEnabled,
  }) => BlockingConfiguration(
    masterEnabled: masterEnabled ?? this.masterEnabled,
    appBlockingEnabled: appBlockingEnabled ?? this.appBlockingEnabled,
    webBlockingEnabled: webBlockingEnabled ?? this.webBlockingEnabled,
    revision: revision,
  );
}
